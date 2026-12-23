# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De kas heeft twee standen. A (de gewone plaat): het sneeuwt binnen, buiten is het droge herfst. B (`winter`, na het rijm): binnen is alles
## groen, buiten ligt de sneeuw. plek.gd, glas.gd en modellen.gd vragen dat zelf aan Jaar.nu.
const REGELS := {"herfst": {"gelijk": true}, "lente": {"gelijk": true}}
