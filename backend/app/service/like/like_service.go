package like

import (
	"backend/config"
	"backend/errors"
	database "backend/migrations"
	"backend/models/like"
	"backend/models/post"

	"gorm.io/gorm"
)

type LikeService struct {
	config *config.Config
}

func NewLikeService(cfg *config.Config) *LikeService {
	return &LikeService{
		config: cfg,
	}
}

type LikePostInput struct {
	UserID string `json:"user_id" binding:"required"`
	PostID uint   `json:"post_id" binding:"required"`
}

type LikeResponse struct {
	Message string `json:"message"`
	Liked   bool   `json:"liked"`
	Count   int    `json:"count"`
}

func (ls *LikeService) ToggleLike(input LikePostInput) (*LikeResponse, error) {
	// 既存のいいねをチェック
	var existingLike like.Like
	err := database.DB.Where("user_id = ? AND post_id = ?", input.UserID, input.PostID).First(&existingLike).Error

	var liked bool
	var message string

	if err != nil {
		// いいねが存在しない場合、新しく作成
		newLike := like.Like{
			UserID: input.UserID,
			PostID: input.PostID,
		}

		if err := database.DB.Create(&newLike).Error; err != nil {
			return nil, errors.NewBadRequest("いいねの作成に失敗しました", err)
		}

		// 投稿のいいね数を増加
		if err := database.DB.Model(&post.Post{}).Where("id = ?", input.PostID).Update("like", gorm.Expr("\"like\" + 1")).Error; err != nil {
			return nil, errors.NewBadRequest("いいね数の更新に失敗しました", err)
		}

		liked = true
		message = "いいねしました"
	} else {
		// いいねが存在する場合、削除
		if err := database.DB.Delete(&existingLike).Error; err != nil {
			return nil, errors.NewBadRequest("いいねの削除に失敗しました", err)
		}

		// 現在のいいね数を確認してから安全に減少
		var currentPost post.Post
		if err := database.DB.Select("like").Where("id = ?", input.PostID).First(&currentPost).Error; err != nil {
			return nil, errors.NewBadRequest("投稿の取得に失敗しました", err)
		}

		// いいね数が0より大きい場合のみ減少
		if currentPost.Like > 0 {
			if err := database.DB.Model(&post.Post{}).Where("id = ?", input.PostID).Update("like", currentPost.Like-1).Error; err != nil {
				return nil, errors.NewBadRequest("いいね数の更新に失敗しました", err)
			}
		}

		liked = false
		message = "いいねを取り消しました"
	}

	// 現在のいいね数を取得
	var post post.Post
	if err := database.DB.Select("like").Where("id = ?", input.PostID).First(&post).Error; err != nil {
		return nil, errors.NewBadRequest("投稿の取得に失敗しました", err)
	}

	return &LikeResponse{
		Message: message,
		Liked:   liked,
		Count:   post.Like,
	}, nil
}

func (ls *LikeService) GetLikeState(userID string, postID uint) (bool, error) {
	var existingLike like.Like
	err := database.DB.Where("user_id = ? AND post_id = ?", userID, postID).First(&existingLike).Error

	if err != nil {
		if err == gorm.ErrRecordNotFound {
			// いいねが存在しない場合
			return false, nil
		}
		// その他のエラー
		return false, errors.NewBadRequest("いいね状態の取得に失敗しました", err)
	}

	// いいねが存在する場合
	return true, nil
}

type GetLikedPostsInput struct {
	UserID string `form:"user_id" binding:"required"`
	Page   int    `form:"page"`
	Limit  int    `form:"limit"`
}

type LikedPostResponse struct {
	ID       uint   `json:"id"`
	UserID   string `json:"user_id"`
	Content  string `json:"content"`
	ImageURL string `json:"image_url"`
	Like     int    `json:"like"`
	Comment  int    `json:"comment"`
}

type GetLikedPostsResponse struct {
	Posts      []LikedPostResponse `json:"posts"`
	Total      int64               `json:"total"`
	Page       int                 `json:"page"`
	Limit      int                 `json:"limit"`
	TotalPages int                 `json:"total_pages"`
}

func (ls *LikeService) GetLikedPosts(input GetLikedPostsInput) (*GetLikedPostsResponse, error) {
	// デフォルト値の設定
	if input.Page <= 0 {
		input.Page = 1
	}
	if input.Limit <= 0 {
		input.Limit = 20
	}

	// いいねした投稿を取得（削除されていないいいねのみ）
	query := `
		SELECT posts.*
		FROM posts 
		JOIN likes ON posts.id = likes.post_id
		WHERE likes.user_id = ? AND likes.deleted_at IS NULL
		ORDER BY likes.created_at DESC
		LIMIT ? OFFSET ?
	`

	offset := (input.Page - 1) * input.Limit

	var posts []post.Post
	if err := database.DB.Raw(query, input.UserID, input.Limit, offset).Scan(&posts).Error; err != nil {
		return nil, errors.NewBadRequest("いいねした投稿の取得に失敗しました", err)
	}

	// 総件数を取得（削除されていないいいねのみ）
	var total int64
	countQuery := `
		SELECT COUNT(*) 
		FROM posts 
		JOIN likes ON posts.id = likes.post_id
		WHERE likes.user_id = ? AND likes.deleted_at IS NULL
	`
	if err := database.DB.Raw(countQuery, input.UserID).Scan(&total).Error; err != nil {
		return nil, errors.NewBadRequest("いいねした投稿数の取得に失敗しました", err)
	}

	var responsePosts []LikedPostResponse
	for _, post := range posts {
		responsePosts = append(responsePosts, LikedPostResponse{
			ID:       post.ID,
			UserID:   post.UserID,
			Content:  post.Content,
			ImageURL: post.ImageURL,
			Like:     post.Like,
			Comment:  post.Comment,
		})
	}

	totalPages := int((total + int64(input.Limit) - 1) / int64(input.Limit))

	return &GetLikedPostsResponse{
		Posts:      responsePosts,
		Total:      total,
		Page:       input.Page,
		Limit:      input.Limit,
		TotalPages: totalPages,
	}, nil
}
