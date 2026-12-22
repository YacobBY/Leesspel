# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het licht van de avond op een plek: een materiaal voor alles wat los staat of beweegt. De lichtjes uit plek.json tellen mee, dus wie
## bij een lamp staat wordt warm. Het rekenwerk zit in avond.gdshader.
##   var m := Avondlicht.materiaal(Platen.plek("strand"))
##   m = Avondlicht.materiaal(plek, true)                        # voor dingen: wat licht geeft blijft helder
##   m = Avondlicht.materiaal(plek, false, 0.5)                  # voor dieren en spullen: half zo donker, anders zoek je ze
##   Avondlicht.zet_neer(m, toneel.get_global_transform())       # telkens als het toneel verschuift of van maat verandert

const SHADER := preload("res://schermen/wereld/avond.gdshader")
const MEEST := 16
const GEWOON := Color("ffd27a")      ## Palet.LICHT_D: een lichtje zonder eigen kleur

static func materiaal(plek: Dictionary, gloeit := false, lichter := 0.0) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = SHADER
	m.set_shader_parameter("gloeit", gloeit)
	var a: Dictionary = plek.get("avond", {})
	var t: Array = a.get("tint", [0.5, 0.59, 0.86])
	m.set_shader_parameter("tint", Vector3(t[0], t[1], t[2]).lerp(Vector3(0.94, 0.90, 0.96), lichter))
	var waar := PackedVector4Array()
	var kleur := PackedVector3Array()
	for l: Array in a.get("lichtjes", []).slice(0, MEEST):
		var k := Color(str(l[3])) if l.size() > 3 else GEWOON
		waar.append(Vector4(l[0], l[1], l[2], 0.0))
		kleur.append(Vector3(k.r, k.g, k.b))
	m.set_shader_parameter("aantal", waar.size())
	waar.resize(MEEST)
	kleur.resize(MEEST)
	m.set_shader_parameter("lichtjes", waar)
	m.set_shader_parameter("warmte", kleur)
	return m

## Hetzelfde licht, voor een ding met een eigen avondplaat `nacht` bij zijn eerste beeldje `dag`.
static func met_plaat(m: ShaderMaterial, dag: Platen.Plaat, nacht: Platen.Plaat) -> ShaderMaterial:
	var n := m.duplicate() as ShaderMaterial
	n.set_shader_parameter("eigen", true)
	n.set_shader_parameter("dag", Vector4i(dag.tex.region.position.x, dag.tex.region.position.y, dag.maat().x, dag.maat().y))
	n.set_shader_parameter("nacht", Vector4i(nacht.tex.region.position.x, nacht.tex.region.position.y, nacht.maat().x, nacht.maat().y))
	n.set_shader_parameter("dag_schuif", Vector2i(dag.schuif))
	n.set_shader_parameter("nacht_schuif", Vector2i(nacht.schuif))
	return n

static func zet_neer(m: ShaderMaterial, t: Transform2D) -> void:
	m.set_shader_parameter("nul", t.origin)
	m.set_shader_parameter("schaal", t.x.x)
