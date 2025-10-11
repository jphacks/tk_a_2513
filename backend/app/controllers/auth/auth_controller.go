package auth

import (
	"backend/config"
	"backend/errors"
	authService "backend/service/auth"

	"github.com/gin-gonic/gin"
)

type AuthController struct {
	config      *config.Config
	authService *authService.AuthService
}

func NewAuthController(cfg *config.Config) *AuthController {
	return &AuthController{
		config:      cfg,
		authService: authService.NewAuthService(cfg),
	}
}

type RegisterInput struct {
	Name       string  `json:"name" binding:"required"`
	ProfileURL string  `json:"profile_url" binding:"required"`
	Latitude   float64 `json:"latitude" binding:"required"`
	Longitude  float64 `json:"longitude" binding:"required"`
}

type LoginInput struct {
	UID string `json:"uid" binding:"required"`
}

func (ac *AuthController) Register(c *gin.Context) {
	var input RegisterInput
	if err := c.ShouldBindJSON(&input); err != nil {
		c.JSON(errors.NewBadRequest("無効なリクエストです", err).Code, gin.H{
			"error": err.Error(),
		})
		return
	}

	userResponse, err := ac.authService.Register(authService.RegisterInput{
		Name:       input.Name,
		ProfileURL: input.ProfileURL,
		Latitude:   input.Latitude,
		Longitude:  input.Longitude,
	})

	if err != nil {
		c.JSON(errors.NewBadRequest("ユーザーの作成に失敗しました", err).Code, gin.H{
			"error": "ユーザーの作成に失敗しました",
		})
		return
	}

	c.JSON(201, gin.H{
		"message": "ユーザーが正常に作成されました",
		"user":    userResponse,
	})
}

func (ac *AuthController) Login(c *gin.Context) {
	var input LoginInput
	if err := c.ShouldBindJSON(&input); err != nil {
		c.JSON(errors.NewBadRequest("無効なリクエストです", err).Code, gin.H{
			"error": err.Error(),
		})
		return
	}

	userResponse, err := ac.authService.Login(authService.LoginInput{
		UID: input.UID,
	})

	if err != nil {
		c.JSON(errors.NewBadRequest("ユーザーが見つかりません", err).Code, gin.H{
			"error": "ユーザーが見つかりません",
		})
		return
	}

	c.JSON(200, gin.H{
		"message": "ログインが成功しました",
		"user":    userResponse,
	})
}
