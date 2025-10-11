package gis

import (
	"database/sql/driver"
	"fmt"
	"github.com/paulmach/orb"
	"strconv"
	"strings"
)

type PostGISPoint struct {
	orb.Point
}

func (p PostGISPoint) Value() (driver.Value, error) {
	if p.Point[0] == 0 && p.Point[1] == 0 {
		return nil, nil
	}
	return fmt.Sprintf("POINT(%f %f)", p.Point[0], p.Point[1]), nil
}

func (p *PostGISPoint) Scan(value interface{}) error {
	if value == nil {
		p.Point = orb.Point{}
		return nil
	}

	switch v := value.(type) {
	case string:
		if strings.HasPrefix(v, "POINT(") && strings.HasSuffix(v, ")") {
			coords := strings.TrimPrefix(v, "POINT(")
			coords = strings.TrimSuffix(coords, ")")
			parts := strings.Split(coords, " ")
			if len(parts) == 2 {
				x, err1 := strconv.ParseFloat(parts[0], 64)
				y, err2 := strconv.ParseFloat(parts[1], 64)
				if err1 == nil && err2 == nil {
					p.Point = orb.Point{x, y}
					return nil
				}
			}
		}
	case []byte:
		return p.Scan(string(v))
	}

	return fmt.Errorf("cannot scan %T into PostGISPoint", value)
}
