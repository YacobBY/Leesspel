# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_portret.gd"
## Portret van de olifant, hoort bij olifant.gd. De slurf laat het gevoel zien: hij gaat omhoog van plezier, en bij sip ligt hij om zijn hals.
const HOED := Color("#DB6A62")
const GOUD := Color("#F4CB58")

## De slurf: [x, y, halve dikte], van het voorhoofd naar de punt.
const SLURF := {
	"neutraal": [[44, 54, 6.5], [45, 62, 7.5], [51.5, 68.5, 7], [60, 73.5, 6], [69, 74, 5], [75, 69, 4.4], [75, 63, 4.2]],
	"blij": [[44, 54, 6.5], [45, 62, 7.5], [53, 68, 7], [64, 68, 6], [73, 61, 5], [76, 51, 4.4], [72, 43, 4.2]],
	"lacht": [[44, 54, 6.5], [45, 61, 7.5], [53, 66, 7], [65, 64, 6], [73, 55, 5], [75, 43, 4.4], [80, 34, 4.4]],
	"schrik": [[44, 54, 6.5], [45, 61, 7.5], [54, 66, 7], [66, 66, 6], [75, 60, 5], [79, 49, 4.4], [80, 38, 4.4]],
	"denkt": [[44, 54, 6.5], [45, 62, 7.5], [53, 68.5, 7], [65, 69, 6], [75, 62, 5], [76, 51, 4.4], [69, 43, 4.2]],
	"boos": [[44, 54, 6.5], [44.5, 62, 7.5], [51, 69.5, 7], [62, 74, 6], [71, 71, 5], [70, 64.5, 4], [64.5, 65, 3.2]],
	"sip": [[44, 54, 6.5], [43.5, 62, 7.5], [37, 70, 7], [26, 75, 6.4], [15, 73, 6]],
}

func maten() -> Dictionary:
	return {"oog": [14.5, 52.5, 4.5, 5.3], "mond": [78.0, 7.0], "hoed": [32.0, 14.0], "hals": [87.0, 21.0], "wang": [19.5, 63.0], "trek": ["blos"]}

func lijf() -> void:
	d.bol(44, 122, 36, 42, C["b"], {"e": 2.5})
	d.bol(44, 118, 18, 32, C["l"], {"e": 2.4, "plat": 0.3})
	_strik(88.0 if gevoel != "sip" else 92.0)

func kop(m: Dictionary) -> void:
	if oor != "hang": _oren()
	if oor == "hang": d.bol(44, 70, 24, 12, C["b"])      # geen gaatje tussen wang en oor
	d.bol(44, 49.5, 22, 20.5, C["b"], {"e": 2.3, "val": 3})
	d.bol(44, 64, 20.5, 12.5, C["b"], {"e": 2.3, "plat": 0.4, "val": 2})
	_ogen(m)
	# onderkaak en slagtandjes
	d.bol(44, 76.5 + open_ * 0.45, 13, 6.8 + open_ * 0.35, C["l"], {"e": 2.4, "plat": 0.15, "val": 1})
	_mond(m)
	for s: float in [-1.0, 1.0]: d.hoeken([[44 + s * 9.5, 68], [44 + s * 16, 68], [44 + s * 15.5, 77], [44 + s * 12, 80]], C["t"], {"glad": 1, "rond": 2.0, "rand": 0.4, "val": 1})
	_slurf(SLURF[gevoel])
	_hoed()

## Sip: de slurf gaat links achter zijn oor langs, om zijn hals, en de punt komt rechts weer tevoorschijn. De oren hangen eroverheen.
func voor(_m: Dictionary) -> void:
	if oor != "hang": return
	_slurf([[76, 74, 6], [68, 82, 5.6], [57, 87, 5], [45, 89, 4.4], [34, 87, 4]])
	_oren()
func _poot() -> void: pass                    # hij denkt met zijn slurf tegen zijn slaap

func _oren() -> void:
	for s: float in [-1.0, 1.0]:
		var st := oor
		if st == "scheef": st = "perk" if s > 0 else "rust"
		# [midden x, midden y, halve breedte, halve hoogte, hoek]
		var q: Array = {"perk": [27.0, 44.0, 16.0, 21.0, 14.0], "hang": [30.5, 57.0, 10.5, 21.0, -5.0], "plat": [27.0, 52.0, 14.5, 18.0, 24.0]}.get(st, [27.0, 50.0, 15.5, 21.0, 4.0])
		for laag in 2:
			var f := 1.0 if laag == 0 else 0.66
			var h := deg_to_rad(s * float(q[4]))
			var p: Array = []
			for i in 18:
				var a := TAU * i / 18.0
				var w := Vector2(cos(a) * q[2] * f * (1.0 - 0.22 * sin(a)), sin(a) * q[3] * f).rotated(h)
				p.append([44 + s * q[0] + w.x, q[1] + w.y + laag])
			if laag == 0: d.hoeken(p, C["d"], {"rond": 4.0, "rand": 0.45})
			else: d.hoeken(p, C["e"], {"op": true, "rond": 3.0, "plat": 0.4})

func _slurf(punten: Array) -> void:
	var licht: Color = C["b"].lerp(C["l"], 0.3)
	var as_: Array[Vector3] = []
	var n := punten.size() - 1
	for i in n * 6 + 1:
		var a := mini(i / 6, n - 1)
		var t := i / 6.0 - a
		var w: Array = []
		for k in [maxi(a - 1, 0), a, a + 1, mini(a + 2, n)]: w.append(Vector3(punten[k][0], punten[k][1], punten[k][2]))
		as_.append((w[1] as Vector3).cubic_interpolate(w[2], w[0], w[3], t))
	var li: Array = []
	var re: Array = []
	var eind := as_.size() - 1
	for i in as_.size():
		var r := as_[mini(i + 1, eind)] - as_[maxi(i - 1, 0)]
		var q := Vector2(-r.y, r.x).normalized() * as_[i].z
		li.append([as_[i].x + q.x, as_[i].y + q.y])
		re.push_front([as_[i].x - q.x, as_[i].y - q.y])
	# een ronde punt
	var r := as_[eind] - as_[eind - 1]
	var vooruit := Vector2(r.x, r.y).normalized()
	for h in [60, 30, 0, -30, -60]:
		var q := vooruit.rotated(deg_to_rad(h)) * as_[eind].z
		li.append([as_[eind].x + q.x, as_[eind].y + q.y])
	d.hoeken(li + re, licht, {"rond": 4.0, "rand": 0.45, "val": 2})
	# de bovenkant loopt over in het voorhoofd
	if punten[0][1] < 56: d.bol(punten[0][0], punten[0][1] - 1, 7.5, 7.5, licht, {"plat": 0.5})
	# rimpels
	for i in range(9, eind - 2, 5):
		var l: Array = li[i]
		var m := as_[i]
		d.lijn(lerpf(l[0], m.x, 0.25), lerpf(l[1], m.y, 0.25), lerpf(l[0], m.x, 1.1), lerpf(l[1], m.y, 1.1), C["d"])
	d.stip(as_[eind].x + vooruit.x, as_[eind].y + vooruit.y, 2.0, 1.6, (C["e"] as Color).darkened(0.18))

func _hoed() -> void:
	# een beetje scheef, een maatje te klein
	var kant := func(x: float, y: float) -> Array:
		var q := Vector2(x, y).rotated(deg_to_rad(7.0))
		return [45.0 + q.x, 31.0 + q.y]
	d.hoeken([kant.call(-12, 0), kant.call(-13.5, -23), kant.call(13.5, -23), kant.call(12, 0)], HOED, {"rond": 4.0})
	d.hoeken([kant.call(-12.2, -1), kant.call(-12.6, -7), kant.call(12.6, -7), kant.call(12.2, -1)], GOUD, {"rond": 3.0})
	d.bol(45, 32, 20, 4.0, HOED, {"hoek": 7.0, "rand": 0.4, "val": 3, "e": 2.4})

func _strik(y: float) -> void:
	for s: float in [-1.0, 1.0]:
		d.hoeken([[44, y], [44 + s * 13, y - 6], [44 + s * 14.5, y], [44 + s * 13, y + 7]], GOUD, {"rand": 0.6, "glad": 1, "rond": 2.0, "val": 1})
	d.bol(44, y + 0.5, 3.4, 3.8, GOUD.darkened(0.12), {"rand": 0.5})
