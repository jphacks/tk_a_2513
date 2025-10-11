package comment

import (
	"backend/config"
	"backend/controllers/comment"

	"github.com/gin-gonic/gin"
)

func SetupCommentRoutes(r *gin.Engine, cfg *config.Config) {
	commentController := comment.NewCommentController(cfg)

	commentGroup := r.Group("/api/comments")
	{
		commentGroup.POST("/", commentController.CreateComment)
		commentGroup.GET("/", commentController.GetComments)
	}
}
