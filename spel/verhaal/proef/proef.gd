# SPDX-License-Identifier: GPL-3.0-or-later
extends Node
## Een proefje van een minuut: kijken, een zin lezen, kiezen door te lezen, en het dier praat terug. Het laat zien hoe een
## verhaal schermen en bladen vraagt; het echte verhaal komt als gegevens in spel/verhaal/<aflevering>/ en vervangt dit.

func speel() -> void:
	var h := Hoofd.nu
	var wereld := await h.ga("wereld", {"plek": "vijver"})
	await h.vraag("gesprek", {"wie": "vos", "zin": "Hoi! Tik maar op de eend."})
	await wereld.getikt
	if not Hoofd.rust: await get_tree().create_timer(1.6).timeout
	await h.vraag("lezen", {"wie": "vos", "vraag": "Wat doet de eend?", "zinnen": ["De eend zoekt een visje."]})
	var u := await h.vraag("lezen", {"wie": "vos", "gevoel": "blij", "vraag": "Knap gelezen! Waar gaan we heen?",
		"zinnen": ["We gaan naar het bos.", "Ik wil in de boot.", "Kom, we zoeken de kikker."]})
	var zegt: String = ["Het bos! Daar ruikt het naar mos.", "Stap maar in. De boot wiebelt wel!", "Stil. Ik hoor hem al kwaken."][int(u.get("keuze", 0))]
	Staat.zet("proef_gelezen")
	await h.vraag("gesprek", {"wie": "vos", "gevoel": "blij", "zin": zegt})
	h.stop_verhaal()
	h.ga("titel")
