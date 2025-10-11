package post

import (
	"gorm.io/gorm"
)

type Post struct {
	gorm.Model
	UserID   string `gorm:"not null" json:"user_id"`
	Content  string `gorm:"type:text" json:"content"`
	ImageURL string `json:"image_url"`
	Like     int    `gorm:"default:0" json:"like"`
	Comment  int    `gorm:"default:0" json:"comment"`
}
