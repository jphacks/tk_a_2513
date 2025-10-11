package post

import (
	"backend/config"
	"backend/errors"
	postService "backend/service/post"
	"strconv"

	"github.com/gin-gonic/gin"
)

type PostController struct {
	config      *config.Config
	postService *postService.PostService
}

func NewPostController(cfg *config.Config) *PostController {
	return &PostController{
		config:      cfg,
		postService: postService.NewPostService(cfg),
	}
}

type CreatePostInput struct {
	UserID   string `json:"user_id" binding:"required"`
	Content  string `json:"content" binding:"required"`
	ImageURL string `json:"image_url"`
}

func (pc *PostController) CreatePost(c *gin.Context) {
	var input CreatePostInput
	if err := c.ShouldBindJSON(&input); err != nil {
		c.JSON(errors.NewBadRequest("無効なリクエストです", err).Code, gin.H{
			"error": err.Error(),
		})
		return
	}

	postResponse, err := pc.postService.CreatePost(postService.CreatePostInput{
		UserID:   input.UserID,
		Content:  input.Content,
		ImageURL: input.ImageURL,
	})

	if err != nil {
		c.JSON(errors.NewBadRequest("投稿の作成に失敗しました", err).Code, gin.H{
			"error": "投稿の作成に失敗しました",
		})
		return
	}

	c.JSON(201, gin.H{
		"message": "投稿が正常に作成されました",
		"post":    postResponse,
	})
}

func (pc *PostController) GetPosts(c *gin.Context) {
	// クエリパラメータから値を取得
	userID := c.Query("user_id")
	if userID == "" {
		c.JSON(errors.NewBadRequest("user_idパラメータが必要です", nil).Code, gin.H{
			"error": "user_idパラメータが必要です",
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

	response, err := pc.postService.GetPosts(postService.GetPostsInput{
		UserID: userID,
		Page:   page,
		Limit:  limit,
	})

	if err != nil {
		c.JSON(errors.NewBadRequest("投稿の取得に失敗しました", err).Code, gin.H{
			"error": "投稿の取得に失敗しました",
		})
		return
	}

	c.JSON(200, gin.H{
		"message": "投稿一覧を取得しました",
		"data":    response,
	})
}
