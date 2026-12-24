# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het perron zonder tijd is er alleen in de nazomer van aflevering 6: elk jaargetijde is de gewone plek.
const REGELS := {"herfst": {"gelijk": true}, "winter": {"gelijk": true}, "lente": {"gelijk": true}}
