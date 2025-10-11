package post

import (
	"backend/config"
	"backend/errors"
	database "backend/migrations"
	"backend/models/post"
	"fmt"
	"strconv"
	"strings"
)

type PostService struct {
	config *config.Config
}

func NewPostService(cfg *config.Config) *PostService {
	return &PostService{
		config: cfg,
	}
}

type CreatePostInput struct {
	UserID   string `json:"user_id" binding:"required"`
	Content  string `json:"content" binding:"required"`
	ImageURL string `json:"image_url"`
}

type PostResponse struct {
	ID       uint   `json:"id"`
	UserID   string `json:"user_id"`
	Content  string `json:"content"`
	ImageURL string `json:"image_url"`
	Like     int    `json:"like"`
	Comment  int    `json:"comment"`
}

type GetPostsInput struct {
	UserID string `form:"user_id" binding:"required"`
	Page   int    `form:"page"`
	Limit  int    `form:"limit"`
}

type GetPostsResponse struct {
	Posts      []PostResponse `json:"posts"`
	Total      int64          `json:"total"`
	Page       int            `json:"page"`
	Limit      int            `json:"limit"`
	TotalPages int            `json:"total_pages"`
}

func (ps *PostService) CreatePost(input CreatePostInput) (*PostResponse, error) {
	post := post.Post{
		UserID:   input.UserID,
		Content:  input.Content,
		ImageURL: input.ImageURL,
		Like:     0,
		Comment:  0,
	}

	if err := database.DB.Create(&post).Error; err != nil {
		return nil, errors.NewBadRequest("投稿の作成に失敗しました", err)
	}

	return &PostResponse{
		ID:       post.ID,
		UserID:   post.UserID,
		Content:  post.Content,
		ImageURL: post.ImageURL,
		Like:     post.Like,
		Comment:  post.Comment,
	}, nil
}

func (ps *PostService) GetPosts(input GetPostsInput) (*GetPostsResponse, error) {
	// デフォルト値の設定
	if input.Page <= 0 {
		input.Page = 1
	}
	if input.Limit <= 0 {
		input.Limit = 20
	}

	// ユーザーの位置情報を取得（PostGISのST_AsTextを使用）
	var userResult struct {
		ID       uint   `json:"id"`
		UID      string `json:"uid"`
		Name     string `json:"name"`
		Location string `json:"location"` // ST_AsTextの結果
	}

	userQuery := `SELECT id, uid, name, ST_AsText(location) as location FROM users WHERE uid = ? AND deleted_at IS NULL`
	if err := database.DB.Raw(userQuery, input.UserID).Scan(&userResult).Error; err != nil {
		return nil, errors.NewBadRequest("ユーザーが見つかりません", err)
	}

	// 位置情報をパース
	if !strings.HasPrefix(userResult.Location, "POINT(") {
		return nil, errors.NewBadRequest("ユーザーの位置情報が無効です", nil)
	}

	coords := strings.TrimPrefix(userResult.Location, "POINT(")
	coords = strings.TrimSuffix(coords, ")")
	parts := strings.Split(coords, " ")
	if len(parts) != 2 {
		return nil, errors.NewBadRequest("ユーザーの位置情報が無効です", nil)
	}

	userLng, err1 := strconv.ParseFloat(parts[0], 64)
	userLat, err2 := strconv.ParseFloat(parts[1], 64)
	if err1 != nil || err2 != nil {
		return nil, errors.NewBadRequest("ユーザーの位置情報が無効です", nil)
	}

	// 半径1km圏内の他のユーザーが投稿したデータを取得するPostGISクエリ
	// JOINを使って、postsのuser_idとusersのuidを関連付け
	query := `
		SELECT posts.*
		FROM posts 
		JOIN users ON posts.user_id = users.uid
		WHERE ST_DWithin(users.location, ST_GeomFromText(?, 4326), ?)
		AND users.uid != ?
		ORDER BY posts.created_at DESC
		LIMIT ? OFFSET ?
	`

	userPoint := fmt.Sprintf("POINT(%f %f)", userLng, userLat)
	offset := (input.Page - 1) * input.Limit

	var posts []post.Post
	if err := database.DB.Raw(query, userPoint, 1000, input.UserID, input.Limit, offset).Scan(&posts).Error; err != nil {
		return nil, errors.NewBadRequest("投稿の取得に失敗しました", err)
	}

	// 総件数を取得
	var total int64
	countQuery := `
		SELECT COUNT(*) 
		FROM posts 
		JOIN users ON posts.user_id = users.uid
		WHERE ST_DWithin(users.location, ST_GeomFromText(?, 4326), ?)
		AND users.uid != ?
	`
	if err := database.DB.Raw(countQuery, userPoint, 1000, input.UserID).Scan(&total).Error; err != nil {
		return nil, errors.NewBadRequest("投稿数の取得に失敗しました", err)
	}

	var responsePosts []PostResponse
	for _, post := range posts {
		responsePosts = append(responsePosts, PostResponse{
			ID:       post.ID,
			UserID:   post.UserID,
			Content:  post.Content,
			ImageURL: post.ImageURL,
			Like:     post.Like,
			Comment:  post.Comment,
		})
	}

	totalPages := int((total + int64(input.Limit) - 1) / int64(input.Limit))

	return &GetPostsResponse{
		Posts:      responsePosts,
		Total:      total,
		Page:       input.Page,
		Limit:      input.Limit,
		TotalPages: totalPages,
	}, nil
}
