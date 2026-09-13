extends Node

# ==========================================
# BANCO DE DADOS DE INIMIGOS
# ==========================================

const ENEMY_TYPES: Dictionary = {

	# ══════════════════════════════════════
	# RANK F — Goblins (Andares 1-2)
	# ══════════════════════════════════════
	"goblin_dagger": {
		"display_name":    "Goblin Adaga",
		"weapon_range":    "short",
		"hp_base":         10, "mp_base": 0, "vel_base": 0.15, "den_base": 8,
		"base_stats":      {"forca":4,"destreza":7,"inteligencia":2,"agilidade":9,"constituicao":3,"weapon_damage":13},
		"multipliers":     {"forca":1,"destreza":1,"inteligencia":0,"agilidade":1,"constituicao":1,"weapon_damage":2},
		"personality":     {"arraigo":-10,"postura":50,"mira":-40,"coesao":20,"tatica":-60},
		"preferred_zones": ["ENEMY_FRONT","ENEMY_LEFT"],
		"drops": [
			{"item_id":"adaga_osso",  "chance":0.35},
			{"item_id":"botas_couro", "chance":0.12},
			{"item_id":"pocao_menor", "chance":0.20},
		],
	},
	"goblin_sword": {
		"display_name":    "Goblin Espada",
		"weapon_range":    "short",
		"hp_base":         10, "mp_base": 0, "vel_base": 0.15, "den_base": 12,
		"base_stats":      {"forca":6,"destreza":5,"inteligencia":2,"agilidade":5,"constituicao":4,"weapon_damage":13},
		"multipliers":     {"forca":1,"destreza":1,"inteligencia":0,"agilidade":0,"constituicao":1,"weapon_damage":2},
		"personality":     {"arraigo":-30,"postura":60,"mira":-50,"coesao":10,"tatica":-50},
		"preferred_zones": ["ENEMY_FRONT","ENEMY_RIGHT"],
		"drops": [
			{"item_id":"espada_ferro",   "chance":0.22},
			{"item_id":"escudo_madeira", "chance":0.18},
			{"item_id":"armadura_couro", "chance":0.12},
			{"item_id":"pocao_menor",    "chance":0.15},
		],
	},
	"goblin_mage": {
		"display_name":    "Goblin Mago",
		"weapon_range":    "long",
		"hp_base":         10, "mp_base": 20, "vel_base": 0.12, "den_base": 15,
		"base_stats":      {"forca":2,"destreza":4,"inteligencia":10,"agilidade":4,"constituicao":2,"weapon_damage":15},
		"multipliers":     {"forca":0,"destreza":0,"inteligencia":2,"agilidade":0,"constituicao":1,"weapon_damage":3},
		"personality":     {"arraigo":-50,"postura":-70,"mira":60,"coesao":-20,"tatica":70},
		"preferred_zones": ["ENEMY_BACK","ENEMY_RIGHT"],
		"enemy_skills": [
			{"status_id":"veneno", "mp_cost":6, "rounds":3, "target":"ally_zone", "use_chance":0.40},
		],
		"drops": [
			{"item_id":"brincos_prata",       "chance":0.25},
			{"item_id":"colar_protetor",      "chance":0.12},
			{"item_id":"elmo_couro",          "chance":0.15},
			{"item_id":"elixir_de_mp",        "chance":0.18},
			{"item_id":"grimorio_verde_veneno","chance":0.05},
		],
	},

	# ══════════════════════════════════════
	# RANK E — Orcs (Andares 3-4)
	# ══════════════════════════════════════
	"orc_warrior": {
		"display_name":    "Orc Guerreiro",
		"weapon_range":    "short",
		"hp_base":         30, "mp_base": 0, "vel_base": 0.12, "den_base": 22,
		"base_stats":      {"forca":10,"destreza":4,"inteligencia":1,"agilidade":4,"constituicao":8,"weapon_damage":20},
		"multipliers":     {"forca":2,"destreza":0,"inteligencia":0,"agilidade":0,"constituicao":2,"weapon_damage":3},
		"personality":     {"arraigo":-20,"postura":70,"mira":-60,"coesao":30,"tatica":-40},
		"preferred_zones": ["ENEMY_FRONT","ENEMY_LEFT"],
		"drops": [
			{"item_id":"escudo_bronze",   "chance":0.20},
			{"item_id":"armadura_bronze", "chance":0.22},
			{"item_id":"elmo_bronze",     "chance":0.15},
			{"item_id":"pocao_menor",     "chance":0.15},
		],
	},
	"orc_shaman": {
		"display_name":    "Orc Xamã",
		"weapon_range":    "long",
		"hp_base":         20, "mp_base": 25, "vel_base": 0.13, "den_base": 28,
		"base_stats":      {"forca":4,"destreza":5,"inteligencia":12,"agilidade":4,"constituicao":6,"weapon_damage":18},
		"multipliers":     {"forca":0,"destreza":0,"inteligencia":2,"agilidade":0,"constituicao":1,"weapon_damage":3},
		"personality":     {"arraigo":-60,"postura":-40,"mira":70,"coesao":50,"tatica":60},
		"preferred_zones": ["ENEMY_BACK","ENEMY_RIGHT"],
		"enemy_skills": [
			{"status_id":"veneno",   "mp_cost":6,  "rounds":3, "target":"ally_zone",  "use_chance":0.35},
			{"status_id":"lentidao", "mp_cost":8,  "rounds":2, "target":"ally_zone",  "use_chance":0.25},
		],
		"drops": [
			{"item_id":"colar_protetor",      "chance":0.20},
			{"item_id":"brincos_prata",       "chance":0.18},
			{"item_id":"elixir_de_mp",        "chance":0.22},
			{"item_id":"grimorio_verde_veneno","chance":0.08},
		],
	},

	# ══════════════════════════════════════
	# RANK D — Esqueletos (Andares 5-6)
	# ══════════════════════════════════════
	"skeleton_warrior": {
		"display_name":    "Esqueleto Guerreiro",
		"weapon_range":    "short",
		"hp_base":         25, "mp_base": 0, "vel_base": 0.14, "den_base": 40,
		"base_stats":      {"forca":12,"destreza":8,"inteligencia":1,"agilidade":6,"constituicao":6,"weapon_damage":22},
		"multipliers":     {"forca":2,"destreza":1,"inteligencia":0,"agilidade":1,"constituicao":1,"weapon_damage":4},
		"personality":     {"arraigo":10,"postura":40,"mira":-30,"coesao":0,"tatica":-20},
		"preferred_zones": ["ENEMY_FRONT","ENEMY_LEFT","ENEMY_RIGHT"],
		"drops": [
			{"item_id":"espada_aco",   "chance":0.22},
			{"item_id":"escudo_aco",   "chance":0.15},
			{"item_id":"elmo_osseo",   "chance":0.25},
			{"item_id":"armadura_aco", "chance":0.12},
		],
	},
	"skeleton_archer": {
		"display_name":    "Esqueleto Arqueiro",
		"weapon_range":    "long",
		"hp_base":         15, "mp_base": 0, "vel_base": 0.17, "den_base": 45,
		"base_stats":      {"forca":4,"destreza":14,"inteligencia":2,"agilidade":10,"constituicao":3,"weapon_damage":22},
		"multipliers":     {"forca":0,"destreza":2,"inteligencia":0,"agilidade":2,"constituicao":0,"weapon_damage":4},
		"personality":     {"arraigo":-70,"postura":-60,"mira":80,"coesao":-30,"tatica":80},
		"preferred_zones": ["ENEMY_BACK","ENEMY_RIGHT"],
		"drops": [
			{"item_id":"arco_osseo",    "chance":0.30},
			{"item_id":"brincos_prata", "chance":0.20},
			{"item_id":"elmo_osseo",    "chance":0.18},
			{"item_id":"pocao_menor",   "chance":0.20},
		],
	},

	# ══════════════════════════════════════
	# RANK C — Lagartos (Andares 7-8)
	# ══════════════════════════════════════
	"lizard_duelist": {
		"display_name":    "Lagarto Duelista",
		"weapon_range":    "short",
		"hp_base":         30, "mp_base": 0, "vel_base": 0.20, "den_base": 90,
		"base_stats":      {"forca":10,"destreza":16,"inteligencia":2,"agilidade":18,"constituicao":8,"weapon_damage":25},
		"multipliers":     {"forca":2,"destreza":2,"inteligencia":0,"agilidade":3,"constituicao":1,"weapon_damage":5},
		"personality":     {"arraigo":30,"postura":20,"mira":40,"coesao":-20,"tatica":30},
		"preferred_zones": ["ENEMY_FRONT","ENEMY_LEFT","ENEMY_RIGHT"],
		"drops": [
			{"item_id":"garra_lagarta",  "chance":0.25},
			{"item_id":"escama_lagarta", "chance":0.18},
			{"item_id":"anel_agilidade", "chance":0.15},
			{"item_id":"luvas_couro",    "chance":0.20},
		],
	},
	"lizard_witch": {
		"display_name":    "Bruxa Lagarta",
		"weapon_range":    "long",
		"hp_base":         20, "mp_base": 30, "vel_base": 0.18, "den_base": 100,
		"base_stats":      {"forca":4,"destreza":10,"inteligencia":18,"agilidade":12,"constituicao":5,"weapon_damage":28},
		"multipliers":     {"forca":0,"destreza":1,"inteligencia":3,"agilidade":2,"constituicao":1,"weapon_damage":5},
		"personality":     {"arraigo":-50,"postura":-50,"mira":90,"coesao":20,"tatica":80},
		"preferred_zones": ["ENEMY_BACK"],
		"enemy_skills": [
			{"status_id":"queimadura", "mp_cost":7,  "rounds":2, "target":"all_allies", "use_chance":0.30},
			{"status_id":"veneno",     "mp_cost":6,  "rounds":3, "target":"ally_zone",  "use_chance":0.30},
		],
		"drops": [
			{"item_id":"amuleto_veneno",       "chance":0.28},
			{"item_id":"escama_lagarta",        "chance":0.20},
			{"item_id":"brincos_prata",         "chance":0.20},
			{"item_id":"frasco_de_veneno",      "chance":0.25},
			{"item_id":"grimorio_amarelo_fogo", "chance":0.04},
		],
	},

	# ══════════════════════════════════════
	# RANK B — Cavaleiros Sombrios (Andar 9)
	# ══════════════════════════════════════
	"dark_knight": {
		"display_name":    "Cavaleiro Sombrio",
		"weapon_range":    "short",
		"hp_base":         60, "mp_base": 0, "vel_base": 0.10, "den_base": 180,
		"base_stats":      {"forca":20,"destreza":8,"inteligencia":2,"agilidade":5,"constituicao":18,"weapon_damage":35},
		"multipliers":     {"forca":3,"destreza":1,"inteligencia":0,"agilidade":0,"constituicao":3,"weapon_damage":6},
		"personality":     {"arraigo":-10,"postura":80,"mira":-70,"coesao":40,"tatica":-30},
		"preferred_zones": ["ENEMY_FRONT"],
		"drops": [
			{"item_id":"espada_sombria",  "chance":0.25},
			{"item_id":"escudo_sombrio",  "chance":0.20},
			{"item_id":"armadura_sombria","chance":0.18},
			{"item_id":"elmo_sombrio",    "chance":0.15},
		],
	},
	"dark_mage": {
		"display_name":    "Mago Sombrio",
		"weapon_range":    "long",
		"hp_base":         35, "mp_base": 50, "vel_base": 0.14, "den_base": 200,
		"base_stats":      {"forca":6,"destreza":10,"inteligencia":22,"agilidade":10,"constituicao":8,"weapon_damage":38},
		"multipliers":     {"forca":0,"destreza":1,"inteligencia":4,"agilidade":1,"constituicao":1,"weapon_damage":7},
		"personality":     {"arraigo":-80,"postura":-60,"mira":100,"coesao":10,"tatica":90},
		"preferred_zones": ["ENEMY_BACK","ENEMY_RIGHT"],
		"enemy_skills": [
			{"status_id":"atordoado",  "mp_cost":10, "rounds":1, "target":"ally_zone",  "use_chance":0.35},
			{"status_id":"lentidao",   "mp_cost":8,  "rounds":2, "target":"all_allies", "use_chance":0.25},
			{"status_id":"queimadura", "mp_cost":7,  "rounds":2, "target":"all_allies", "use_chance":0.20},
		],
		"drops": [
			{"item_id":"elmo_sombrio",        "chance":0.22},
			{"item_id":"anel_forca",           "chance":0.25},
			{"item_id":"elixir_de_mp",         "chance":0.30},
			{"item_id":"grimorio_verde_aura",  "chance":0.06},
			{"item_id":"grimorio_amarelo_gelo","chance":0.03},
		],
	},

	# ══════════════════════════════════════
	# RANK A — Demônios (Andar 10)
	# ══════════════════════════════════════
	"demon_scout": {
		"display_name":    "Escoteiro Demoníaco",
		"weapon_range":    "short",
		"hp_base":         40, "mp_base": 0, "vel_base": 0.25, "den_base": 320,
		"base_stats":      {"forca":15,"destreza":20,"inteligencia":8,"agilidade":25,"constituicao":10,"weapon_damage":38},
		"multipliers":     {"forca":2,"destreza":3,"inteligencia":1,"agilidade":4,"constituicao":2,"weapon_damage":7},
		"personality":     {"arraigo":60,"postura":10,"mira":60,"coesao":-40,"tatica":50},
		"preferred_zones": ["ENEMY_FRONT","ENEMY_LEFT","ENEMY_RIGHT"],
		"drops": [
			{"item_id":"lanca_demonia",  "chance":0.20},
			{"item_id":"anel_demonio",   "chance":0.18},
			{"item_id":"botas_couro",    "chance":0.20},
			{"item_id":"pocao_maior",    "chance":0.25},
		],
	},
	"demon_lord": {
		"display_name":    "Lorde Demoníaco",
		"weapon_range":    "short",
		"hp_base":         80, "mp_base": 40, "vel_base": 0.17, "den_base": 600,
		"base_stats":      {"forca":25,"destreza":15,"inteligencia":20,"agilidade":15,"constituicao":20,"weapon_damage":45},
		"multipliers":     {"forca":4,"destreza":3,"inteligencia":3,"agilidade":2,"constituicao":4,"weapon_damage":8},
		"personality":     {"arraigo":20,"postura":50,"mira":50,"coesao":30,"tatica":70},
		"preferred_zones": ["ENEMY_FRONT","ENEMY_BACK"],
		"enemy_skills": [
			{"status_id":"atordoado",  "mp_cost":10, "rounds":1, "target":"all_allies", "use_chance":0.40},
			{"status_id":"queimadura", "mp_cost":7,  "rounds":2, "target":"all_allies", "use_chance":0.35},
			{"status_id":"lentidao",   "mp_cost":8,  "rounds":2, "target":"all_allies", "use_chance":0.30},
		],
		"drops": [
			{"item_id":"lanca_demonia",        "chance":0.35},
			{"item_id":"escudo_demonio",        "chance":0.30},
			{"item_id":"armadura_demonia",      "chance":0.28},
			{"item_id":"coroa_demonia",         "chance":0.25},
			{"item_id":"anel_demonio",          "chance":0.30},
			{"item_id":"grimorio_amarelo_luz",  "chance":0.08},
		],
	},
}

# ══════════════════════════════════════════════════════════
# COMPOSIÇÃO DOS ANDARES
# Cada andar tem 3 subníveis. O último é sempre mais difícil.
# ══════════════════════════════════════════════════════════
const FLOOR_DATA: Dictionary = {

	# ── Andar 1 (Rank F) ──────────────────────────────────
	"1_1": {
		"enemy_count": 2,
		"pool": [{"type":"goblin_dagger","level":1,"weight":1}],
	},
	"1_2": {
		"enemy_count": 2,
		"pool": [
			{"type":"goblin_dagger","level":1,"weight":1},
			{"type":"goblin_sword", "level":1,"weight":1},
		],
	},
	"1_3": {
		"enemy_count": 1,
		"pool": [{"type":"goblin_sword","level":3,"weight":1}],
	},

	# ── Andar 2 (Rank F) ──────────────────────────────────
	"2_1": {
		"enemy_count": 3,
		"pool": [
			{"type":"goblin_dagger","level":2,"weight":2},
			{"type":"goblin_mage",  "level":1,"weight":1},
		],
	},
	"2_2": {
		"enemy_count": 3,
		"pool": [
			{"type":"goblin_sword","level":2,"weight":2},
			{"type":"goblin_mage", "level":2,"weight":1},
		],
	},
	"2_3": {
		"enemy_count": 2,
		"pool": [
			{"type":"goblin_sword","level":4,"weight":1},
			{"type":"goblin_mage", "level":3,"weight":1},
		],
	},

	# ── Andar 3 (Rank E) ──────────────────────────────────
	"3_1": {
		"enemy_count": 2,
		"pool": [{"type":"orc_warrior","level":2,"weight":1}],
	},
	"3_2": {
		"enemy_count": 3,
		"pool": [
			{"type":"orc_warrior","level":2,"weight":2},
			{"type":"orc_shaman", "level":2,"weight":1},
		],
	},
	"3_3": {
		"enemy_count": 1,
		"pool": [{"type":"orc_warrior","level":4,"weight":1}],
	},

	# ── Andar 4 (Rank E) ──────────────────────────────────
	"4_1": {
		"enemy_count": 3,
		"pool": [{"type":"orc_warrior","level":3,"weight":1}],
	},
	"4_2": {
		"enemy_count": 3,
		"pool": [
			{"type":"orc_warrior","level":3,"weight":2},
			{"type":"orc_shaman", "level":3,"weight":1},
		],
	},
	"4_3": {
		"enemy_count": 3,
		"pool": [
			{"type":"orc_warrior","level":4,"weight":2},
			{"type":"orc_shaman", "level":3,"weight":1},
		],
	},

	# ── Andar 5 (Rank D) ──────────────────────────────────
	"5_1": {
		"enemy_count": 2,
		"pool": [{"type":"skeleton_archer","level":4,"weight":1}],
	},
	"5_2": {
		"enemy_count": 3,
		"pool": [
			{"type":"skeleton_warrior","level":4,"weight":2},
			{"type":"skeleton_archer", "level":4,"weight":1},
		],
	},
	"5_3": {
		"enemy_count": 1,
		"pool": [{"type":"skeleton_warrior","level":6,"weight":1}],
	},

	# ── Andar 6 (Rank D) ──────────────────────────────────
	"6_1": {
		"enemy_count": 3,
		"pool": [{"type":"skeleton_warrior","level":5,"weight":1}],
	},
	"6_2": {
		"enemy_count": 3,
		"pool": [
			{"type":"skeleton_archer", "level":5,"weight":2},
			{"type":"skeleton_warrior","level":5,"weight":1},
		],
	},
	"6_3": {
		"enemy_count": 3,
		"pool": [
			{"type":"skeleton_warrior","level":6,"weight":2},
			{"type":"skeleton_archer", "level":5,"weight":1},
		],
	},

	# ── Andar 7 (Rank C) ──────────────────────────────────
	"7_1": {
		"enemy_count": 2,
		"pool": [{"type":"lizard_duelist","level":6,"weight":1}],
	},
	"7_2": {
		"enemy_count": 3,
		"pool": [
			{"type":"lizard_duelist","level":6,"weight":2},
			{"type":"lizard_witch",  "level":6,"weight":1},
		],
	},
	"7_3": {
		"enemy_count": 3,
		"pool": [
			{"type":"lizard_duelist","level":7,"weight":2},
			{"type":"lizard_witch",  "level":7,"weight":1},
		],
	},

	# ── Andar 8 (Rank C) ──────────────────────────────────
	"8_1": {
		"enemy_count": 3,
		"pool": [{"type":"lizard_duelist","level":7,"weight":1}],
	},
	"8_2": {
		"enemy_count": 4,
		"pool": [
			{"type":"lizard_duelist","level":7,"weight":2},
			{"type":"lizard_witch",  "level":7,"weight":2},
		],
	},
	"8_3": {
		"enemy_count": 3,
		"pool": [
			{"type":"lizard_duelist","level":8,"weight":2},
			{"type":"lizard_witch",  "level":8,"weight":1},
		],
	},

	# ── Andar 9 (Rank B) ──────────────────────────────────
	"9_1": {
		"enemy_count": 2,
		"pool": [{"type":"dark_knight","level":8,"weight":1}],
	},
	"9_2": {
		"enemy_count": 3,
		"pool": [
			{"type":"dark_knight","level":8,"weight":2},
			{"type":"dark_mage",  "level":8,"weight":1},
		],
	},
	"9_3": {
		"enemy_count": 2,
		"pool": [
			{"type":"dark_knight","level":10,"weight":1},
			{"type":"dark_mage",  "level":9, "weight":1},
		],
	},

	# ── Andar 10 (Rank A) ─────────────────────────────────
	"10_1": {
		"enemy_count": 3,
		"pool": [{"type":"demon_scout","level":9,"weight":1}],
	},
	"10_2": {
		"enemy_count": 3,
		"pool": [
			{"type":"demon_scout","level":9, "weight":2},
			{"type":"demon_lord", "level":9, "weight":1},
		],
	},
	"10_3": {
		"enemy_count": 1,
		"pool": [{"type":"demon_lord","level":12,"weight":1}],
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
	b.nivel        = level
	b.weapon_range = tmpl["weapon_range"]
	b.hp_base      = tmpl["hp_base"]
	b.mp_base      = tmpl["mp_base"]
	b.vel_base     = tmpl["vel_base"]

	var base     = tmpl["base_stats"]
	var mult     = tmpl["multipliers"]
	var variance = randf_range(0.90, 1.10)

	b.forca        = maxi(1, int((base["forca"]        + mult["forca"]        * (level-1)) * variance))
	b.destreza     = maxi(1, int((base["destreza"]     + mult["destreza"]     * (level-1)) * variance))
	b.inteligencia = maxi(1, int((base["inteligencia"] + mult["inteligencia"] * (level-1)) * variance))
	b.agilidade    = maxi(1, int((base["agilidade"]    + mult["agilidade"]    * (level-1)) * variance))
	b.constituicao = maxi(1, int((base["constituicao"] + mult["constituicao"] * (level-1)) * variance))
	b.weapon_damage= maxi(1, int((base["weapon_damage"]+ mult["weapon_damage"]* (level-1)) * variance))

	b.init_stats()

	b.xp_reward    = level * 20
	b.den_reward   = tmpl.get("den_base", 10) + (level - 1) * 5
	b.drops        = tmpl.get("drops",        []).duplicate(true)
	b.enemy_skills = tmpl.get("enemy_skills", []).duplicate(true)

	var pers  = tmpl["personality"]
	b.arraigo = pers["arraigo"]
	b.postura = pers["postura"]
	b.mira    = pers["mira"]
	b.coesao  = pers["coesao"]
	b.tatica  = pers["tatica"]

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
