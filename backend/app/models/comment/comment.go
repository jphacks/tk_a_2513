package comment

import (
	"gorm.io/gorm"
)

type Comment struct {
	gorm.Model
	UserID  string `gorm:"not null" json:"user_id"`
	PostID  uint   `gorm:"not null" json:"post_id"`
	Content string `gorm:"type:text" json:"content"`
}
