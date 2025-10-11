package comment

import (
	"backend/config"
	"backend/errors"
	database "backend/migrations"
	"backend/models/comment"
	"backend/models/post"

	"gorm.io/gorm"
)

type CommentService struct {
	config *config.Config
}

func NewCommentService(cfg *config.Config) *CommentService {
	return &CommentService{
		config: cfg,
	}
}

type CreateCommentInput struct {
	UserID  string `json:"user_id" binding:"required"`
	PostID  uint   `json:"post_id" binding:"required"`
	Content string `json:"content" binding:"required"`
}

type CommentResponse struct {
	ID      uint   `json:"id"`
	UserID  string `json:"user_id"`
	PostID  uint   `json:"post_id"`
	Content string `json:"content"`
}

func (cs *CommentService) CreateComment(input CreateCommentInput) (*CommentResponse, error) {
	comment := comment.Comment{
		UserID:  input.UserID,
		PostID:  input.PostID,
		Content: input.Content,
	}

	if err := database.DB.Create(&comment).Error; err != nil {
		return nil, errors.NewBadRequest("コメントの作成に失敗しました", err)
	}

	// 投稿のコメント数を増加（安全な更新）
	if err := database.DB.Model(&post.Post{}).Where("id = ?", input.PostID).Update("comment", gorm.Expr("\"comment\" + 1")).Error; err != nil {
		return nil, errors.NewBadRequest("コメント数の更新に失敗しました", err)
	}

	return &CommentResponse{
		ID:      comment.ID,
		UserID:  comment.UserID,
		PostID:  comment.PostID,
		Content: comment.Content,
	}, nil
}

type GetCommentsInput struct {
	PostID uint `form:"post_id" binding:"required"`
	Page   int  `form:"page"`
	Limit  int  `form:"limit"`
}

type GetCommentsResponse struct {
	Comments   []CommentResponse `json:"comments"`
	Total      int64             `json:"total"`
	Page       int               `json:"page"`
	Limit      int               `json:"limit"`
	TotalPages int               `json:"total_pages"`
}

func (cs *CommentService) GetComments(input GetCommentsInput) (*GetCommentsResponse, error) {
	// デフォルト値の設定
	if input.Page <= 0 {
		input.Page = 1
	}
	if input.Limit <= 0 {
		input.Limit = 20
	}

	var comments []comment.Comment
	offset := (input.Page - 1) * input.Limit

	if err := database.DB.Where("post_id = ?", input.PostID).Order("created_at ASC").Limit(input.Limit).Offset(offset).Find(&comments).Error; err != nil {
		return nil, errors.NewBadRequest("コメントの取得に失敗しました", err)
	}

	// 総件数を取得
	var total int64
	if err := database.DB.Model(&comment.Comment{}).Where("post_id = ?", input.PostID).Count(&total).Error; err != nil {
		return nil, errors.NewBadRequest("コメント数の取得に失敗しました", err)
	}

	var responseComments []CommentResponse
	for _, comment := range comments {
		responseComments = append(responseComments, CommentResponse{
			ID:      comment.ID,
			UserID:  comment.UserID,
			PostID:  comment.PostID,
			Content: comment.Content,
		})
	}

	totalPages := int((total + int64(input.Limit) - 1) / int64(input.Limit))

	return &GetCommentsResponse{
		Comments:   responseComments,
		Total:      total,
		Page:       input.Page,
		Limit:      input.Limit,
		TotalPages: totalPages,
	}, nil
}
