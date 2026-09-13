extends Node

const SAVE_PATH = "user://save.json"

# ==========================================
# RECUPERAÇÃO PASSIVA DE HP
# ==========================================
const RECOVERY_INTERVAL: float = 5.0
const RECOVERY_AMOUNT:   int   = 5

var _recovery_timer: float = 0.0

func _process(delta: float) -> void:
	if members.is_empty():
		return
	_recovery_timer += delta
	if _recovery_timer >= RECOVERY_INTERVAL:
		_recovery_timer = 0.0
		_tick_recovery()

func _tick_recovery() -> void:
	for mdata in members:
		var hp_a   = mdata.get("hp_atual", -1)
		if hp_a <= 0:
			continue  # -1 = HP cheio, 0 = morto em batalha (recupera também)
		var max_hp = _calc_member_max_hp(mdata)
		if hp_a < max_hp:
			mdata["hp_atual"] = mini(hp_a + RECOVERY_AMOUNT, max_hp)

func _calc_member_max_hp(mdata: Dictionary) -> int:
	return mdata.get("hp_base", 30) + mdata.get("constituicao", 5) * 10

func curar_membro(member_id: String) -> int:
	var mdata = get_member(member_id)
	if mdata.is_empty():
		return 0
	var max_hp = _calc_member_max_hp(mdata)
	var hp_a   = mdata.get("hp_atual", -1)
	if hp_a <= 0:
		return 0  # já está cheio
	var faltando = max_hp - hp_a
	var custo    = max(1, ceili(faltando / 10.0))
	if den < custo:
		return -1  # Den insuficiente
	den -= custo
	mdata["hp_atual"] = max_hp
	return custo

# ==========================================
# DADOS DO PERSONAGEM
# ==========================================
var char_name: String = ""
var gender: String    = "masculino"
var look: Dictionary  = {
	"skin_color_idx": 0, "head_frame": 0,
	"hair_frame": 0, "hair_color_idx": 0,
	"eyes_frame": 0, "eyes_color_idx": 0,
	"mouth_frame": 0, "mouth_color_idx": 0,
	"nose_frame": 0, "eyebrows_frame": 0,
}
var outfit_id: String = ""

# ==========================================
# PROGRESSO DO JOGO
# ==========================================
var highest_floor_unlocked: int = 1
var current_floor: int          = 1
var current_sublevel: int       = 1
var battles_won_on_floor: int   = 0
var floors_cleared: Dictionary  = {}  # str(floor) -> true
var floor_progress: Dictionary  = {}  # str(floor) -> battles_won

# ==========================================
# SISTEMA DE RANKS
# ==========================================
const RANK_ORDER  = ["F","E","D","C","B","A","S"]
const RANK_POWER  = {"F":1,"E":5,"D":25,"C":125,"B":625,"A":3125,"S":15625}
const FLOOR_RANKS = {1:"F",2:"F",3:"E",4:"E",5:"D",6:"D",7:"C",8:"C",9:"B",10:"A"}

var rank_jogador: String = "F"

func get_floor_rank(floor_num: int) -> String:
	return FLOOR_RANKS.get(floor_num, "S")

func get_floor_min_power(floor_num: int) -> int:
	var r = get_floor_rank(floor_num)
	return RANK_POWER.get(r, 1) * 5

func get_member_rank(mdata: Dictionary) -> String:
	return mdata.get("rank", "F")

func get_squad_power() -> int:
	var total = 0
	if squad.get("player_joins", true):
		total += RANK_POWER.get(rank_jogador, 1)
	var lid = squad.get("leader_id", "")
	if lid != "":
		var m = get_member(lid)
		if not m.is_empty():
			total += RANK_POWER.get(get_member_rank(m), 1)
	for mid in squad.get("formation", {}).keys():
		if mid == lid:
			continue
		var m = get_member(mid)
		if not m.is_empty():
			total += RANK_POWER.get(get_member_rank(m), 1)
	return total

func squad_meets_rank(floor_num: int) -> bool:
	return get_squad_power() >= get_floor_min_power(floor_num)

# ==========================================
# HABILIDADES DO JOGADOR
# ==========================================
# skill_trees: { tree_id -> { "xp": int } }
# green_skills: [skill_id, ...]
# magic_slots: [skill_id | "", skill_id | ""]   (BtnMagic1, BtnMagic2)
var player_skills: Dictionary = {
	"trees":        {},   # tree_id -> {xp, level, points}
	"skill_levels": {},   # skill_id -> int (0 = bloqueada)
	"magic_slots":  ["", ""],
}

# Último item consumível selecionado em batalha (persiste entre sessões)
var last_item_id: String = ""

func usar_grimorio_jogador(grimoire_id: String) -> String:
	return SkillDatabase.usar_grimorio(grimoire_id, player_skills)

func ganhar_xp_skill(tree_id: String, amount: int = 1) -> void:
	var trees: Dictionary = player_skills["trees"]
	if not trees.has(tree_id):
		return
	var entry  = trees[tree_id]
	var old_lv = SkillDatabase.tree_level_from_xp(tree_id, entry.get("xp", 0))
	entry["xp"] = entry.get("xp", 0) + amount
	var new_lv = SkillDatabase.tree_level_from_xp(tree_id, entry["xp"])
	if new_lv > old_lv:
		entry["level"]  = new_lv
		entry["points"] = entry.get("points", 0) + (new_lv - old_lv)
		print("Árvore %s subiu para nível %d! +%d ponto(s)" % [tree_id, new_lv, new_lv - old_lv])

func spend_skill_point(tree_id: String, skill_id: String) -> String:
	return SkillDatabase.spend_point(tree_id, skill_id, player_skills)

func get_usable_skills() -> Array:
	return SkillDatabase.usable_skills(player_skills)

# ==========================================
# EQUIPAMENTOS E INVENTÁRIO DO JOGADOR
# ==========================================
var equipped: Dictionary = {
	"CAPACETE": "", "TORSO": "", "LUVAS": "", "BOTAS": "",
	"BRINCOS": "", "COLAR": "",
	"ARMA_DIR": "", "ARMA_ESQ": "", "ANEL_DIR": "", "ANEL_ESQ": "",
}
var inventory: Array = []

# ==========================================
# STATUS DO JOGADOR
# ==========================================
var nivel_jogador: int        = 1
var xp_jogador: int           = 0
var forca_jogador: int        = 5
var destreza_jogador: int     = 5
var inteligencia_jogador: int = 5
var agilidade_jogador: int    = 5
var constituicao_jogador: int = 5
var pontos_disponiveis: int   = 0

# ==========================================
# GUILDA
# ==========================================
var den: int = 0

# HP e MP do jogador persistidos entre batalhas (-1 = cheio)
var hp_atual_jogador: int = -1
var mp_atual_jogador: int = -1

# Bônus de fortificação por slot equipado: slot -> {ataque: X, defesa: Y}
var fort_bonuses: Dictionary = {}

# Batalhas vencidas no total (para objetivos de missão win_battles)
var total_battles_won: int = 0

# Lesões: member_id -> Unix timestamp de recuperação completa
var injury_timers: Dictionary = {}

# Missões ativas: Array de {id: String, battles_at_accept: int}
var active_missions: Array = []

# IDs de missões já entregues (não podem ser repetidas)
var completed_missions: Array = []

# Proficiências com armas: weapon_class_id -> {xp, level, tier, bonus, points, skills, promo_ready}
var weapon_proficiency: Dictionary = {}

var guild_level: int   = 1
var guild_ranking: int = 9999
var guild_fame: int    = 0

# Membros: Array de Dicionários com todos os dados do membro
var members: Array = []

# Esquadrão ativo: leader_id + formation (member_id -> zona)
var squad: Dictionary = {
	"leader_id":    "",
	"formation":    {},   # member_id -> "ALLY_FRONT" | "ALLY_LEFT" | "ALLY_RIGHT" | "ALLY_BACK"
	"player_joins": true,
}

# ==========================================
# APARÊNCIA DO PERSONAGEM
# ==========================================
func apply_look_to_rig(rig: CharacterRig) -> void:
	rig.update_body_for_gender(gender)
	rig.update_color("skin",    look.get("skin_color_idx", 0))
	rig.update_part("head",     look.get("head_frame", 0))
	rig.update_part("hair",     look.get("hair_frame", 0))
	rig.update_color("hair",    look.get("hair_color_idx", 0))
	rig.update_part("eyes",     look.get("eyes_frame", 0))
	rig.update_color("eyes",    look.get("eyes_color_idx", 0))
	rig.update_part("mouth",    look.get("mouth_frame", 0))
	rig.update_color("mouth",   look.get("mouth_color_idx", 0))
	rig.update_part("nose",     look.get("nose_frame", 0))
	rig.update_part("eyebrows", look.get("eyebrows_frame", 0))
	rig.aplicar_todos_visuais(equipped, gender)

# Soma todos os bônus de stat dos itens equipados.
# Retorna dict do tipo {"forca": 2, "agilidade": 1, ...}
func get_bonus_stats_equipamento() -> Dictionary:
	var total: Dictionary = {}
	for slot in equipped:
		var item_id: String = equipped[slot]
		if item_id == "":
			continue
		var item := ItemDatabase.get_item(item_id)
		for stat in item.get("bonus", {}).keys():
			total[stat] = total.get(stat, 0) + item["bonus"][stat]
	return total

# ==========================================
# SALVAR E CARREGAR
# ==========================================
func save() -> void:
	var data = {
		"char_name": char_name, "gender": gender,
		"look": look, "outfit_id": outfit_id,
		"highest_floor_unlocked": highest_floor_unlocked,
		"floors_cleared":  floors_cleared,
		"floor_progress":  floor_progress,
		"rank_jogador":    rank_jogador,
		"equipped": equipped, "inventory": inventory,
		"nivel_jogador":        nivel_jogador,
		"xp_jogador":           xp_jogador,
		"forca_jogador":        forca_jogador,
		"destreza_jogador":     destreza_jogador,
		"inteligencia_jogador": inteligencia_jogador,
		"agilidade_jogador":    agilidade_jogador,
		"constituicao_jogador": constituicao_jogador,
		"pontos_disponiveis":   pontos_disponiveis,
		"player_skills": player_skills,
		"last_item_id":  last_item_id,
		"den":              den,
		"hp_atual_jogador": hp_atual_jogador,
		"mp_atual_jogador": mp_atual_jogador,
		"fort_bonuses":     fort_bonuses,
		"total_battles_won":  total_battles_won,
		"injury_timers":      injury_timers,
		"active_missions":    active_missions,
		"completed_missions": completed_missions,
		"weapon_proficiency": weapon_proficiency,
		"guild_level":   guild_level,
		"guild_ranking": guild_ranking,
		"guild_fame":    guild_fame,
		"members":       members,
		"squad":         {
			"leader_id":    squad.get("leader_id", ""),
			"formation":    squad.get("formation", {}),
			"player_joins": squad.get("player_joins", true),
		},
	}
	var file = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	file.store_string(JSON.stringify(data))
	file.close()
	print("Jogo salvo!")

func load_game() -> bool:
	if not FileAccess.file_exists(SAVE_PATH):
		return false
	var file   = FileAccess.open(SAVE_PATH, FileAccess.READ)
	var raw    = file.get_as_text()
	file.close()
	var parsed = JSON.parse_string(raw)
	if parsed == null:
		return false

	char_name              = parsed.get("char_name", "")
	gender                 = parsed.get("gender", "masculino")
	look                   = parsed.get("look", look)
	outfit_id              = parsed.get("outfit_id", "")
	highest_floor_unlocked = parsed.get("highest_floor_unlocked", 1)
	floors_cleared         = parsed.get("floors_cleared", {})
	floor_progress         = parsed.get("floor_progress", {})
	rank_jogador           = parsed.get("rank_jogador", "F")
	equipped               = parsed.get("equipped", equipped)
	inventory              = parsed.get("inventory", [])
	nivel_jogador          = parsed.get("nivel_jogador",        1)
	xp_jogador             = parsed.get("xp_jogador",           0)
	forca_jogador          = parsed.get("forca_jogador",        5)
	destreza_jogador       = parsed.get("destreza_jogador",     5)
	inteligencia_jogador   = parsed.get("inteligencia_jogador", 5)
	agilidade_jogador      = parsed.get("agilidade_jogador",    5)
	constituicao_jogador   = parsed.get("constituicao_jogador", 5)
	pontos_disponiveis     = parsed.get("pontos_disponiveis",   0)
	var saved_skills       = parsed.get("player_skills", {})
	player_skills["trees"]        = saved_skills.get("trees",        {})
	player_skills["skill_levels"] = saved_skills.get("skill_levels", {})
	player_skills["magic_slots"]  = saved_skills.get("magic_slots",  ["", ""])
	last_item_id                  = parsed.get("last_item_id", "")
	den                = parsed.get("den",              0)
	hp_atual_jogador   = parsed.get("hp_atual_jogador", -1)
	mp_atual_jogador   = parsed.get("mp_atual_jogador", -1)
	fort_bonuses       = parsed.get("fort_bonuses",     {})
	total_battles_won  = parsed.get("total_battles_won",  0)
	injury_timers      = parsed.get("injury_timers",      {})
	active_missions    = parsed.get("active_missions",    [])
	completed_missions = parsed.get("completed_missions", [])
	weapon_proficiency = parsed.get("weapon_proficiency", {})
	guild_level            = parsed.get("guild_level",   1)
	guild_ranking          = parsed.get("guild_ranking", 9999)
	guild_fame             = parsed.get("guild_fame",    0)
	members                = parsed.get("members",       [])
	var saved_squad        = parsed.get("squad",         {})
	squad["leader_id"]    = saved_squad.get("leader_id",    "")
	squad["formation"]    = saved_squad.get("formation",    {})
	squad["player_joins"] = saved_squad.get("player_joins", true)

	print("Jogo carregado! Personagem: ", char_name)
	return true

func has_save() -> bool:
	return FileAccess.file_exists(SAVE_PATH)

func delete_save() -> void:
	if has_save():
		DirAccess.remove_absolute(SAVE_PATH)

# ==========================================
# SISTEMA DE EQUIPAMENTOS DO JOGADOR
# ==========================================
func equipar(item_id: String) -> void:
	var item = ItemDatabase.get_item(item_id)
	if item.is_empty():
		return
	var slot  = item["tipo"]
	var atual = equipped.get(slot, "")
	if atual != "":
		inventory.append(atual)
	equipped[slot] = item_id
	inventory.erase(item_id)

func desequipar(slot: String) -> void:
	var atual = equipped.get(slot, "")
	if atual == "":
		return
	inventory.append(atual)
	equipped[slot] = ""

func stats_equipamento() -> Dictionary:
	return _calc_equip_stats(equipped, true)

func _calc_equip_stats(slots: Dictionary, include_fort: bool = false) -> Dictionary:
	var total = {"ataque": 0, "defesa": 0, "peso": 0, "defesa_mao": 0}
	for slot in slots:
		var item_id = slots[slot]
		if item_id == "":
			continue
		var item = ItemDatabase.get_item(item_id)
		var fb   = fort_bonuses.get(slot, {}) if include_fort else {}
		total["ataque"] += item.get("ataque", 0) + fb.get("ataque", 0)
		total["peso"]   += item.get("peso",   0)
		if slot in ["CAPACETE", "TORSO", "LUVAS", "BOTAS", "BRINCOS", "COLAR"]:
			total["defesa"]     += item.get("defesa", 0) + fb.get("defesa", 0)
		if slot in ["ARMA_ESQ", "ARMA_DIR"]:
			total["defesa_mao"] += item.get("defesa", 0) + fb.get("defesa", 0)
	return total

func equipar_membro(member_id: String, item_id: String) -> void:
	var mdata = get_member(member_id)
	if mdata.is_empty():
		return
	var item = ItemDatabase.get_item(item_id)
	if item.is_empty():
		return
	var slot  = item["tipo"]
	var atual = mdata.get("equipped", {}).get(slot, "")
	if atual != "":
		inventory.append(atual)
	mdata["equipped"][slot] = item_id
	inventory.erase(item_id)

func desequipar_membro(member_id: String, slot: String) -> void:
	var mdata = get_member(member_id)
	if mdata.is_empty():
		return
	var atual = mdata.get("equipped", {}).get(slot, "")
	if atual == "":
		return
	inventory.append(atual)
	mdata["equipped"][slot] = ""

func stats_equipamento_membro(member_id: String) -> Dictionary:
	var mdata = get_member(member_id)
	if mdata == null:
		return {"ataque": 0, "defesa": 0, "peso": 0, "defesa_mao": 0}
	return _calc_equip_stats(mdata.get("equipped", {}))

# ==========================================
# SISTEMA DE XP E LEVEL UP DO JOGADOR
# ==========================================
func xp_proximo_nivel() -> int:
	return nivel_jogador * 100

func ganhar_xp(amount: int) -> Array:
	var level_ups: Array = []
	xp_jogador += amount
	while xp_jogador >= xp_proximo_nivel():
		xp_jogador -= xp_proximo_nivel()
		_aplicar_level_up()
		level_ups.append(nivel_jogador)
	return level_ups

func _aplicar_level_up() -> void:
	nivel_jogador        += 1
	forca_jogador        += 1
	destreza_jogador     += 1
	inteligencia_jogador += 1
	agilidade_jogador    += 1
	constituicao_jogador += 1
	pontos_disponiveis   += 1
	if nivel_jogador % 5 == 0:
		pontos_disponiveis += 5
	print("LEVEL UP! Nível %d alcançado! Pontos livres: %d" % [nivel_jogador, pontos_disponiveis])

# ==========================================
# SISTEMA DE XP E LEVEL UP DE MEMBROS
# ==========================================
func xp_proximo_nivel_membro(mdata: Dictionary) -> int:
	return mdata.get("nivel", 1) * 100

func ganhar_xp_membro(member_id: String, amount: int) -> Array:
	var mdata = get_member(member_id)
	if mdata.is_empty():
		return []
	if not mdata.has("xp"):
		mdata["xp"] = 0
	var level_ups: Array = []
	mdata["xp"] += amount
	while mdata["xp"] >= xp_proximo_nivel_membro(mdata):
		mdata["xp"] -= xp_proximo_nivel_membro(mdata)
		_aplicar_level_up_membro(mdata)
		level_ups.append(mdata["nivel"])
	return level_ups

func _aplicar_level_up_membro(mdata: Dictionary) -> void:
	mdata["nivel"]        = mdata.get("nivel",        1) + 1
	mdata["forca"]        = mdata.get("forca",        5) + 1
	mdata["destreza"]     = mdata.get("destreza",     5) + 1
	mdata["inteligencia"] = mdata.get("inteligencia", 5) + 1
	mdata["agilidade"]    = mdata.get("agilidade",    5) + 1
	mdata["constituicao"] = mdata.get("constituicao", 5) + 1
	print("LEVEL UP! %s nível %d!" % [mdata.get("nome", "?"), mdata["nivel"]])

# ==========================================
# SISTEMA DE MEMBROS DA GUILDA
# ==========================================
func calc_player_max_hp() -> int:
	return 50 + constituicao_jogador * 10

func calc_player_max_mp() -> int:
	return 10 + inteligencia_jogador * 5

# Cura o jogador na Terma. Retorna custo, 0 se já cheio, -1 se Den insuficiente.
func curar_jogador() -> int:
	var max_hp  = calc_player_max_hp()
	var hp_show = max_hp if hp_atual_jogador <= 0 else hp_atual_jogador
	var faltando = max_hp - hp_show
	if faltando <= 0:
		hp_atual_jogador = -1
		mp_atual_jogador = -1
		return 0
	var custo = max(1, ceili(faltando / 10.0))
	if den < custo:
		return -1
	den -= custo
	hp_atual_jogador = -1  # cheio
	mp_atual_jogador = -1  # cheio
	return custo

# ==========================================
# SISTEMA DE LESÕES (membros com hp=0 após batalha)
# ==========================================
func _calc_recovery_seconds(floor_num: int) -> float:
	return float(ceili(float(floor_num) / 2.0)) * 3600.0

func injure_member(member_id: String, floor_num: int) -> void:
	var until = Time.get_unix_time_from_system() + _calc_recovery_seconds(floor_num)
	injury_timers[member_id] = until
	squad.get("formation", {}).erase(member_id)
	if squad.get("leader_id", "") == member_id:
		squad["leader_id"] = ""

func is_injured(member_id: String) -> bool:
	if not injury_timers.has(member_id):
		return false
	if Time.get_unix_time_from_system() >= injury_timers[member_id]:
		injury_timers.erase(member_id)
		var mdata = get_member(member_id)
		if not mdata.is_empty():
			mdata["hp_atual"] = -1
		return false
	return true

func get_recovery_remaining(member_id: String) -> float:
	if not injury_timers.has(member_id):
		return 0.0
	return max(0.0, injury_timers[member_id] - Time.get_unix_time_from_system())

func rush_recovery(member_id: String) -> int:
	var remaining = get_recovery_remaining(member_id)
	if remaining <= 0.0:
		return 0
	var cost = max(10, ceili(remaining / 60.0) * 2)
	if den < cost:
		return -1
	den -= cost
	injury_timers.erase(member_id)
	var mdata = get_member(member_id)
	if not mdata.is_empty():
		mdata["hp_atual"] = -1
	return cost

func check_injuries() -> void:
	var now = Time.get_unix_time_from_system()
	for mid in injury_timers.keys().duplicate():
		if now >= injury_timers[mid]:
			injury_timers.erase(mid)
			var mdata = get_member(mid)
			if not mdata.is_empty():
				mdata["hp_atual"] = -1

# ==========================================
# SISTEMA DE MISSÕES
# ==========================================
func accept_mission(mission_id: String) -> void:
	if is_mission_active(mission_id) or is_mission_completed(mission_id):
		return
	active_missions.append({"id": mission_id, "battles_at_accept": total_battles_won})

func is_mission_active(mission_id: String) -> bool:
	return active_missions.any(func(e): return e.get("id", "") == mission_id)

func is_mission_completed(mission_id: String) -> bool:
	return completed_missions.has(mission_id)

func get_active_mission_entry(mission_id: String) -> Dictionary:
	for e in active_missions:
		if e.get("id", "") == mission_id:
			return e
	return {}

func battles_since_accept(mission_id: String) -> int:
	var entry = get_active_mission_entry(mission_id)
	if entry.is_empty():
		return 0
	return total_battles_won - entry.get("battles_at_accept", 0)

# ==========================================
# SISTEMA DE PROFICIÊNCIA COM ARMAS
# ==========================================
func _ensure_proficiency(weapon_class: String) -> Dictionary:
	if not weapon_proficiency.has(weapon_class):
		weapon_proficiency[weapon_class] = {
			"xp": 0, "level": 0, "tier": 0,
			"bonus": 0, "points": 0, "skills": {},
		}
	return weapon_proficiency[weapon_class]

func gain_weapon_proficiency_xp(weapon_class: String, amount: int) -> void:
	var data = _ensure_proficiency(weapon_class)
	data["xp"] += amount

	var needed = ProficiencyDatabase.xp_to_level_up(data["tier"])
	while data["xp"] >= needed:
		data["xp"] -= needed
		data["level"] += 1
		data["bonus"]  += 1

		# Skill points only from class tier onward
		if data["tier"] >= 1:
			data["points"] += 1

		# Tier 0 → tier 1 auto-promote at level 10
		var promote_at = ProficiencyDatabase.get_promote_at(weapon_class, data["tier"])
		if data["level"] >= promote_at:
			if data["tier"] == 0:
				data["tier"]  += 1
				data["level"]  = 0
				data["xp"]     = 0
			else:
				data["promo_ready"] = true

		needed = ProficiencyDatabase.xp_to_level_up(data["tier"])

func get_weapon_proficiency_bonus(weapon_class: String) -> int:
	return weapon_proficiency.get(weapon_class, {}).get("bonus", 0)

func promote_weapon_class(weapon_class: String) -> void:
	var data = weapon_proficiency.get(weapon_class, {})
	if data.is_empty():
		return
	data["tier"]  += 1
	data["level"]  = 1
	data["xp"]     = 0
	data.erase("promo_ready")

func complete_mission(mission_id: String) -> void:
	active_missions = active_missions.filter(func(e): return e.get("id", "") != mission_id)
	if not completed_missions.has(mission_id):
		completed_missions.append(mission_id)

func aplicar_fort_bonus(slot: String, bonus_tipo: String, bonus: int) -> void:
	if not fort_bonuses.has(slot):
		fort_bonuses[slot] = {}
	fort_bonuses[slot][bonus_tipo] = fort_bonuses[slot].get(bonus_tipo, 0) + bonus

func guild_max_members() -> int:
	return 3 + (guild_level - 1) * 2  # começa com 3, +2 por nível

func get_member(member_id: String) -> Dictionary:
	for m in members:
		if m.get("id", "") == member_id:
			return m
	return {}

func add_member(mdata: Dictionary) -> bool:
	if members.size() >= guild_max_members():
		return false
	members.append(mdata)
	return true

func remove_member(member_id: String) -> void:
	members = members.filter(func(m): return m.get("id", "") != member_id)
	if squad["leader_id"] == member_id:
		squad["leader_id"] = ""
	squad["formation"].erase(member_id)

func squad_member_ids_active() -> Array:
	var result = []
	if squad["leader_id"] != "":
		result.append(squad["leader_id"])
	for mid in squad.get("formation", {}).keys():
		if mid != "" and not result.has(mid):
			result.append(mid)
	return result

func formation_count() -> int:
	return squad.get("formation", {}).size()

const MAX_FORMATION_MEMBERS = 5
