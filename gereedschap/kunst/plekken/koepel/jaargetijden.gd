# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Binnen in de koepel is het altijd lamplicht; de plek bestaat alleen in aflevering 4. Wat er buiten is (nacht, warme lucht, dag) zit in het ding `spleet`.
const REGELS := {
	"alle": {"laat": ["*"], "kaal": ["*"]},
	"herfst": {"gelijk": true},
	"winter": {"gelijk": true},
	"lente": {"gelijk": true},
}
