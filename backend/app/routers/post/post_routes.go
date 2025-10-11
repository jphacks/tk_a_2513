package post

import (
	"backend/config"
	"backend/controllers/post"

	"github.com/gin-gonic/gin"
)

func SetupPostRoutes(router *gin.Engine, cfg *config.Config) {
	postController := post.NewPostController(cfg)

	posts := router.Group("/api/posts")
	{
		posts.POST("/", postController.CreatePost)
		posts.GET("/", postController.GetPosts)
	}
}
