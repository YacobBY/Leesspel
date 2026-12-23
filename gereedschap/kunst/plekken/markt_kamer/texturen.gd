# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Eigen texturen van de huiskamer op de markt. "eigen/keien": ronde keien in zand, met kale stukken zand waar het rustig is; "eigen/zand": de weg;
## "eigen/stoep": lichte tegels langs de gevels.
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const SOORTEN := ["keien", "zand", "stoep"]

static func kleur(p: Vector2i, _px: Vector2i, zaad: int, soort: String) -> Color:
	var zand: Color = Palet.ZAND[1] if Ruis.wolk(p.x, p.y, 13.0, zaad + 2) > 0.5 else Palet.ZAND[1].lerp(Palet.ZAND[2], 0.45)
	if soort == "stoep":
		if posmod(p.x, 8) == 7 or posmod(p.y, 8) == 7: return Palet.STEEN[2]
		return Palet.STEEN[1].lerp(Palet.PLEISTER[1], 0.45 if Ruis.punt(floori(p.x / 8.0), floori(p.y / 8.0), zaad) > 0.5 else 0.25)
	if Ruis.punt(p.x, p.y, zaad + 6) > 0.975: zand = Palet.ZAND[3]
	if soort == "zand": return zand
	# elke kei een eigen plaats en maat; waar het dun wordt ligt alleen zand
	var beste := 9.0
	var wie := Vector2i.ZERO
	var naar := Vector2.ZERO
	for i in 9:
		var c := Vector2i(floori(p.x / 7.0) + i % 3 - 1, floori(p.y / 7.0) + i / 3 - 1)
		var m := Vector2(c.x * 7 + 3 + Ruis.punt(c.x, c.y, zaad) * 1.8, c.y * 7 + 3 + Ruis.punt(c.x, c.y, zaad + 1) * 1.8)
		var v := Vector2(p) - m
		var d := pow(pow(absf(v.x), 2.6) + pow(absf(v.y), 2.6), 1.0 / 2.6) / (2.9 + Ruis.punt(c.x, c.y, zaad + 3) * 0.8)
		if d < beste:
			beste = d
			wie = c
			naar = v
	if Ruis.wolk(wie.x * 7.0, wie.y * 7.0, 34.0, zaad + 9) > 0.63 and Ruis.punt(wie.x, wie.y, zaad + 4) < 0.72: return zand
	if beste > 1.0: return zand if beste > 1.22 else Palet.ZAND[3].lerp(zand, 0.35)
	var k: Color = [Palet.ROTS[0], Palet.ROTS[1].lerp(Palet.ROTS[0], 0.5), Palet.STEEN[1], Palet.STEEN[1].lerp(Palet.ZAND[2], 0.4)][Ruis.heel(wie.x, wie.y, zaad + 5) % 4]
	if naar.y - naar.x < -2.2: return k.lerp(Palet.STEEN[0], 0.5)                     # het licht komt van rechtsboven
	if naar.y - naar.x > 2.6: return k.lerp(Palet.ROTS[2], 0.4)
	return k
