package comment

import (
	"backend/config"
	"backend/errors"
	commentService "backend/service/comment"
	"strconv"

	"github.com/gin-gonic/gin"
)

type CommentController struct {
	config         *config.Config
	commentService *commentService.CommentService
}

func NewCommentController(cfg *config.Config) *CommentController {
	return &CommentController{
		config:         cfg,
		commentService: commentService.NewCommentService(cfg),
	}
}

type CreateCommentInput struct {
	UserID  string `json:"user_id" binding:"required"`
	PostID  uint   `json:"post_id" binding:"required"`
	Content string `json:"content" binding:"required"`
}

func (cc *CommentController) CreateComment(c *gin.Context) {
	var input CreateCommentInput
	if err := c.ShouldBindJSON(&input); err != nil {
		c.JSON(errors.NewBadRequest("無効なリクエストです", err).Code, gin.H{
			"error": err.Error(),
		})
		return
	}

	response, err := cc.commentService.CreateComment(commentService.CreateCommentInput{
		UserID:  input.UserID,
		PostID:  input.PostID,
		Content: input.Content,
	})

	if err != nil {
		c.JSON(errors.NewBadRequest("コメントの作成に失敗しました", err).Code, gin.H{
			"error": "コメントの作成に失敗しました",
		})
		return
	}

	c.JSON(201, gin.H{
		"message": "コメントが正常に作成されました",
		"data":    response,
	})
}

func (cc *CommentController) GetComments(c *gin.Context) {
	// クエリパラメータから値を取得
	postIDStr := c.Query("post_id")
	if postIDStr == "" {
		c.JSON(errors.NewBadRequest("post_idパラメータが必要です", nil).Code, gin.H{
			"error": "post_idパラメータが必要です",
		})
		return
	}

	postID, err := strconv.ParseUint(postIDStr, 10, 32)
	if err != nil {
		c.JSON(errors.NewBadRequest("post_idが無効です", err).Code, gin.H{
			"error": "post_idが無効です",
		})
		return
	}

	page := 1
	if pageStr := c.Query("page"); pageStr != "" {
		if p, err := strconv.Atoi(pageStr); err == nil && p > 0 {
			page = p
		}
	}

	limit := 20
	if limitStr := c.Query("limit"); limitStr != "" {
		if l, err := strconv.Atoi(limitStr); err == nil && l > 0 {
			limit = l
		}
	}

	response, err := cc.commentService.GetComments(commentService.GetCommentsInput{
		PostID: uint(postID),
		Page:   page,
		Limit:  limit,
	})

	if err != nil {
		c.JSON(errors.NewBadRequest("コメントの取得に失敗しました", err).Code, gin.H{
			"error": "コメントの取得に失敗しました",
		})
		return
	}

	c.JSON(200, gin.H{
		"message": "コメント一覧を取得しました",
		"data":    response,
	})
}
