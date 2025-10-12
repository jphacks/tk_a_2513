package like

import (
	"backend/config"
	"backend/controllers/like"

	"github.com/gin-gonic/gin"
)

func SetupLikeRoutes(r *gin.Engine, cfg *config.Config) {
	likeController := like.NewLikeController(cfg)

	likeGroup := r.Group("/api/likes")
	{
		likeGroup.POST("/toggle", likeController.ToggleLike)
		likeGroup.GET("/posts", likeController.GetLikedPosts)
		likeGroup.GET("/state", likeController.GetLikeState)
	}
}
