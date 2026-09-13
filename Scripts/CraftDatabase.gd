extends Node

# ==========================================
# CATEGORIAS DE FABRICAÇÃO
# ==========================================
const CATEGORIAS: Dictionary = {
	"armas": {
		"label": "Armas",
		"subtipos": { "espadas": "Espadas", "adagas": "Adagas", "arcos": "Arcos" }
	},
	"escudos": {
		"label": "Escudos",
		"subtipos": { "escudos": "Escudos" }
	},
	"armaduras": {
		"label": "Armaduras",
		"subtipos": {
			"capacetes": "Capacetes",
			"peitorais": "Peitoral",
			"luvas":     "Luvas",
			"botas":     "Botas",
		}
	},
	"acessorios": {
		"label": "Acessórios",
		"subtipos": { "colares": "Colares", "aneis": "Anéis", "brincos": "Brincos" }
	},
}

# ==========================================
# RECEITAS: item_id -> { categoria, subtipo, materiais: [{item_id, qty}] }
# ==========================================
const RECIPES: Dictionary = {
	# ── Rank F — Couro / Ferro ─────────────────────────────────────────
	"espada_ferro": {
		"categoria": "armas", "subtipo": "espadas",
		"materiais": [{"item_id": "lingote_ferro", "qty": 3}]
	},
	"adaga_osso": {
		"categoria": "armas", "subtipo": "adagas",
		"materiais": [{"item_id": "osso_triturado", "qty": 5}]
	},
	"escudo_madeira": {
		"categoria": "escudos", "subtipo": "escudos",
		"materiais": [{"item_id": "couro_bruto", "qty": 3}, {"item_id": "lingote_ferro", "qty": 1}]
	},
	"escudo_ferro": {
		"categoria": "escudos", "subtipo": "escudos",
		"materiais": [{"item_id": "lingote_ferro", "qty": 5}]
	},
	"elmo_couro": {
		"categoria": "armaduras", "subtipo": "capacetes",
		"materiais": [{"item_id": "couro_bruto", "qty": 3}]
	},
	"armadura_couro": {
		"categoria": "armaduras", "subtipo": "peitorais",
		"materiais": [{"item_id": "couro_bruto", "qty": 5}]
	},
	"luvas_couro": {
		"categoria": "armaduras", "subtipo": "luvas",
		"materiais": [{"item_id": "couro_bruto", "qty": 2}]
	},
	"botas_couro": {
		"categoria": "armaduras", "subtipo": "botas",
		"materiais": [{"item_id": "couro_bruto", "qty": 2}]
	},
	"colar_protetor": {
		"categoria": "acessorios", "subtipo": "colares",
		"materiais": [{"item_id": "couro_bruto", "qty": 2}, {"item_id": "lingote_ferro", "qty": 1}]
	},

	# ── Rank E — Bronze ────────────────────────────────────────────────
	"escudo_bronze": {
		"categoria": "escudos", "subtipo": "escudos",
		"materiais": [{"item_id": "lingote_bronze", "qty": 4}]
	},
	"armadura_bronze": {
		"categoria": "armaduras", "subtipo": "peitorais",
		"materiais": [{"item_id": "lingote_bronze", "qty": 4}, {"item_id": "couro_tratado", "qty": 2}]
	},
	"elmo_bronze": {
		"categoria": "armaduras", "subtipo": "capacetes",
		"materiais": [{"item_id": "lingote_bronze", "qty": 3}]
	},

	# ── Rank D — Aço / Osso ───────────────────────────────────────────
	"espada_aco": {
		"categoria": "armas", "subtipo": "espadas",
		"materiais": [{"item_id": "lingote_aco", "qty": 3}, {"item_id": "couro_tratado", "qty": 1}]
	},
	"arco_osseo": {
		"categoria": "armas", "subtipo": "arcos",
		"materiais": [{"item_id": "osso_magico", "qty": 5}, {"item_id": "couro_tratado", "qty": 2}]
	},
	"escudo_aco": {
		"categoria": "escudos", "subtipo": "escudos",
		"materiais": [{"item_id": "lingote_aco", "qty": 4}]
	},
	"armadura_aco": {
		"categoria": "armaduras", "subtipo": "peitorais",
		"materiais": [{"item_id": "lingote_aco", "qty": 4}, {"item_id": "couro_tratado", "qty": 2}]
	},
	"elmo_osseo": {
		"categoria": "armaduras", "subtipo": "capacetes",
		"materiais": [{"item_id": "osso_magico", "qty": 4}]
	},

	# ── Rank C — Lagarto ──────────────────────────────────────────────
	"garra_lagarta": {
		"categoria": "armas", "subtipo": "adagas",
		"materiais": [{"item_id": "escama_crua", "qty": 3}, {"item_id": "garra_endurecida", "qty": 2}]
	},
	"escama_lagarta": {
		"categoria": "armaduras", "subtipo": "peitorais",
		"materiais": [{"item_id": "escama_crua", "qty": 6}]
	},

	# ── Rank B — Sombrio ──────────────────────────────────────────────
	"espada_sombria": {
		"categoria": "armas", "subtipo": "espadas",
		"materiais": [{"item_id": "aco_negro", "qty": 4}, {"item_id": "cristal_sombrio", "qty": 2}]
	},
	"escudo_sombrio": {
		"categoria": "escudos", "subtipo": "escudos",
		"materiais": [{"item_id": "aco_negro", "qty": 3}, {"item_id": "cristal_sombrio", "qty": 1}]
	},
	"armadura_sombria": {
		"categoria": "armaduras", "subtipo": "peitorais",
		"materiais": [{"item_id": "aco_negro", "qty": 5}, {"item_id": "cristal_sombrio", "qty": 2}]
	},
	"elmo_sombrio": {
		"categoria": "armaduras", "subtipo": "capacetes",
		"materiais": [{"item_id": "aco_negro", "qty": 3}, {"item_id": "cristal_sombrio", "qty": 1}]
	},
}

# ==========================================
# MATERIAIS DE FORTIFICAÇÃO
# item_id -> { bonus_tipo, bonus, compativel, efeito }
# ==========================================
const FORT_MATERIALS: Dictionary = {
	"runa_ataque_menor": {
		"bonus_tipo": "ataque", "bonus": 5,
		"compativel": ["ARMA_DIR"],
		"efeito": "+5 ATQ",
	},
	"runa_ataque": {
		"bonus_tipo": "ataque", "bonus": 12,
		"compativel": ["ARMA_DIR"],
		"efeito": "+12 ATQ",
	},
	"runa_defesa_menor": {
		"bonus_tipo": "defesa", "bonus": 3,
		"compativel": ["ARMA_ESQ", "CAPACETE", "TORSO", "LUVAS", "BOTAS", "COLAR"],
		"efeito": "+3 DEF",
	},
	"runa_defesa": {
		"bonus_tipo": "defesa", "bonus": 8,
		"compativel": ["ARMA_ESQ", "CAPACETE", "TORSO", "LUVAS", "BOTAS"],
		"efeito": "+8 DEF",
	},
	"cristal_poder": {
		"bonus_tipo": "ataque", "bonus": 20,
		"compativel": ["ARMA_DIR", "ARMA_ESQ"],
		"efeito": "+20 ATQ",
	},
	"cristal_guardiao": {
		"bonus_tipo": "defesa", "bonus": 15,
		"compativel": ["CAPACETE", "TORSO", "LUVAS", "BOTAS", "ARMA_ESQ"],
		"efeito": "+15 DEF",
	},
}

# ==========================================
# API
# ==========================================
func get_recipe(item_id: String) -> Dictionary:
	return RECIPES.get(item_id, {})

func get_fort_material(item_id: String) -> Dictionary:
	return FORT_MATERIALS.get(item_id, {})

func is_fort_material(item_id: String) -> bool:
	return FORT_MATERIALS.has(item_id)

func has_materials(item_id: String) -> bool:
	for mat in RECIPES.get(item_id, {}).get("materiais", []):
		if GameData.inventory.count(mat["item_id"]) < mat["qty"]:
			return false
	return RECIPES.has(item_id)

func consume_materials(item_id: String) -> void:
	for mat in RECIPES.get(item_id, {}).get("materiais", []):
		for _i in range(mat["qty"]):
			GameData.inventory.erase(mat["item_id"])

func get_recipes_for_subtype(categoria: String, subtipo: String) -> Array:
	var result: Array = []
	for iid in RECIPES:
		var r = RECIPES[iid]
		if r["categoria"] == categoria and r["subtipo"] == subtipo:
			result.append(iid)
	return result
