package auth

import (
	"backend/config"
	"backend/errors"
	database "backend/migrations"
	"backend/models/user"
	"backend/util/gis"

	"github.com/paulmach/orb"

	"github.com/google/uuid"

	"github.com/gin-gonic/gin"
)

type AuthService struct {
	config *config.Config
}

func NewAuthController(cfg *config.Config) *AuthService {
	return &AuthService{
		config: cfg,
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

func (ac *AuthService) Register(c *gin.Context) {
	var input RegisterInput
	if err := c.ShouldBindJSON(&input); err != nil {
		c.JSON(errors.NewBadRequest("無効なリクエストです", err).Code, gin.H{
			"error": err.Error(),
		})
		return
	}

	user := user.User{
		Name:       input.Name,
		ProfileURL: input.ProfileURL,
		Location:   gis.PostGISPoint{orb.Point{input.Longitude, input.Latitude}}, // PostGISは経度、緯度の順
		UID:        uuid.NewString(),
	}

	if err := database.DB.Create(&user).Error; err != nil {
		c.JSON(errors.NewBadRequest("ユーザーの作成に失敗しました", err).Code, gin.H{
			"error": "ユーザーの作成に失敗しました",
		})
		return
	}

	c.JSON(201, gin.H{
		"message": "ユーザーが正常に作成されました",
		"user": gin.H{
			"uid":         user.UID,
			"name":        user.Name,
			"profile_url": user.ProfileURL,
			"latitude":    user.Location.Point[1], // Y座標（緯度）
			"longitude":   user.Location.Point[0], // X座標（経度）
		},
	})
}

func (ac *AuthService) Login(c *gin.Context) {
	var input LoginInput
	if err := c.ShouldBindJSON(&input); err != nil {
		c.JSON(errors.NewBadRequest("無効なリクエストです", err).Code, gin.H{
			"error": err.Error(),
		})
		return
	}

	var user user.User
	if err := database.DB.Where("uid = ?", input.UID).First(&user).Error; err != nil {
		c.JSON(errors.NewBadRequest("ユーザーが見つかりません", err).Code, gin.H{
			"error": "ユーザーが見つかりません",
		})
		return
	}

	c.JSON(200, gin.H{
		"message": "ログインが成功しました",
		"user": gin.H{
			"uid":         user.UID,
			"name":        user.Name,
			"profile_url": user.ProfileURL,
			"latitude":    user.Location.Point[1], // Y座標（緯度）
			"longitude":   user.Location.Point[0], // X座標（経度）
		},
	})
}
