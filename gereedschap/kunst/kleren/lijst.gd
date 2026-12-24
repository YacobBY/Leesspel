# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## ALLE KLEREN. Hier staat wat er is; hoe het eruitziet staat in stukken.gd.
##   naam      in E4, zoals het kind het leest       soort   hoofd hals gezicht rug
##   voor      wie het aan kan (anders allebei)      grap    een grapje, voor wie nieuwsgierig is
##   wenk      hoe je eraan komt, een korte zin (E4) voor wie op het lege vak tikt; zonder wenk zegt de kast dat hij nog ergens in het dal is
##   kleuren   naam -> de verf; de eerste is de gewone. Elke kleur heeft evenveel verf, in dezelfde volgorde, en binnen een stuk is geen verf dubbel
const WIT := "#FFFBF4"
const CREME := "#F6EAD2"
const GOUD := "#F4CB58"
const GOUD_D := "#D39F3C"
const BONT := "#D0964A"            ## het bont van elke bontmuts (kern/bontmuts.gd)
const BONT_D := "#7A5B45"

const STUKKEN := {
	# ------------------------------------------------------------------ hoofd
	"strohoed": {"naam": "strohoed", "soort": "hoofd", "kleuren": {"blauw": ["#EFD08A", "#6E9BDC"], "rood": ["#EFD08A", "#DB6A62"], "groen": ["#EFD08A", "#74AE76"]}},
	"wolmuts": {"naam": "muts met flappen", "soort": "hoofd", "kleuren": {"rood": ["#C0643F", "#EDB952", BONT, BONT_D], "blauw": ["#6E9BDC", "#44689F", BONT, BONT_D], "geel": ["#F4C95C", "#6E9BDC", BONT, BONT_D], "paars": ["#9F82C6", "#F2C860", BONT, BONT_D], "roze": ["#EE93AF", "#B85A7C", BONT, BONT_D]}},
	"slaapmuts": {"naam": "slaapmuts", "soort": "hoofd", "kleuren": {"blauw": ["#8DBCE4", "#5F86C4", "#F4CB58"], "roze": ["#F3B0C0", "#D9788F", "#F4CB58"]}},
	"piraat": {"naam": "hoed van een piraat", "soort": "hoofd", "kleuren": {"zwart": ["#5A5470", "#F4CB58", WIT], "rood": ["#B9524F", "#F4CB58", WIT]}},
	"toverhoed": {"naam": "hoed van een tovenaar", "soort": "hoofd", "kleuren": {"paars": ["#8A78C4", "#5F5398", "#F6D66C"], "blauw": ["#5C7FC4", "#3F5A98", "#F6D66C"], "groen": ["#5FA084", "#437862", "#F6D66C"]}},
	"feesthoed": {"naam": "feesthoed", "soort": "hoofd", "wenk": "Voor wie zes lintjes vindt.", "kleuren": {"roze": ["#F29CB4", "#FFE9A8", "#7CC4DC"], "blauw": ["#7DB4E4", "#FFF3D8", "#F08A7C"], "groen": ["#8CC88C", "#FFF0C4", "#EE8FB0"]}},
	"hogehoed": {"naam": "hoge hoed", "soort": "hoofd", "kleuren": {"zwart": ["#58526C", "#DB6A62"], "paars": ["#8A6CB4", "#F4CB58"]}},
	"regenhoed": {"naam": "regenhoed", "soort": "hoofd", "kleuren": {"geel": ["#F6CE52", "#DDA838"], "rood": ["#E2766A", "#BC5450"], "blauw": ["#78A8DC", "#5580BA"]}},
	"pet": {"naam": "pet", "soort": "hoofd", "kleuren": {"groen": ["#74AE76", "#EDBB4E", CREME], "rood": ["#DB6A62", "#5B7DBC", CREME], "blauw": ["#6E9BDC", "#DB6A62", CREME]}},
	"mijnhelm": {"naam": "helm met een lamp", "soort": "hoofd", "wenk": "Die krijg je van een buur, onder de grond.", "kleuren": {"geel": ["#F2C14E", "#CF9634", "#8A8FA6", "#FFF6C8"], "rood": ["#DE6E62", "#B4504C", "#8A8FA6", "#FFF6C8"]}},
	"kroon": {"naam": "kroon met sterren", "soort": "hoofd", "kleuren": {"goud": [GOUD, "#B98A35", "#FFF3B8"], "zilver": ["#C6CCDC", "#8C93AC", "#F6FAFF"]}},
	"krans": {"naam": "krans van bloemen", "soort": "hoofd", "kleuren": {"roze": ["#84B876", "#F5A9BE", WIT, GOUD], "blauw": ["#84B876", "#8FB4EC", WIT, GOUD], "geel": ["#84B876", "#F9D867", WIT, "#E59A4C"]}},
	"herfstkrans": {"naam": "krans van blad", "soort": "hoofd", "kleuren": {"rood": ["#A9744C", "#DD7650", "#EFB04C", "#C4524C"], "goud": ["#A9744C", "#F2C04E", "#FBE08C", "#D3963C"], "roze": ["#A9744C", "#EE93AF", "#FBD0DC", "#CC6488"]}},
	"oorwarmers": {"naam": "warme oren", "soort": "hoofd", "kleuren": {"blauw": ["#7DA9E4", CREME], "rood": ["#E27A74", CREME], "roze": ["#F3A9BC", CREME]}},
	"strik": {"naam": "grote strik", "soort": "hoofd", "kleuren": {"roze": ["#F08FAA", "#D26A88"], "rood": ["#DE6A62", "#B44C4A"], "blauw": ["#78A8E4", "#5580C0"]}},
	"paddenstoel": {"naam": "hoed van een paddenstoel", "soort": "hoofd", "kleuren": {"rood": ["#E0665C", WIT, "#F0DFC0"], "bruin": ["#B98560", "#F7E7CC", "#E8D3AE"]}},
	"eierschaal": {"naam": "halve schaal van een ei", "soort": "hoofd", "grap": true, "kleuren": {"wit": ["#FBF1DE", "#C49A6C"], "blauw": ["#BFE0EA", "#6C9CB4"]}},
	"vergiet": {"naam": "vergiet", "soort": "hoofd", "grap": true, "kleuren": {"groen": ["#9CD2BC", "#3F7A6C", "#6FB09A"], "grijs": ["#BBC3D4", "#646B84", "#98A0B8"], "rood": ["#E0786C", "#7C3C3E", "#BC5450"]}},
	"theemuts": {"naam": "theemuts", "soort": "hoofd", "grap": true, "kleuren": {"roze": ["#F6C0CC", "#DD7F96", "#FFE698"], "groen": ["#BBDDB0", "#6FA777", "#FFE698"]}},
	"bloempot": {"naam": "bloempot", "soort": "hoofd", "grap": true, "kleuren": {"geel": ["#B65C42", "#F0DDBC", "#5E4238", "#74AE66", "#F8D45E", "#B8763C"], "roze": ["#5F9CB4", "#F0DDBC", "#5E4238", "#74AE66", "#F49AB4", "#F6E08C"]}},
	"wasknijper": {"naam": "knijper op je oor", "soort": "hoofd", "grap": true, "kleuren": {"blauw": ["#6C9EE4", "#4A74B4"], "rood": ["#E2685E", "#B04844"], "hout": ["#E2B878", "#B4834C"]}},
	"oren_mol": {"naam": "oren aan een band", "soort": "hoofd", "grap": true, "kleuren": {"grijs": ["#A9A4BA", "#F3B4C2", "#8A6CB4"]}},
	"k_dop": {"naam": "dop als hoed", "soort": "hoofd", "voor": ["komma"], "grap": true, "kleuren": {"blauw": ["#5F94D8", "#3F68AC", "#EAF3FF"]}},
	# ------------------------------------------------------------------ hals
	"halsdoek": {"naam": "halsdoek", "soort": "hals", "kleuren": {"blauw": ["#6E9BDC", WIT], "rood": ["#DB6A62", WIT], "geel": ["#F4CB58", "#FFF8E4"], "groen": ["#74B27C", WIT], "roze": ["#EE97AE", WIT]}},
	"sjaal": {"naam": "sjaal", "soort": "hals", "kleuren": {"groen": ["#78B07C", CREME], "rood": ["#DB6A62", CREME], "blauw": ["#6E9BDC", CREME], "paars": ["#A98CCB", "#FBE3A4"]}},
	"vlinderdas": {"naam": "strik met stippen", "soort": "hals", "kleuren": {"paars": ["#A98CCB", "#7A60A2", WIT], "geel": ["#F3C850", "#C9963A", "#FFF8E4"], "rood": ["#DE6A62", "#AE4848", WIT], "blauw": ["#6E9BDC", "#4C70B0", WIT]}},
	"das": {"naam": "das met strepen", "soort": "hals", "kleuren": {"blauw": ["#5F86C8", "#40609C", GOUD], "rood": ["#D8635C", "#A64444", "#FBE3A4"], "groen": ["#6CA878", "#487C5A", "#FBE3A4"]}},
	"belletje": {"naam": "band met een belletje", "soort": "hals", "kleuren": {"rood": ["#DB6A62", GOUD, "#8A5F2C"], "blauw": ["#6E9BDC", GOUD, "#8A5F2C"], "groen": ["#74AE76", GOUD, "#8A5F2C"]}},
	"medaille": {"naam": "medaille", "soort": "hals", "wenk": "Die zit op je eerste post.", "kleuren": {"goud": ["#5F86C8", GOUD, "#FFF0B4"], "zilver": ["#D8635C", "#C2C8DA", "#F4F8FF"], "rood": ["#7DA9E4", "#D65C54", "#F8BCAC"]}},
	"kralen": {"naam": "ketting van kralen", "soort": "hals", "kleuren": {"bont": ["#EE8F98", "#F6CE62", "#7CB8DC"], "blauw": ["#7DA9E4", "#F6F0E4", "#5F86C4"], "schelp": ["#F6CDBE", "#FFF6E8", "#EBAE9C"]}},
	"slinger": {"naam": "slinger van bloemen", "soort": "hals", "kleuren": {"geel": ["#F8D45E", "#F2996A", "#FFF6E0"], "roze": ["#F29AB2", "#FFF6EC", "#F6CE62"], "blauw": ["#94B4F0", "#FFF6EC", "#F6CE62"]}},
	"kraag": {"naam": "kraag van papier", "soort": "hals", "kleuren": {"roze": ["#F9D3DC", "#D79AAE"], "wit": ["#FCF6EC", "#CFC6D8"]}},
	"sleutel": {"naam": "sleutel aan een touw", "soort": "hals", "kleuren": {"goud": ["#B98560", GOUD, "#A87830"], "zilver": ["#A8685C", "#C2C8DA", "#7E86A2"]}},
	"das_lang": {"naam": "das met te veel eind", "soort": "hals", "grap": true, "kleuren": {"bont": ["#DB6A62", "#F4CB58", "#6E9BDC"]}},
	"fluitje": {"naam": "fluitje aan een koord", "soort": "hals", "kleuren": {"zilver": ["#D8504C", "#BECADC", "#6F7896"]}},
	# ------------------------------------------------------------------ gezicht
	"bril": {"naam": "ronde bril", "soort": "gezicht", "kleuren": {"rood": ["#C8484C", "#FFF9DC"], "goud": ["#A8701C", "#FFF9DC"], "blauw": ["#3F68B4", "#FFF9DC"]}},
	"zonnebril": {"naam": "zonnebril", "soort": "gezicht", "kleuren": {"zwart": ["#3E3850", "#66608A", "#B8B4DC"], "roze": ["#D9587E", "#F59AB4", "#FFE0E8"], "blauw": ["#2F5CA8", "#74A8EC", "#DCECFF"]}},
	"duikbril": {"naam": "duikbril", "soort": "gezicht", "grap": true, "kleuren": {"blauw": ["#5F94C8", "#EE8C96", "#DDF4FF"], "groen": ["#5CA68A", "#F2CC74", "#DDF4FF"]}},
	"ooglapje": {"naam": "lapje voor je oog", "soort": "gezicht", "kleuren": {"zwart": ["#4A4458", "#6C6684"], "rood": ["#B4484A", "#DB6A62"]}},
	"snor": {"naam": "snor", "soort": "gezicht", "grap": true, "kleuren": {"zwart": ["#463C4C", "#7A6E8C"], "grijs": ["#969DB6", "#CDD3E4"], "rood": ["#BC5530", "#E28A58"]}},
	"wenkbrauwen": {"naam": "dikke wenkbrauwen", "soort": "gezicht", "grap": true, "kleuren": {"zwart": ["#4A4050"], "rood": ["#C45C34"], "grijs": ["#A2A9C0"]}},
	"sproeten": {"naam": "stippen op je wang", "soort": "gezicht", "kleuren": {"bruin": ["#74402C"], "groen": ["#2F8450"], "rood": ["#C04A3C"]}},
	"stervlek": {"naam": "ster op je wang", "soort": "gezicht", "kleuren": {"geel": ["#F6C834", "#FFF3B0"], "blauw": ["#5C92EC", "#D4E6FF"], "roze": ["#EE6C94", "#FFD8E4"]}},
	"rodeneus": {"naam": "neus als een bal", "soort": "gezicht", "grap": true, "kleuren": {"rood": ["#E4564E", "#FFC8BC"], "groen": ["#5CB468", "#DCF6D4"], "blauw": ["#5C92E0", "#DCEAFF"]}},
	# ------------------------------------------------------------------ rug
	"reistas": {"naam": "reistas", "soort": "rug", "voor": ["speler"], "kleuren": {"bruin": ["#E9B65C", "#A9704A"], "blauw": ["#7DA9E4", "#4F6CA6"], "rood": ["#E08A7C", "#A64C4A"], "groen": ["#8CC08A", "#4F8062"]}},
	"knapzak": {"naam": "knapzak", "soort": "rug", "voor": ["komma"], "kleuren": {"bruin": ["#C98A5C", "#A8714A"], "blauw": ["#7DA9E4", "#4F74B4"], "rood": ["#E08A7C", "#B4504C"]}},
	"rugzak": {"naam": "rugzak met een matje", "soort": "rug", "kleuren": {"groen": ["#7CB07A", "#548460", "#F0A070", "#D87C54"], "rood": ["#DD6E64", "#AC4A48", "#8CC4E0", "#6498BC"], "blauw": ["#6E9BDC", "#4A70B0", "#F6D06C", "#D4A440"]}},
	"cape": {"naam": "mantel", "soort": "rug", "kleuren": {"blauw": ["#5C84CC", "#F6CE62"], "rood": ["#D85C58", "#F6CE62"], "paars": ["#8C74C0", "#F6CE62"]}},
	"vlindervleugels": {"naam": "vleugels van een vlinder", "soort": "rug", "kleuren": {"roze": ["#F49CB6", "#FFF1B0", "#CC6488"], "blauw": ["#7CB0EC", "#FFF1B0", "#5478C4"], "geel": ["#F8CE58", "#FFF8E0", "#DE8C40"]}},
	"stippenschild": {"naam": "schild met stippen", "soort": "rug", "kleuren": {"rood": ["#DE5E54", "#5A4650"], "geel": ["#F6C84C", "#6A4E3C"]}},
	"deken": {"naam": "deken met ruiten", "soort": "rug", "kleuren": {"groen": ["#86B884", "#F6ECCC", "#54846A"], "rood": ["#D9706A", "#F8E0C0", "#AC4C50"], "blauw": ["#7CA4DC", "#F4ECD8", "#4E70B0"]}},
	"vlieger": {"naam": "vlieger op je rug", "soort": "rug", "wenk": "Die krijg je om op het feest van de vliegers.", "kleuren": {"bont": ["#E2706A", "#F8D05C", "#7CB4E4", "#9C6C48"], "groen": ["#7CBC84", "#FCE8A0", "#F09A74", "#9C6C48"]}},
	"opwinder": {"naam": "sleutel op je rug", "soort": "rug", "grap": true, "kleuren": {"goud": [GOUD, "#C08C34"], "zilver": ["#C2C9DA", "#8890AA"]}},
	"raket": {"naam": "raket van karton", "soort": "rug", "grap": true, "kleuren": {"rood": ["#F6EEDC", "#DE6458", "#FBE08C", "#F08A48", "#8A6248", "#8CCBE8"], "blauw": ["#F6EEDC", "#5C8CD8", "#FBE08C", "#F08A48", "#8A6248", "#F8D05C"]}},
	# ------------------------------------------------------------------ aflevering 3 (stukken3.gd)
	"mus": {"naam": "mus op je hoofd", "soort": "hoofd", "grap": true, "kleuren": {"bruin": ["#B98C62", "#7E5D45", "#F6EBDB", "#A9A3A8", "#E0A05C", "#3E3440"]}},
	"broek_kop": {"naam": "broek op je hoofd", "soort": "hoofd", "grap": true, "kleuren": {"groen": ["#84CBAE", "#FFF8EC", "#4F9A80"]}},
	"k_want": {"naam": "want als jas", "soort": "hals", "voor": ["komma"], "grap": true, "kleuren": {"geel": ["#F4CB58", "#FBE6A8", "#DB6A62"]}},
	"sjaal_mouw": {"naam": "sjaal met een mouw", "soort": "hals", "kleuren": {"rood": ["#DB6A62", CREME, "#9E434F"], "goud": ["#F2C04E", "#FFF8E8", "#A97030"], "roze": ["#EE93AF", "#FFF4F0", "#A65578"]}},
	# ------------------------------------------------------------------ aflevering 4
	"muts_ster": {"naam": "slaapmuts met een ster", "soort": "hoofd", "kleuren": {"nacht": ["#55639F", "#93A3DC", GOUD]}},
	"kroon_papier": {"naam": "kroon van papier", "soort": "hoofd", "kleuren": {"wit": ["#FBF7EC", "#8A879C", "#D9D3DC"], "krant": ["#F0E6D2", "#7C7686", "#CFC2B4"]}},
	"hoed_kijker": {"naam": "hoed met een kijker", "soort": "hoofd", "grap": true, "kleuren": {"groen": ["#6FA877", "#4A7C62", "#F0B45C", "#B97A3E", "#D6F2FA"], "blauw": ["#6E93D2", "#4A689E", "#F0B45C", "#B97A3E", "#DDF6EE"]}},
	"lantaarn": {"naam": "lantaarn aan een stok", "soort": "rug", "kleuren": {"groen": ["#9C6C48", "#4F9A86", "#FFF0B0", "#FFCF66"], "rood": ["#8A6248", "#D05C55", "#FFF3C4", "#FFC95C"]}},
	"sloffen": {"naam": "twee sloffen", "soort": "rug", "grap": true, "kleuren": {"rood": ["#E0716A", "#F8EAD0", "#B34C4E", "#A9744C", "#74484A"], "blauw": ["#78A4E2", "#F6EEDA", "#4C72B4", "#9C6C48", "#3E5078"]}},
	"staart_draak": {"naam": "staart van een draak", "soort": "rug", "grap": true, "kleuren": {"groen": ["#7CC4A6", "#FBD673", "#E58C9C"], "roze": ["#F2A0B6", "#FFE9A0", "#7FA8E0"]}},
	"mantel_ster": {"naam": "mantel met sterren", "soort": "rug", "kleuren": {"blauw": ["#5468B4", "#F6CE62", "#FFF3B8"], "paars": ["#7C64B4", "#F2C050", "#FFF0D0"]}},
	# ------------------------------------------------------------------ aflevering 5 (stukken5.gd)
	"laarzen": {"naam": "laarzen aan een touw", "soort": "rug", "voor": ["speler"], "grap": true, "kleuren": {"geel": ["#FBDC4A", "#FFF8DC", "#8A5F48", "#9C6A3C"]}},
	"hoed_imker": {"naam": "hoed van de imker", "soort": "hoofd", "kleuren": {"wit": ["#EFD08A", "#8A6246", "#FBF9F6", "#D9D3DE"]}},
	"sjaal_muts": {"naam": "sjaal van de muts", "soort": "hals", "kleuren": {"bont": ["#F6CD69", "#FFFBF4", "#EE9DB0"]}},
	"pompon": {"naam": "bol van de muts", "soort": "hoofd", "grap": true, "kleuren": {"wit": ["#FFFBF4", "#E3DCE6", "#EE9DB0", "#F6CD69"]}},
	"k_tulp": {"naam": "tulp als hoed", "soort": "hoofd", "voor": ["komma"], "grap": true, "kleuren": {"geel": ["#FACB4C", "#FFE48C", "#74AE66", "#94C67C"]}},
	# ------------------------------------------------------------------ aflevering 6 (stukken6.gd); de rode zegel is `medaille` in rood
	"k_komma": {"naam": "komma van goud", "soort": "hals", "wenk": "Die krijgt de muis van het hele dal.", "voor": ["komma"], "kleuren": {"goud": ["#6E9BDC", "#F6CB52", "#FFF3BE", "#C48A34"]}},
}

## De tas waar elk dier mee begon had zijn eigen bruin (kern/gast/): dat blijft zo, anders verspringt hij als je iets anders aantrekt.
const EIGEN := {"reistas": {"hond": ["#E9B65C", "#C98C44"], "poes": ["#B98560", "#855B42"], "vos": ["#A9744C", "#845A3B"]}}

static func verf(stuk: String, kleur := 0, dier := "") -> Array:
	var k: Array = STUKKEN[stuk]["kleuren"].values()[kleur]
	if kleur == 0: k = EIGEN.get(stuk, {}).get(dier, k)
	return k.map(func(c: String) -> Color: return Color(c))

static func voor(stuk: String) -> Array: return STUKKEN[stuk].get("voor", ["speler", "komma"])

## De dieren die dit stuk aan kunnen.
static func dieren(stuk: String) -> Array:
	return (["hond", "poes", "konijn", "vos"] if "speler" in voor(stuk) else []) + (["muis"] if "komma" in voor(stuk) else [])
