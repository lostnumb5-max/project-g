extends Node

# ==========================================
# BANCO DE DADOS DE INIMIGOS
# Adicione novos arquétipos em ENEMY_TYPES
# e novas composições de andar em FLOOR_DATA
# ==========================================

const ENEMY_TYPES: Dictionary = {
	"goblin_dagger": {
		"display_name": "Goblin Adaga",
		"weapon_range": "short",
		"base_stats":   {"hp": 35, "attack": 7,  "action_speed": 0.32},
		"multipliers":  {"hp": 7,  "attack": 2,  "action_speed": 0.010},
		"personality":  {"arraigo": -10, "postura": 50, "mira": -40, "coesao": 20,  "tatica": -60},
		"preferred_zones": ["ENEMY_FRONT", "ENEMY_LEFT"],
	},
	"goblin_sword": {
		"display_name": "Goblin Espada",
		"weapon_range": "short",
		"base_stats":   {"hp": 50, "attack": 10, "action_speed": 0.25},
		"multipliers":  {"hp": 10, "attack": 3,  "action_speed": 0.008},
		"personality":  {"arraigo": -30, "postura": 60, "mira": -50, "coesao": 10,  "tatica": -50},
		"preferred_zones": ["ENEMY_FRONT", "ENEMY_RIGHT"],
	},
	"goblin_mage": {
		"display_name": "Goblin Mago",
		"weapon_range": "long",
		"base_stats":   {"hp": 30, "attack": 14, "action_speed": 0.20},
		"multipliers":  {"hp": 6,  "attack": 4,  "action_speed": 0.005},
		"personality":  {"arraigo": -50, "postura": -70, "mira": 60, "coesao": -20, "tatica": 70},
		"preferred_zones": ["ENEMY_BACK", "ENEMY_RIGHT"],
	},
}

# Chave: "andar_subnivel"
# enemy_count: quantos inimigos sortear do pool
# pool: lista de candidatos com tipo, nível e peso (weight)
const FLOOR_DATA: Dictionary = {
	"1_1": {
		"enemy_count": 2,
		"pool": [
			{"type": "goblin_dagger", "level": 1, "weight": 1},
		],
	},
	"1_2": {
		"enemy_count": 2,
		"pool": [
			{"type": "goblin_dagger", "level": 1, "weight": 1},
			{"type": "goblin_sword",  "level": 1, "weight": 1},
		],
	},
	"1_3": {  # chefe do andar 1
		"enemy_count": 1,
		"pool": [
			{"type": "goblin_sword", "level": 3, "weight": 1},
		],
	},
	"2_1": {
		"enemy_count": 2,
		"pool": [
			{"type": "goblin_mage",   "level": 2, "weight": 1},
			{"type": "goblin_sword",  "level": 1, "weight": 1},
			{"type": "goblin_dagger", "level": 2, "weight": 1},
		],
	},
}

# ==========================================
# SPAWNER
# ==========================================
func spawn_enemies(floor_num: int, sublevel: int) -> Array:
	var key  = "%d_%d" % [floor_num, sublevel]
	var data = FLOOR_DATA.get(key, null)

	if data == null:
		push_warning("EnemyDatabase: sem dados para '%s'. Usando fallback 1_1." % key)
		data = FLOOR_DATA["1_1"]

	var pool: Array = data["pool"].duplicate(true)
	var count: int  = data["enemy_count"]

	# Sorteio ponderado (weighted shuffle)
	_weighted_shuffle(pool)
	var chosen = pool.slice(0, min(count, pool.size()))

	var result: Array = []
	for entry in chosen:
		result.append(_create_battler(entry["type"], entry["level"]))
	return result

func _create_battler(type_id: String, level: int) -> Battler:
	var tmpl = ENEMY_TYPES[type_id]
	var b    = Battler.new()

	b.char_name    = tmpl["display_name"]
	b.team         = Battler.Team.ENEMY
	b.weapon_range = tmpl["weapon_range"]

	# Stats: base + (multiplicador × nível-1) × variância ±10%
	var base     = tmpl["base_stats"]
	var mult     = tmpl["multipliers"]
	var variance = randf_range(0.90, 1.10)

	b.max_hp       = maxi(1, int((base["hp"]     + mult["hp"]     * (level - 1)) * variance))
	b.hp           = b.max_hp
	b.attack       = maxi(1, int((base["attack"] + mult["attack"] * (level - 1)) * variance))
	b.action_speed = base["action_speed"] + mult["action_speed"] * (level - 1)

	# Personalidade
	var pers  = tmpl["personality"]
	b.arraigo = pers["arraigo"]
	b.postura = pers["postura"]
	b.mira    = pers["mira"]
	b.coesao  = pers["coesao"]
	b.tatica  = pers["tatica"]

	# Zona inicial aleatória entre as preferidas
	var zones: Array = tmpl["preferred_zones"]
	b.zone = _name_to_zone(zones[randi() % zones.size()])

	return b

# ==========================================
# UTILITÁRIOS
# ==========================================
func get_battles_per_floor(floor_num: int) -> int:
	var count = 0
	for key in FLOOR_DATA:
		if int(key.split("_")[0]) == floor_num:
			count += 1
	return max(count, 1)

func _weighted_shuffle(pool: Array) -> void:
	# Ordena por peso aleatório ponderado
	pool.sort_custom(func(a, b):
		return (randf() * a["weight"]) > (randf() * b["weight"])
	)

func _name_to_zone(name: String) -> int:
	match name:
		"ENEMY_FRONT": return Battler.ZoneID.ENEMY_FRONT
		"ENEMY_LEFT":  return Battler.ZoneID.ENEMY_LEFT
		"ENEMY_RIGHT": return Battler.ZoneID.ENEMY_RIGHT
		"ENEMY_BACK":  return Battler.ZoneID.ENEMY_BACK
	return Battler.ZoneID.ENEMY_BACK
