extends Node

# ==========================================
# ÁRVORES DE HABILIDADES
# ==========================================
# xp_per_level: XP de uso necessário para subir 1 nível na árvore (máx 10)
const TREES: Dictionary = {
	"fogo": {
		"nome":          "Fogo",
		"descricao":     "Domínio das chamas e do calor destrutivo.",
		"grimoire_id":   "grimorio_amarelo_fogo",
		"xp_per_level":  5,
	},
	"gelo": {
		"nome":          "Gelo",
		"descricao":     "Controle do frio e da imobilização.",
		"grimoire_id":   "grimorio_amarelo_gelo",
		"xp_per_level":  5,
	},
	"luz": {
		"nome":          "Luz",
		"descricao":     "Magia sagrada de cura e proteção.",
		"grimoire_id":   "grimorio_amarelo_luz",
		"xp_per_level":  5,
	},
}

# ==========================================
# HABILIDADES
# ==========================================
# type:         "damage" | "heal" | "buff" | "debuff" | "status" | "revive"
# target:       "enemy_zone" | "all_enemies" | "self" | "ally_zone" | "all_allies"
# tree:         tree_id  (vazio para grimórios verdes)
# tree_pos:     [col, row]  — posição no grid da árvore visual
# prereq:       "" ou skill_id  — habilidade pré-requisito
# prereq_level: nível mínimo que o pré-requisito deve ter
# max_level:    nível máximo dessa habilidade (upgrades com pontos da árvore)
# power:        escala de dano/cura por nível (multiplicado pelo level da skill)
const SKILLS: Dictionary = {

	# ── ÁRVORE DO FOGO ───────────────────────────────────────────
	#     [0]
	#  Bola de Fogo   (raiz)
	#     [0]
	#  Onda de Fogo   (req: Bola lv2)
	#     [0]
	#  Escudo Chamas  (req: Onda lv1)
	"bola_de_fogo": {
		"nome":         "Bola de Fogo",
		"descricao":    "Lança uma esfera de chamas em uma zona inimiga.",
		"tree":         "fogo",
		"tree_pos":     [0, 0],
		"prereq":       "",
		"prereq_level": 0,
		"max_level":    5,
		"mp_cost":      8,
		"type":         "damage",
		"target":       "enemy_zone",
		"power":        1.2,
		"element":      "fogo",
	},
	"onda_de_fogo": {
		"nome":         "Onda de Fogo",
		"descricao":    "Vaga de chamas que atinge todos os inimigos vivos.",
		"tree":         "fogo",
		"tree_pos":     [0, 1],
		"prereq":       "bola_de_fogo",
		"prereq_level": 2,
		"max_level":    5,
		"mp_cost":      18,
		"type":         "damage",
		"target":       "all_enemies",
		"power":        0.8,
		"element":      "fogo",
	},
	"escudo_de_chamas": {
		"nome":          "Escudo de Chamas",
		"descricao":     "Envolve o conjurador em chamas, aumentando DEF temporariamente.",
		"tree":          "fogo",
		"tree_pos":      [0, 2],
		"prereq":        "onda_de_fogo",
		"prereq_level":  1,
		"max_level":     3,
		"mp_cost":       12,
		"type":          "buff",
		"target":        "self",
		"power":         0.5,
		"element":       "fogo",
		"status_id":     "escudo_chamas",
		"status_rounds": 3,
	},

	# ── ÁRVORE DO GELO ───────────────────────────────────────────
	"lanca_de_gelo": {
		"nome":         "Lança de Gelo",
		"descricao":    "Projétil de gelo que perfura um inimigo.",
		"tree":         "gelo",
		"tree_pos":     [0, 0],
		"prereq":       "",
		"prereq_level": 0,
		"max_level":    5,
		"mp_cost":      8,
		"type":         "damage",
		"target":       "enemy_zone",
		"power":        1.1,
		"element":      "gelo",
	},
	"nevasca": {
		"nome":         "Nevasca",
		"descricao":    "Tempestade de gelo que atinge todos os inimigos.",
		"tree":         "gelo",
		"tree_pos":     [0, 1],
		"prereq":       "lanca_de_gelo",
		"prereq_level": 2,
		"max_level":    5,
		"mp_cost":      20,
		"type":         "damage",
		"target":       "all_enemies",
		"power":        0.7,
		"element":      "gelo",
	},

	# ── ÁRVORE DA LUZ ────────────────────────────────────────────
	"cura_menor": {
		"nome":         "Cura Menor",
		"descricao":    "Restaura HP de um aliado próximo.",
		"tree":         "luz",
		"tree_pos":     [0, 0],
		"prereq":       "",
		"prereq_level": 0,
		"max_level":    5,
		"mp_cost":      10,
		"type":         "heal",
		"target":       "ally_zone",
		"power":        1.0,
		"element":      "luz",
	},
	"cura_em_area": {
		"nome":         "Cura em Área",
		"descricao":    "Restaura HP de todos os aliados vivos.",
		"tree":         "luz",
		"tree_pos":     [0, 1],
		"prereq":       "cura_menor",
		"prereq_level": 2,
		"max_level":    5,
		"mp_cost":      25,
		"type":         "heal",
		"target":       "all_allies",
		"power":        0.6,
		"element":      "luz",
	},
	"ressurreicao": {
		"nome":         "Ressurreição",
		"descricao":    "Revive um aliado caído na mesma zona com 30% do HP máximo.",
		"tree":         "luz",
		"tree_pos":     [0, 2],
		"prereq":       "cura_em_area",
		"prereq_level": 3,
		"max_level":    3,
		"mp_cost":      35,
		"type":         "revive",
		"target":       "ally_zone",
		"power":        0.3,
		"element":      "luz",
	},

	# ── GRIMÓRIOS VERDES (avulsos, sem árvore) ───────────────────
	"toque_de_veneno": {
		"nome":          "Toque de Veneno",
		"descricao":     "Envenena um inimigo, causando dano ao longo do tempo.",
		"tree":          "",
		"tree_pos":      [0, 0],
		"prereq":        "",
		"prereq_level":  0,
		"max_level":     3,
		"mp_cost":       6,
		"type":          "status",
		"target":        "enemy_zone",
		"power":         0.3,
		"element":       "veneno",
		"grimoire_id":   "grimorio_verde_veneno",
		"status_id":     "veneno",
		"status_rounds": 3,
	},
	"aura_defensiva": {
		"nome":          "Aura Defensiva",
		"descricao":     "Aumenta DEF de todos os aliados por um round.",
		"tree":          "",
		"tree_pos":      [0, 0],
		"prereq":        "",
		"prereq_level":  0,
		"max_level":     3,
		"mp_cost":       14,
		"type":          "buff",
		"target":        "all_allies",
		"power":         0.4,
		"element":       "",
		"grimoire_id":   "grimorio_verde_aura",
		"status_id":     "aura_defensiva",
		"status_rounds": 2,
	},
}

# ==========================================
# GRIMÓRIOS
# ==========================================
const GRIMOIRES: Dictionary = {
	"grimorio_amarelo_fogo": {
		"nome":          "Grimório do Fogo",
		"tipo_grimorio": "amarelo",
		"tree_id":       "fogo",
		"raridade":      "incomum",
	},
	"grimorio_amarelo_gelo": {
		"nome":          "Grimório do Gelo",
		"tipo_grimorio": "amarelo",
		"tree_id":       "gelo",
		"raridade":      "incomum",
	},
	"grimorio_amarelo_luz": {
		"nome":          "Grimório da Luz",
		"tipo_grimorio": "amarelo",
		"tree_id":       "luz",
		"raridade":      "raro",
	},
	"grimorio_verde_veneno": {
		"nome":          "Grimório do Veneno",
		"tipo_grimorio": "verde",
		"skill_id":      "toque_de_veneno",
		"raridade":      "comum",
	},
	"grimorio_verde_aura": {
		"nome":          "Grimório da Aura",
		"tipo_grimorio": "verde",
		"skill_id":      "aura_defensiva",
		"raridade":      "incomum",
	},
}

# ==========================================
# FUNÇÕES DE CONSULTA
# ==========================================
func get_skill(skill_id: String) -> Dictionary:
	return SKILLS.get(skill_id, {})

func get_grimoire(grimoire_id: String) -> Dictionary:
	return GRIMOIRES.get(grimoire_id, {})

func get_tree_data(tree_id: String) -> Dictionary:
	return TREES.get(tree_id, {})

func is_grimoire(item_id: String) -> bool:
	return GRIMOIRES.has(item_id)

# Retorna skills de uma árvore ordenadas por row depois col
func skills_in_tree(tree_id: String) -> Array:
	var result: Array = []
	for sid in SKILLS:
		if SKILLS[sid].get("tree", "") == tree_id:
			result.append(sid)
	result.sort_custom(func(a, b):
		var pa = SKILLS[a]["tree_pos"]
		var pb = SKILLS[b]["tree_pos"]
		return pa[1] < pb[1] if pa[1] != pb[1] else pa[0] < pb[0])
	return result

# Verifica se uma skill está disponível para o jogador gastar um ponto nela
# (pré-requisito satisfeito e abaixo do max_level)
func can_upgrade(skill_id: String, skill_data: Dictionary) -> bool:
	var s = get_skill(skill_id)
	if s.is_empty():
		return false
	var levels: Dictionary = skill_data.get("skill_levels", {})
	var current = levels.get(skill_id, 0)
	if current >= s["max_level"]:
		return false
	var prereq = s.get("prereq", "")
	if prereq == "":
		# Raiz da árvore: disponível se a árvore estiver desbloqueada ou for skill verde
		var tree = s.get("tree", "")
		if tree != "" and not skill_data.get("trees", {}).has(tree):
			return false
		return true
	# Tem pré-requisito
	var prereq_lvl = levels.get(prereq, 0)
	return prereq_lvl >= s.get("prereq_level", 1)

# Aplica um grimório; retorna "" se ok, mensagem de erro caso contrário
func usar_grimorio(grimoire_id: String, skill_data: Dictionary) -> String:
	var g = get_grimoire(grimoire_id)
	if g.is_empty():
		return "Grimório inválido."
	match g["tipo_grimorio"]:
		"amarelo":
			var tid = g["tree_id"]
			if skill_data.get("trees", {}).has(tid):
				return "Árvore '%s' já desbloqueada." % TREES[tid]["nome"]
			skill_data["trees"][tid] = {"xp": 0, "level": 0, "points": 0}
			# Desbloqueia automaticamente a skill raiz (sem pré-requisito) em nível 1
			var levels: Dictionary = skill_data.get("skill_levels", {})
			for sid in skills_in_tree(tid):
				if SKILLS[sid].get("prereq", "") == "":
					levels[sid] = 1
					break
			skill_data["skill_levels"] = levels
			return ""
		"verde":
			var sid = g["skill_id"]
			var levels: Dictionary = skill_data.get("skill_levels", {})
			if levels.get(sid, 0) > 0:
				return "Habilidade já aprendida."
			levels[sid] = 1
			skill_data["skill_levels"] = levels
			return ""
		"azul":
			return "Grimório Azul: em desenvolvimento."
	return "Tipo de grimório desconhecido."

# Gasta um ponto da árvore para upar uma skill; retorna "" se ok
func spend_point(tree_id: String, skill_id: String, skill_data: Dictionary) -> String:
	var trees: Dictionary = skill_data.get("trees", {})
	if not trees.has(tree_id):
		return "Árvore não desbloqueada."
	var points = trees[tree_id].get("points", 0)
	if points <= 0:
		return "Sem pontos disponíveis."
	if not can_upgrade(skill_id, skill_data):
		return "Pré-requisito não satisfeito ou nível máximo atingido."
	trees[tree_id]["points"] = points - 1
	var levels: Dictionary = skill_data.get("skill_levels", {})
	levels[skill_id] = levels.get(skill_id, 0) + 1
	skill_data["skill_levels"] = levels
	return ""

# Retorna o nível atual da árvore (0-10) baseado no XP acumulado
func tree_level_from_xp(tree_id: String, xp: int) -> int:
	var xp_per = TREES.get(tree_id, {}).get("xp_per_level", 5)
	return mini(xp / xp_per, 10)

# Retorna lista de skills que o jogador pode usar em batalha
func usable_skills(skill_data: Dictionary) -> Array:
	var result: Array = []
	var levels: Dictionary = skill_data.get("skill_levels", {})
	for sid in levels:
		if levels[sid] > 0:
			result.append(sid)
	return result
