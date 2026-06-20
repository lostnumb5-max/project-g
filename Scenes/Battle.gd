extends Node2D

# ==========================================
# REFERÊNCIAS AOS NÓS
# ==========================================
@onready var zone_nodes: Dictionary = {
	Battler.ZoneID.ENEMY_BACK:  $Field/EnemyBack,
	Battler.ZoneID.ENEMY_LEFT:  $Field/EnemyLeft,
	Battler.ZoneID.ENEMY_RIGHT: $Field/EnemyRight,
	Battler.ZoneID.ENEMY_FRONT: $Field/EnemyFront,
	Battler.ZoneID.CENTER:      $Field/Center,
	Battler.ZoneID.ALLY_FRONT:  $Field/AllyFront,
	Battler.ZoneID.ALLY_LEFT:   $Field/AllyLeft,
	Battler.ZoneID.ALLY_RIGHT:  $Field/AllyRight,
	Battler.ZoneID.ALLY_BACK:   $Field/AllyBack,
}

# UI — Fase 1
@onready var label_enemy_hp: Label      = $CanvasLayer/UI/LabelEnemyHP
@onready var label_player_hp: Label     = $CanvasLayer/UI/LabelPlayerHP
@onready var action_bar_ui: ProgressBar = $CanvasLayer/UI/ActionBar
@onready var label_action_pts: Label    = $CanvasLayer/UI/LabelActionPoints
@onready var btn_attack: Button         = $CanvasLayer/UI/BtnAttack

# UI — Fase 2
@onready var btn_move_up: Button        = $CanvasLayer/UI/BtnMoveUp
@onready var btn_move_down: Button      = $CanvasLayer/UI/BtnMoveDown
@onready var btn_move_left: Button      = $CanvasLayer/UI/BtnMoveLeft
@onready var btn_move_right: Button     = $CanvasLayer/UI/BtnMoveRight
@onready var label_zone: Label          = $CanvasLayer/UI/LabelZone
@onready var label_move_pts: Label      = $CanvasLayer/UI/LabelMovePoints

# Overlay de resultado
@onready var result_overlay: ColorRect  = $CanvasLayer/ResultOverlay
@onready var label_result_text: Label   = $CanvasLayer/ResultOverlay/LabelResultText
@onready var label_timer: Label         = $CanvasLayer/ResultOverlay/LabelTimer

# ==========================================
# VISUAL POR BLOCOS (PLACEHOLDER)
# ==========================================
var zone_positions: Dictionary = {}
const ZONE_SIZE    = Vector2(130, 70)
const BATTLER_SIZE = Vector2(48, 48)

const ZONE_COLOR_ALLY   = Color(0.20, 0.35, 0.70, 0.45)
const ZONE_COLOR_ENEMY  = Color(0.70, 0.20, 0.20, 0.45)
const ZONE_COLOR_CENTER = Color(0.50, 0.50, 0.50, 0.45)
const ZONE_BORDER       = Color(1.0, 1.0, 1.0, 0.6)

func _compute_zone_positions():
	var vp    = get_viewport_rect().size
	var cx    = vp.x / 2.0
	var sx    = vp.x * 0.28  # distância horizontal dos lados

	zone_positions = {
		Battler.ZoneID.ENEMY_BACK:  Vector2(cx,      vp.y * 0.08),
		Battler.ZoneID.ENEMY_LEFT:  Vector2(cx - sx, vp.y * 0.20),
		Battler.ZoneID.ENEMY_RIGHT: Vector2(cx + sx, vp.y * 0.20),
		Battler.ZoneID.ENEMY_FRONT: Vector2(cx,      vp.y * 0.32),
		Battler.ZoneID.CENTER:      Vector2(cx,      vp.y * 0.44),
		Battler.ZoneID.ALLY_FRONT:  Vector2(cx,      vp.y * 0.56),
		Battler.ZoneID.ALLY_LEFT:   Vector2(cx - sx, vp.y * 0.68),
		Battler.ZoneID.ALLY_RIGHT:  Vector2(cx + sx, vp.y * 0.68),
		Battler.ZoneID.ALLY_BACK:   Vector2(cx,      vp.y * 0.80),
	}

func _draw():
	var font = ThemeDB.fallback_font

	# Desenha as zonas
	for zone_id in zone_positions:
		var pos  = zone_positions[zone_id]
		var rect = Rect2(pos - ZONE_SIZE / 2.0, ZONE_SIZE)

		var fill: Color
		if zone_id == Battler.ZoneID.CENTER:
			fill = ZONE_COLOR_CENTER
		elif zone_id in [Battler.ZoneID.ALLY_BACK, Battler.ZoneID.ALLY_LEFT,
						 Battler.ZoneID.ALLY_RIGHT, Battler.ZoneID.ALLY_FRONT]:
			fill = ZONE_COLOR_ALLY
		else:
			fill = ZONE_COLOR_ENEMY

		draw_rect(rect, fill)
		draw_rect(rect, ZONE_BORDER, false, 2.0)
		draw_string(font, pos + Vector2(-ZONE_SIZE.x / 2.0 + 4, -6),
					_zone_name(zone_id), HORIZONTAL_ALIGNMENT_LEFT, -1, 11)

	# Desenha os combatentes como blocos
	for b in all_battlers:
		if b.hp <= 0:
			continue
		var pos = zone_positions.get(b.zone, Vector2.ZERO)

		# Offset para múltiplos na mesma zona
		var occupants = zone_occupants.get(b.zone, [])
		var idx = occupants.find(b)
		var offset = Vector2((idx - (occupants.size() - 1) / 2.0) * (BATTLER_SIZE.x + 4), 0)
		pos += offset

		var color: Color
		if b == player:
			color = Color.CORNFLOWER_BLUE
		elif b.team == Battler.Team.ALLY:
			color = Color.MEDIUM_SEA_GREEN
		else:
			color = Color.TOMATO

		var rect = Rect2(pos - BATTLER_SIZE / 2.0, BATTLER_SIZE)
		draw_rect(rect, color)
		draw_rect(rect, Color.WHITE, false, 2.0)

		# Nome
		draw_string(font, pos + Vector2(-BATTLER_SIZE.x / 2.0, -BATTLER_SIZE.y / 2.0 - 4),
					b.char_name, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color.WHITE)

		# Barra de HP
		var hp_ratio  = float(b.hp) / float(b.max_hp)
		var bar_y     = pos.y + BATTLER_SIZE.y / 2.0 + 4
		var bar_left  = pos.x - BATTLER_SIZE.x / 2.0
		draw_rect(Rect2(Vector2(bar_left, bar_y), Vector2(BATTLER_SIZE.x, 5)), Color.DARK_RED)
		draw_rect(Rect2(Vector2(bar_left, bar_y), Vector2(BATTLER_SIZE.x * hp_ratio, 5)), Color.LIME_GREEN)

# ==========================================
# ESTADO DA BATALHA
# ==========================================
var player: Battler
var all_battlers: Array = []

# Mapa de ocupação: ZoneID -> Array[Battler]
var zone_occupants: Dictionary = {}

var join_window_active: bool = false
var join_window_timer: float = 0.0
const JOIN_WINDOW: float     = 0.5

var battle_over: bool        = false

# Resultado entre batalhas
var showing_result: bool     = false
var result_timer: float      = 0.0
const RESULT_DURATION: float = 10.0

# ==========================================
# INICIALIZAÇÃO
# ==========================================
func _ready():
	_compute_zone_positions()
	_setup_battlers()
	_connect_buttons()
	result_overlay.hide()
	_update_ui()

func _setup_battlers():
	player              = Battler.new()
	player.char_name    = GameData.char_name
	player.team         = Battler.Team.ALLY
	player.hp           = 100
	player.max_hp       = 100
	player.attack       = 20
	player.action_speed = 0.3
	player.zone         = Battler.ZoneID.ALLY_BACK
	player.weapon_range = "short"

	var kael            = Battler.new()
	kael.char_name      = "Kael"
	kael.team           = Battler.Team.ALLY
	kael.hp             = 120
	kael.max_hp         = 120
	kael.attack         = 18
	kael.action_speed   = 0.28
	kael.zone           = Battler.ZoneID.ALLY_LEFT
	kael.weapon_range   = "short"
	kael.postura        = 70
	kael.arraigo        = -40
	kael.mira           = -60
	kael.coesao         = 10
	kael.tatica         = -60

	var lyra            = Battler.new()
	lyra.char_name      = "Lyra"
	lyra.team           = Battler.Team.ALLY
	lyra.hp             = 70
	lyra.max_hp         = 70
	lyra.attack         = 22
	lyra.action_speed   = 0.22
	lyra.zone           = Battler.ZoneID.ALLY_RIGHT
	lyra.weapon_range   = "long"
	lyra.postura        = -60
	lyra.arraigo        = 40
	lyra.mira           = 70
	lyra.coesao         = 20
	lyra.tatica         = 10

	# Inimigos sorteados pelo banco de dados
	var spawned = EnemyDatabase.spawn_enemies(GameData.current_floor, GameData.current_sublevel)

	all_battlers = [player, kael, lyra] + spawned
	_rebuild_zone_occupants()
	print("Batalha %d-%d: %d inimigo(s) spawnado(s)" % [
		GameData.current_floor, GameData.current_sublevel, spawned.size()
	])

func _connect_buttons():
	btn_attack.pressed.connect(_on_attack_pressed)
	btn_move_up.pressed.connect(func():    _try_move(player, "up"))
	btn_move_down.pressed.connect(func():  _try_move(player, "down"))
	btn_move_left.pressed.connect(func():  _try_move(player, "left"))
	btn_move_right.pressed.connect(func(): _try_move(player, "right"))

# ==========================================
# LOOP PRINCIPAL
# ==========================================
func _process(delta: float):
	if showing_result:
		result_timer -= delta
		label_timer.text = "Fechando em %ds..." % ceili(result_timer)
		if result_timer <= 0.0:
			_dismiss_result()
		queue_redraw()
		return
	if battle_over:
		return
	_update_action_bars(delta)
	_update_ui()
	queue_redraw()

func _input(event: InputEvent):
	if showing_result and event.is_pressed():
		_dismiss_result()

# ==========================================
# BARRAS DE AÇÃO
# ==========================================
func _update_action_bars(delta: float):
	# Contagem regressiva de quem está esperando alvo
	for b in all_battlers:
		if b.is_waiting:
			b.wait_timer -= delta
			if b.wait_timer <= 0.0:
				b.is_waiting  = false
				b.action_bar  = 0.0
				print("%s perdeu a vez (sem alvo no tempo limite)." % b.char_name)

	if join_window_active:
		join_window_timer -= delta
		for b in all_battlers:
			if b.is_acting or b.bar_frozen or b.is_waiting:
				continue
			if b.action_bar < 1.0:
				b.action_bar += b.action_speed * delta
				if b.action_bar >= 1.0:
					b.action_bar = 1.0
					b.is_acting  = true
		if join_window_timer <= 0.0:
			join_window_active = false
			_resolve_actions()
		return

	for b in all_battlers:
		if b.is_acting or b.bar_frozen or b.is_waiting:
			continue
		if b.action_bar < 1.0:
			b.action_bar += b.action_speed * delta
			if b.action_bar >= 1.0:
				b.action_bar = 1.0
				b.is_acting  = true
				if not join_window_active:
					join_window_active = true
					join_window_timer  = JOIN_WINDOW

# ==========================================
# RESOLUÇÃO DE AÇÕES
# ==========================================
func _resolve_actions():
	for b in all_battlers:
		if not b.is_acting:
			b.bar_frozen = true

	var acting: Array = all_battlers.filter(func(b): return b.is_acting)

	# 1. Dar ponto de movimento a todos que agiram
	for b in acting:
		b.movement_points = min(b.movement_points + 1, 1)
		b.is_acting = false

	# 2. IA de movimento para aliados e inimigos (não o jogador)
	for b in acting:
		if b == player:
			continue
		_run_ai_movement(b)

	_rebuild_zone_occupants()

	# 3. Executar ataques
	for b in acting:
		var zones = _get_attackable_zones(b)
		if zones.is_empty():
			b.is_waiting = true
			b.wait_timer = Battler.WAIT_DURATION
			continue

		var target_zone = _get_ai_target_zone(b, zones) if b != player else zones[0]
		var targets_in_zone = zone_occupants.get(target_zone, []).filter(
			func(t): return t.hp > 0
		)
		for target in targets_in_zone:
			_apply_damage(b, target)
		b.action_bar = 0.0

	for b in all_battlers:
		b.bar_frozen = false

	_check_battle_end()

func _apply_damage(attacker: Battler, target: Battler):
	var dmg = attacker.attack
	target.hp = max(0, target.hp - dmg)
	print("%s [%s] atacou %s por %d! HP: %d/%d" % [
		attacker.char_name, _zone_name(attacker.zone),
		target.char_name, dmg, target.hp, target.max_hp
	])

# ==========================================
# IA DE PERSONALIDADE
# ==========================================
func _run_ai_movement(battler: Battler):
	if battler.movement_points <= 0:
		return

	var preferred = _get_preferred_zone(battler)
	var has_targets = not _get_attackable_zones(battler).is_empty()

	# Fluido sem alvo: avança para entrar em alcance
	if battler.arraigo > 30 and not has_targets:
		_ai_move(battler, "up")
		return

	# Rígido ou sem alvo: tenta retornar à zona preferida
	if battler.arraigo < -30 or not has_targets:
		if battler.zone != preferred:
			_ai_move(battler, _zone_to_direction(preferred))
		return

	# Tem alvo mas quer perfurar linha de trás: avança para ganhar alcance
	if battler.mira > 50 and _get_attacker_layer(battler.zone) > 1:
		_ai_move(battler, "up")

func _get_preferred_zone(battler: Battler) -> int:
	# Postura define a linha preferida
	var preferred: int
	if battler.postura < -33:
		preferred = Battler.ZoneID.ALLY_BACK if battler.team == Battler.Team.ALLY \
					else Battler.ZoneID.ENEMY_BACK
	elif battler.postura > 33:
		preferred = Battler.ZoneID.ALLY_FRONT if battler.team == Battler.Team.ALLY \
					else Battler.ZoneID.ENEMY_FRONT
	else:
		preferred = Battler.ZoneID.ALLY_LEFT if battler.team == Battler.Team.ALLY \
					else Battler.ZoneID.ENEMY_LEFT

	# Coesão alta: tenta ficar na mesma zona do jogador
	if battler.team == Battler.Team.ALLY and battler.coesao > 50:
		var ally_zones = [Battler.ZoneID.ALLY_BACK, Battler.ZoneID.ALLY_LEFT,
						  Battler.ZoneID.ALLY_RIGHT, Battler.ZoneID.ALLY_FRONT]
		if player.zone in ally_zones:
			preferred = player.zone

	# Coesão baixa: evita a zona do jogador
	if battler.team == Battler.Team.ALLY and battler.coesao < -50:
		if preferred == player.zone:
			preferred = Battler.ZoneID.ALLY_RIGHT if preferred != Battler.ZoneID.ALLY_RIGHT \
						else Battler.ZoneID.ALLY_LEFT

	return preferred

func _get_ai_target_zone(attacker: Battler, zones: Array) -> int:
	if zones.is_empty():
		return -1

	var back_z  = Battler.ZoneID.ENEMY_BACK  if attacker.team == Battler.Team.ALLY \
				  else Battler.ZoneID.ALLY_BACK
	var front_z = Battler.ZoneID.ENEMY_FRONT if attacker.team == Battler.Team.ALLY \
				  else Battler.ZoneID.ALLY_FRONT

	if attacker.mira < -33:
		# Frontal: prefere zona da frente inimiga
		return front_z if zones.has(front_z) else zones[0]

	if attacker.mira > 33:
		# Perfurante: prefere zona de trás inimiga
		return back_z if zones.has(back_z) else zones.back()

	# Oportunista: alvo com menos HP
	var best_zone = zones[0]
	var lowest_hp = 999999
	for z in zones:
		for b in zone_occupants.get(z, []):
			if b.hp > 0 and b.hp < lowest_hp:
				lowest_hp = b.hp
				best_zone = z
	return best_zone

func _zone_to_direction(target_zone: int) -> String:
	match target_zone:
		Battler.ZoneID.ALLY_FRONT,  Battler.ZoneID.ENEMY_FRONT: return "up"
		Battler.ZoneID.ALLY_BACK,   Battler.ZoneID.ENEMY_BACK:  return "down"
		Battler.ZoneID.ALLY_LEFT,   Battler.ZoneID.ENEMY_LEFT:  return "left"
		Battler.ZoneID.ALLY_RIGHT,  Battler.ZoneID.ENEMY_RIGHT: return "right"
	return ""

# Move de IA sem trigger de join window
func _ai_move(battler: Battler, direction: String):
	if battler.movement_points <= 0:
		return
	var destination = _get_move_destination(battler.zone, direction)
	if destination == -1:
		return
	battler.zone            = destination
	battler.movement_points -= 1
	_rebuild_zone_occupants()
	print("%s moveu para %s" % [battler.char_name, _zone_name(destination)])

# ==========================================
# MOVIMENTAÇÃO
# ==========================================
func _try_move(battler: Battler, direction: String):
	if battler.movement_points <= 0:
		return

	var destination = _get_move_destination(battler.zone, direction)
	if destination == -1:
		return

	battler.zone            = destination
	battler.movement_points -= 1
	_rebuild_zone_occupants()
	print("%s moveu para %s" % [battler.char_name, _zone_name(destination)])

	# Se estava esperando e agora tem alcance, dispara o ataque imediatamente
	if battler.is_waiting and not _get_attackable_zones(battler).is_empty():
		battler.is_waiting = false
		battler.is_acting  = true
		if not join_window_active:
			join_window_active = true
			join_window_timer  = JOIN_WINDOW

func _get_move_destination(from_zone: int, direction: String) -> int:
	var is_ally = from_zone in [
		Battler.ZoneID.ALLY_BACK, Battler.ZoneID.ALLY_LEFT,
		Battler.ZoneID.ALLY_RIGHT, Battler.ZoneID.ALLY_FRONT
	]

	var dest: int
	if is_ally:
		match direction:
			"up":    dest = Battler.ZoneID.ALLY_FRONT
			"down":  dest = Battler.ZoneID.ALLY_BACK
			"left":  dest = Battler.ZoneID.ALLY_LEFT
			"right": dest = Battler.ZoneID.ALLY_RIGHT
			_:       return -1
	else:
		match direction:
			"up":    dest = Battler.ZoneID.ENEMY_FRONT
			"down":  dest = Battler.ZoneID.ENEMY_BACK
			"left":  dest = Battler.ZoneID.ENEMY_LEFT
			"right": dest = Battler.ZoneID.ENEMY_RIGHT
			_:       return -1

	# Não move se já está na zona destino
	if dest == from_zone:
		return -1
	return dest

# ==========================================
# SISTEMA DE ALCANCE E ESCUDO
# ==========================================
func _get_attackable_zones(attacker: Battler) -> Array:
	var enemy_zones: Array
	var front_zone: int
	var left_zone: int
	var right_zone: int
	var back_zone: int

	if attacker.team == Battler.Team.ALLY:
		front_zone = Battler.ZoneID.ENEMY_FRONT
		left_zone  = Battler.ZoneID.ENEMY_LEFT
		right_zone = Battler.ZoneID.ENEMY_RIGHT
		back_zone  = Battler.ZoneID.ENEMY_BACK
	else:
		front_zone = Battler.ZoneID.ALLY_FRONT
		left_zone  = Battler.ZoneID.ALLY_LEFT
		right_zone = Battler.ZoneID.ALLY_RIGHT
		back_zone  = Battler.ZoneID.ALLY_BACK

	# Zonas alcançáveis pelo alcance da arma
	var reachable: Array = []
	var layer = _get_attacker_layer(attacker.zone)

	if attacker.weapon_range == "long":
		reachable = [front_zone, left_zone, right_zone, back_zone]
	elif layer == 1:  # frente aliada → alcança tudo
		reachable = [front_zone, left_zone, right_zone, back_zone]
	elif layer == 2:  # lados → alcança frente e lados
		reachable = [front_zone, left_zone, right_zone]
	else:             # fundo → alcança só frente inimiga
		reachable = [front_zone]

	# Filtra apenas zonas com inimigos vivos
	var occupied: Array = reachable.filter(func(z): return _zone_has_living(z, attacker.team))

	if occupied.is_empty():
		return []

	# Regra de escudo 1: zona da frente inimiga ocupada → obrigatório atacar ela
	if occupied.has(front_zone):
		return [front_zone]

	# Regra de escudo 2: ambos os lados ocupados → muro, não pode atacar o fundo
	var wall = occupied.has(left_zone) and occupied.has(right_zone)
	if wall:
		return [left_zone, right_zone]

	return occupied

func _get_attacker_layer(zone: int) -> int:
	match zone:
		Battler.ZoneID.ALLY_FRONT, Battler.ZoneID.ENEMY_FRONT:
			return 1
		Battler.ZoneID.ALLY_LEFT, Battler.ZoneID.ALLY_RIGHT,\
		Battler.ZoneID.ENEMY_LEFT, Battler.ZoneID.ENEMY_RIGHT:
			return 2
		_:
			return 3

func _zone_has_living(zone_id: int, attacker_team: int) -> bool:
	var occ: Array = zone_occupants.get(zone_id, [])
	return occ.any(func(b): return b.hp > 0 and b.team != attacker_team)

# ==========================================
# OCUPAÇÃO DE ZONAS
# ==========================================
func _rebuild_zone_occupants():
	zone_occupants.clear()
	for b in all_battlers:
		if not zone_occupants.has(b.zone):
			zone_occupants[b.zone] = []
		zone_occupants[b.zone].append(b)

# ==========================================
# CONDIÇÃO DE FIM
# ==========================================
func _check_battle_end():
	var living_enemies = all_battlers.filter(func(b): return b.team == Battler.Team.ENEMY and b.hp > 0)
	if living_enemies.is_empty():
		battle_over = true
		_show_result()
		return
	if player.hp <= 0:
		battle_over = true
		print("Derrota!")
		# TODO: tela de derrota

# ==========================================
# RESULTADO E PROGRESSÃO DE ANDAR
# ==========================================
func _show_result():
	var dead_enemies = all_battlers.filter(func(b): return b.team == Battler.Team.ENEMY)
	var xp_total = 0
	for e in dead_enemies:
		xp_total += int(e.max_hp * 0.5 + e.attack)

	var total    = EnemyDatabase.get_battles_per_floor(GameData.current_floor)
	var done     = GameData.battles_won_on_floor + 1
	var is_last  = done >= total

	var lines = ["— Batalha %d/%d concluída! —\n" % [done, total]]
	lines.append("EXP ganha: %d (sistema em breve)\n" % xp_total)
	if is_last:
		lines.append("Andar %d completo!" % GameData.current_floor)
	else:
		lines.append("Próxima batalha: %d/%d" % [done + 1, total])

	label_result_text.text = "".join(lines)
	result_overlay.show()
	showing_result = true
	result_timer   = RESULT_DURATION

func _dismiss_result():
	showing_result = false
	result_overlay.hide()

	var total = EnemyDatabase.get_battles_per_floor(GameData.current_floor)
	GameData.battles_won_on_floor += 1

	if GameData.battles_won_on_floor >= total:
		_complete_floor()
	else:
		_start_next_sublevel()

func _start_next_sublevel():
	GameData.current_sublevel += 1

	# Remove inimigos, mantém aliados com HP atual
	all_battlers = all_battlers.filter(func(b): return b.team == Battler.Team.ALLY)

	# Reseta estado de batalha dos aliados (mantém HP)
	for b in all_battlers:
		b.action_bar      = 0.0
		b.is_acting       = false
		b.bar_frozen      = false
		b.is_waiting      = false
		b.movement_points = 0

	# Spawna novos inimigos
	var spawned = EnemyDatabase.spawn_enemies(GameData.current_floor, GameData.current_sublevel)
	all_battlers += spawned
	_rebuild_zone_occupants()

	battle_over        = false
	join_window_active = false
	print("Iniciando batalha %d/%d do andar %d" % [
		GameData.current_sublevel,
		EnemyDatabase.get_battles_per_floor(GameData.current_floor),
		GameData.current_floor
	])

func _complete_floor():
	GameData.highest_floor_unlocked = max(
		GameData.highest_floor_unlocked,
		GameData.current_floor + 1
	)
	GameData.battles_won_on_floor = 0
	GameData.current_sublevel     = 1
	GameData.save()
	print("Andar %d completo! Voltando ao mapa." % GameData.current_floor)
	get_tree().change_scene_to_file("res://Scenes/CityMap.tscn")

# ==========================================
# UI
# ==========================================
func _on_attack_pressed():
	pass

func _update_ui():
	label_player_hp.text  = "%s  HP: %d/%d" % [player.char_name, player.hp, player.max_hp]
	var enemies = all_battlers.filter(func(b): return b.team == Battler.Team.ENEMY and b.hp > 0)
	label_enemy_hp.text   = "Inimigos vivos: %d" % enemies.size()
	action_bar_ui.value   = player.action_bar * 100.0
	label_action_pts.text = "Ação: PRONTO" if player.is_acting else "Ação: —"
	label_zone.text       = "Zona: " + _zone_name(player.zone)
	label_move_pts.text   = "Mov: %d" % player.movement_points

	# Botões de movimento só funcionam com ponto disponível
	var can_move = player.movement_points > 0
	btn_move_up.disabled    = not can_move
	btn_move_down.disabled  = not can_move
	btn_move_left.disabled  = not can_move
	btn_move_right.disabled = not can_move

func _zone_name(zone_id: int) -> String:
	match zone_id:
		Battler.ZoneID.ALLY_BACK:   return "Aliado Fundo"
		Battler.ZoneID.ALLY_LEFT:   return "Aliado Esquerda"
		Battler.ZoneID.ALLY_RIGHT:  return "Aliado Direita"
		Battler.ZoneID.ALLY_FRONT:  return "Aliado Frente"
		Battler.ZoneID.CENTER:      return "Centro"
		Battler.ZoneID.ENEMY_FRONT: return "Inimigo Frente"
		Battler.ZoneID.ENEMY_LEFT:  return "Inimigo Esquerda"
		Battler.ZoneID.ENEMY_RIGHT: return "Inimigo Direita"
		Battler.ZoneID.ENEMY_BACK:  return "Inimigo Fundo"
	return "?"
