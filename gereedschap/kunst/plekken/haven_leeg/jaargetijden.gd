# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De lege haven bestaat alleen in de lente van aflevering 5: geen enkel jaargetijde verandert er iets aan. De tweede stand (de zee is terug)
## is geen jaargetijde maar een laag: zie `vol` in plek.gd.
const REGELS := {"herfst": {"gelijk": true}, "winter": {"gelijk": true}, "lente": {"gelijk": true}}
