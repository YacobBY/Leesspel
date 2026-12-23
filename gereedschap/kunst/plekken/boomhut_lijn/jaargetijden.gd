# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Deze plek bestaat alleen in de herfst van aflevering 2: plek.gd zet de herfst zelf aan, ook als er "zomer" gebakken wordt.
const REGELS := {
	"alle": {"bomen": ["kruin", "blad_boven", "dwarrel"], "laat": ["klimop", "rank", "kast", "lijnblik", "blik", "draden"], "grond": {"eigen/dek": "", "eigen/hutvloer": ""}},
}
