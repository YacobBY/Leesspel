# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De halte van de zon is er alleen in de winter van aflevering 4, en altijd bij dageraad. De plaat zelf is al winter; elk jaargetijde is gelijk.
const REGELS := {"alle": {}, "herfst": {"gelijk": true}, "winter": {"gelijk": true}, "lente": {"gelijk": true}}
