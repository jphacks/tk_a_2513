package auth

import (
	"backend/config"
	"backend/errors"
	database "backend/migrations"
	"backend/models/user"
	"backend/util/gis"
	"strconv"
	"strings"

	"github.com/paulmach/orb"

	"github.com/google/uuid"
)

type AuthService struct {
	config *config.Config
}

func NewAuthService(cfg *config.Config) *AuthService {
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

type UserResponse struct {
	UID        string  `json:"uid"`
	Name       string  `json:"name"`
	ProfileURL string  `json:"profile_url"`
	Latitude   float64 `json:"latitude"`
	Longitude  float64 `json:"longitude"`
}

func (as *AuthService) Register(input RegisterInput) (*UserResponse, error) {
	user := user.User{
		Name:       input.Name,
		ProfileURL: input.ProfileURL,
		Location:   gis.PostGISPoint{Point: orb.Point{input.Longitude, input.Latitude}}, // PostGISは経度、緯度の順
		UID:        uuid.NewString(),
	}

	if err := database.DB.Create(&user).Error; err != nil {
		return nil, errors.NewBadRequest("ユーザーの作成に失敗しました", err)
	}

	// 作成したユーザーの位置情報を取得（PostGISのST_AsTextを使用）
	var userResult struct {
		ID         uint   `json:"id"`
		UID        string `json:"uid"`
		Name       string `json:"name"`
		ProfileURL string `json:"profile_url"`
		Location   string `json:"location"` // ST_AsTextの結果
	}

	userQuery := `SELECT id, uid, name, profile_url, ST_AsText(location) as location FROM users WHERE uid = ? AND deleted_at IS NULL`
	if err := database.DB.Raw(userQuery, user.UID).Scan(&userResult).Error; err != nil {
		return nil, errors.NewBadRequest("ユーザー情報の取得に失敗しました", err)
	}

	// 位置情報をパース
	if !strings.HasPrefix(userResult.Location, "POINT(") {
		return nil, errors.NewBadRequest("ユーザーの位置情報が無効です", nil)
	}

	coords := strings.TrimPrefix(userResult.Location, "POINT(")
	coords = strings.TrimSuffix(coords, ")")
	parts := strings.Split(coords, " ")
	if len(parts) != 2 {
		return nil, errors.NewBadRequest("ユーザーの位置情報が無効です", nil)
	}

	longitude, err1 := strconv.ParseFloat(parts[0], 64)
	latitude, err2 := strconv.ParseFloat(parts[1], 64)
	if err1 != nil || err2 != nil {
		return nil, errors.NewBadRequest("ユーザーの位置情報が無効です", nil)
	}

	return &UserResponse{
		UID:        userResult.UID,
		Name:       userResult.Name,
		ProfileURL: userResult.ProfileURL,
		Latitude:   latitude,  // Y座標（緯度）
		Longitude:  longitude, // X座標（経度）
	}, nil
}

func (as *AuthService) Login(input LoginInput) (*UserResponse, error) {
	// ユーザーの位置情報を取得（PostGISのST_AsTextを使用）
	var userResult struct {
		ID         uint   `json:"id"`
		UID        string `json:"uid"`
		Name       string `json:"name"`
		ProfileURL string `json:"profile_url"`
		Location   string `json:"location"` // ST_AsTextの結果
	}

	userQuery := `SELECT id, uid, name, profile_url, ST_AsText(location) as location FROM users WHERE uid = ? AND deleted_at IS NULL`
	if err := database.DB.Raw(userQuery, input.UID).Scan(&userResult).Error; err != nil {
		return nil, errors.NewBadRequest("ユーザーが見つかりません", err)
	}

	// 位置情報をパース
	if !strings.HasPrefix(userResult.Location, "POINT(") {
		return nil, errors.NewBadRequest("ユーザーの位置情報が無効です", nil)
	}

	coords := strings.TrimPrefix(userResult.Location, "POINT(")
	coords = strings.TrimSuffix(coords, ")")
	parts := strings.Split(coords, " ")
	if len(parts) != 2 {
		return nil, errors.NewBadRequest("ユーザーの位置情報が無効です", nil)
	}

	longitude, err1 := strconv.ParseFloat(parts[0], 64)
	latitude, err2 := strconv.ParseFloat(parts[1], 64)
	if err1 != nil || err2 != nil {
		return nil, errors.NewBadRequest("ユーザーの位置情報が無効です", nil)
	}

	return &UserResponse{
		UID:        userResult.UID,
		Name:       userResult.Name,
		ProfileURL: userResult.ProfileURL,
		Latitude:   latitude,  // Y座標（緯度）
		Longitude:  longitude, // X座標（経度）
	}, nil
}
