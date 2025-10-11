package auth

import (
	"backend/config"
	"backend/controllers/auth"

	"github.com/gin-gonic/gin"
)

func SetupAuthRoutes(router *gin.Engine, cfg *config.Config) {
	authController := auth.NewAuthController(cfg)

	auth := router.Group("/api/auth")
	{
		auth.POST("/register", authController.Register)
		auth.POST("/login", authController.Login)
	}
}
