# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het kikkerkoor van aflevering 5: maat en kleuren, voor het beeldje (kern/figuren5.gd), het portret (kern/kikker_portret.gd) en de emmer (tas/afl5.gd).
## maat, lijf, tekening op de rug, buik, mond
const KOOR := {
	"boem": {"maat": 1.0, "b": Color("#8CC56C"), "d": Color("#69A457"), "l": Color("#F3F3C0"), "m": Color("#47754B"), "dik": 1.08},
	"hik": {"maat": 0.86, "b": Color("#F5AE62"), "d": Color("#DE8748"), "l": Color("#FFF0CC"), "m": Color("#96543C"), "dik": 0.92},
	"piep": {"maat": 0.72, "b": Color("#86BBE8"), "d": Color("#5F95CF"), "l": Color("#EAF6FC"), "m": Color("#3F6296"), "dik": 0.96},
}
