package like

import (
	"gorm.io/gorm"
)

type Like struct {
	gorm.Model
	UserID string `gorm:"not null" json:"user_id"`
	PostID uint   `gorm:"not null" json:"post_id"`
}
