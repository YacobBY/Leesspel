# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Twee standen: de gewone plaat = er ligt een pak sneeuw binnen en buiten is het herfst; "winter" = de sneeuw is naar buiten, binnen is alles nat.
## Het verschil zelf staat in plek.gd en modellen.gd (na = Jaar.nu == "winter").
const REGELS := {"herfst": {"gelijk": true}, "lente": {"gelijk": true}, "winter": {"uit": ["ovenbed", "wolk"]}}
