# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het licht op een plek: een materiaal voor alles wat los staat of beweegt. De lichtjes uit plek.json tellen mee, dus wie
## bij een lamp staat wordt warm. Het rekenwerk zit in avond.gdshader. Overdag, zonder gekozen kleur, is er geen materiaal nodig.
##   var m := Avondlicht.materiaal(Platen.plek("strand"))
##   m = Avondlicht.materiaal(plek, true)                        # voor dingen: wat licht geeft blijft helder
##   m = Avondlicht.materiaal(plek, false, 0.5)                  # voor dieren en spullen: half zo donker, anders zoek je ze
##   m = Avondlicht.materiaal(plek, true, 0.0, "nacht")          # donkerder dan de avond; "dag" = geen licht, alleen om blad te verven
##   Avondlicht.zet_neer(m, toneel.get_global_transform())       # telkens als het toneel verschuift of van maat verandert
##   m = Avondlicht.met_blad(m, masker, "roze", "dof")           # blad en bloesem in een andere kleur (en die van hiervoor, voor een golf)
##   m = Avondlicht.van_plaat(m, Platen.beeld(id))               # voor avond.png zelf

const SHADER := preload("res://schermen/wereld/avond.gdshader")
const MEEST := 16
const GEWOON := Color("ffd27a")      ## Palet.LICHT_D: een lichtje zonder eigen kleur
const BIJ := Vector3(10.0, 8.0, 24.0) / 255.0
const NACHT := Vector3(0.50, 0.56, 0.74)
## De kleuren van blad en bloesem, van licht naar donker. Dezelfde rijen als in gereedschap/kunst/erbij/kleur.gd.
const RIJ := {
	"dof": ["f0d898", "dfbc78", "c99f60", "b08453", "936b4b", "765347", "5d4443"],
	"goud": ["fff3b8", "ffe28a", "f9cb62", "ebb04c", "cb8e47", "a47148", "805a46"],
	"rood": ["ffd2b0", "f9a98a", "eb8069", "d65f57", "b44a50", "8e3f4d", "6f3849"],
	"roze": ["ffe9ec", "fccfdb", "f4afc6", "e48fb0", "c6739c", "a05f8a", "7d5177"],
	# In de lente is een boom niet van goud: bloesem waar het licht valt, en jong groen daaronder.
	"goud_lente": ["fffbd6", "fff2a0", "f5de68", "cfd862", "9dc25b", "6f9f55", "4d7a4c"],
	"rood_lente": ["ffe6dc", "ffc2b4", "f7938c", "dd7072", "a9b061", "6f9f55", "4d7a4c"],
	"roze_lente": ["fff0f2", "fdd6e0", "f6b4ca", "e592b2", "b9ad7c", "79a35c", "4d7a4c"],
}

static func materiaal(plek: Dictionary, gloeit := false, lichter := 0.0, licht := "avond") -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = SHADER
	if licht == "dag":
		m.set_shader_parameter("tint", Vector3.ONE)
		m.set_shader_parameter("bij", Vector3.ZERO)
		return m
	m.set_shader_parameter("gloeit", gloeit)
	var a: Dictionary = plek.get("avond", {})
	var t: Array = a.get("tint", [0.5, 0.59, 0.86])
	m.set_shader_parameter("tint", Vector3(t[0], t[1], t[2]).lerp(Vector3(0.94, 0.90, 0.96), lichter))
	if licht == "nacht":
		m.set_meta("dieper", NACHT.lerp(Vector3.ONE, lichter * 0.7))
		m.set_shader_parameter("dieper", m.get_meta("dieper"))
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

## Hetzelfde licht, met blad en bloesem in een gekozen kleur. `masker` is even groot als de plaat; "" als kleur = zoals het gebakken is.
static func met_blad(m: ShaderMaterial, masker: Texture2D, kleur: String, was := "") -> ShaderMaterial:
	if masker == null or not (RIJ.has(kleur) or RIJ.has(was)): return m
	if Platen.jaargetijde() == "lente":
		if RIJ.has(kleur + "_lente"): kleur += "_lente"
		if RIJ.has(was + "_lente"): was += "_lente"
	var n := m.duplicate() as ShaderMaterial
	var rij := PackedVector3Array()
	for k: String in [kleur, was]:
		for c: String in RIJ.get(k, RIJ["dof"]): rij.append(Vector3(Color(c).r, Color(c).g, Color(c).b))
	n.set_shader_parameter("heeft_blad", true)
	n.set_shader_parameter("blad", masker)
	n.set_shader_parameter("rij", rij)
	n.set_shader_parameter("verft", RIJ.has(kleur))
	n.set_shader_parameter("verfde", RIJ.has(was))
	return n

## Hetzelfde licht, voor een plaat waar de avond al in zit: alleen nieuw blad, de nacht en een lampje komen erbij. `dag` = even groot, of null.
static func van_plaat(m: ShaderMaterial, dag: Texture2D = null) -> ShaderMaterial:
	var n := m.duplicate() as ShaderMaterial
	n.set_shader_parameter("gebakken", true)
	n.set_shader_parameter("heeft_dag", dag != null)
	if dag != null: n.set_shader_parameter("dagplaat", dag)
	return n

## De zon komt op: het diepste donker trekt weg. 0 = nacht, 1 = bijna dag.
static func zet_gloed(m: ShaderMaterial, gloed: float) -> void:
	if m.has_meta("dieper"): m.set_shader_parameter("dieper", (m.get_meta("dieper") as Vector3).lerp(Vector3.ONE * 0.99, gloed))

static func zet_neer(m: ShaderMaterial, t: Transform2D) -> void:
	m.set_shader_parameter("nul", t.origin)
	m.set_shader_parameter("schaal", t.x.x)
