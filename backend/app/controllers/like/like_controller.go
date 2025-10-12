package like

import (
	"backend/config"
	"backend/errors"
	likeService "backend/service/like"
	"strconv"

	"github.com/gin-gonic/gin"
)

type LikeController struct {
	config      *config.Config
	likeService *likeService.LikeService
}

func NewLikeController(cfg *config.Config) *LikeController {
	return &LikeController{
		config:      cfg,
		likeService: likeService.NewLikeService(cfg),
	}
}

type LikePostInput struct {
	UserID string `json:"user_id" binding:"required"`
	PostID uint   `json:"post_id" binding:"required"`
}

func (lc *LikeController) ToggleLike(c *gin.Context) {
	var input LikePostInput
	if err := c.ShouldBindJSON(&input); err != nil {
		c.JSON(errors.NewBadRequest("無効なリクエストです", err).Code, gin.H{
			"error": err.Error(),
		})
		return
	}

	response, err := lc.likeService.ToggleLike(likeService.LikePostInput{
		UserID: input.UserID,
		PostID: input.PostID,
	})

	if err != nil {
		c.JSON(errors.NewBadRequest("いいねの処理に失敗しました", err).Code, gin.H{
			"error": "いいねの処理に失敗しました",
		})
		return
	}

	c.JSON(200, gin.H{
		"message": response.Message,
		"data":    response,
	})
}

func (lc *LikeController) GetLikedPosts(c *gin.Context) {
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

	response, err := lc.likeService.GetLikedPosts(likeService.GetLikedPostsInput{
		UserID: userID,
		Page:   page,
		Limit:  limit,
	})

	if err != nil {
		c.JSON(errors.NewBadRequest("いいねした投稿の取得に失敗しました", err).Code, gin.H{
			"error": "いいねした投稿の取得に失敗しました",
		})
		return
	}

	c.JSON(200, gin.H{
		"message": "いいねした投稿一覧を取得しました",
		"data":    response,
	})
}

func (lc *LikeController) GetLikeState(c *gin.Context) {
	userID := c.Query("user_id")
	postIDStr := c.Query("post_id")

	if userID == "" || postIDStr == "" {
		c.JSON(errors.NewBadRequest("user_idとpost_idパラメータが必要です", nil).Code, gin.H{
			"error": "user_idとpost_idパラメータが必要です",
		})
		return
	}

	postID, err := strconv.Atoi(postIDStr)
	if err != nil {
		c.JSON(errors.NewBadRequest("post_idパラメータが無効です", err).Code, gin.H{
			"error": "post_idパラメータが無効です",
		})
		return
	}

	response, err := lc.likeService.GetLikeState(userID, uint(postID))

	if err != nil {
		c.JSON(errors.NewBadRequest("いいね状態の取得に失敗しました", err).Code, gin.H{
			"error": "いいね状態の取得に失敗しました",
		})
		return
	}

	c.JSON(200, gin.H{
		"message": "いいね状態を取得しました",
		"data":    response,
	})
}
