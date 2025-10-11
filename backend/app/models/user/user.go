package user

import (
	"backend/util/gis"

	"gorm.io/gorm"
)

type User struct {
	gorm.Model
	UID        string           `gorm:"uniqueIndex;not null" json:"uid"`
	Name       string           `json:"name"`
	ProfileURL string           `json:"profile_url"`
	Location   gis.PostGISPoint `gorm:"type:geometry(Point,4326)" json:"location"`
}
