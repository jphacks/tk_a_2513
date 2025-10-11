package gis

import (
	"database/sql/driver"
	"fmt"
	"strconv"
	"strings"

	"github.com/paulmach/orb"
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
		// PostGISのWKT形式をパース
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
		// Well-Known Binary (WKB) の16進数文字列の場合
		if len(v) > 0 && !strings.Contains(v, " ") {
			// WKBの処理は複雑なので、とりあえずエラーを返す
			return fmt.Errorf("WKB format not supported yet: %s", v)
		}
	case []byte:
		return p.Scan(string(v))
	default:
		// デバッグ用：実際の値の型と内容を出力
		return fmt.Errorf("cannot scan %T (%v) into PostGISPoint", value, value)
	}

	return fmt.Errorf("cannot scan %T into PostGISPoint", value)
}
