package main

import (
	"backend/config"
	database "backend/migrations"
	"backend/routers/auth"
	"backend/routers/comment"
	"backend/routers/like"
	"backend/routers/post"
	"log"
	"os"

	"github.com/gin-gonic/gin"
	"github.com/joho/godotenv"
)

func main() {
	// .envファイルの読み込み
	if err := godotenv.Load(); err != nil {
		log.Println(".env not found")
	}

	cfg := config.LoadConfig()

	if os.Getenv("GIN_MODE") == "release" {
		gin.SetMode(gin.ReleaseMode)
	}

	database.InitDB()

	router := gin.Default()

	auth.SetupAuthRoutes(router, cfg)
	post.SetupPostRoutes(router, cfg)
	like.SetupLikeRoutes(router, cfg)
	comment.SetupCommentRoutes(router, cfg)

	if err := router.Run(":" + cfg.Server.Port); err != nil {
		log.Fatalf("Failed to start server: %v", err)
	}
}
