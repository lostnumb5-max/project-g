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

# ==========================================
# ESTADO DA BATALHA
# ==========================================
var player: Battler
var enemy: Battler
var all_battlers: Array = []

# Mapa de ocupação: ZoneID -> Array[Battler]
var zone_occupants: Dictionary = {}

var join_window_active: bool = false
var join_window_timer: float = 0.0
const JOIN_WINDOW: float     = 0.5

var battle_over: bool = false

# ==========================================
# INICIALIZAÇÃO
# ==========================================
func _ready():
	_setup_battlers()
	_connect_buttons()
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

	enemy               = Battler.new()
	enemy.char_name     = "Goblin"
	enemy.team          = Battler.Team.ENEMY
	enemy.hp            = 60
	enemy.max_hp        = 60
	enemy.attack        = 10
	enemy.action_speed  = 0.25
	enemy.zone          = Battler.ZoneID.ENEMY_BACK
	enemy.weapon_range  = "short"

	all_battlers = [player, enemy]
	_rebuild_zone_occupants()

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
	if battle_over:
		return
	_update_action_bars(delta)
	_update_ui()

# ==========================================
# BARRAS DE AÇÃO
# ==========================================
func _update_action_bars(delta: float):
	if join_window_active:
		join_window_timer -= delta
		for b in all_battlers:
			if b.is_acting or b.bar_frozen:
				continue
			b.action_bar += b.action_speed * delta
			if b.action_bar >= 1.0:
				b.action_bar = 1.0
				b.is_acting  = true
		if join_window_timer <= 0.0:
			join_window_active = false
			_resolve_actions()
		return

	for b in all_battlers:
		if b.is_acting or b.bar_frozen:
			continue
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

	for attacker in acting:
		var targets = _get_attackable_zones(attacker)
		if targets.is_empty():
			print("%s não tem alvo alcançável!" % attacker.char_name)
			continue
		# Ataca a primeira zona alcançável com inimigos
		var target_zone = targets[0]
		var enemies_in_zone = zone_occupants.get(target_zone, []).filter(
			func(b): return b.hp > 0
		)
		for target in enemies_in_zone:
			_apply_damage(attacker, target)

	for b in acting:
		b.is_acting       = false
		b.action_bar      = 0.0
		b.movement_points = min(b.movement_points + 1, 1)  # ganha 1 ponto, máximo 1

	for b in all_battlers:
		b.bar_frozen = false

	# IA inimiga: usa ponto de movimento para avançar
	if enemy.movement_points > 0 and enemy.hp > 0:
		_try_move(enemy, "up")

	_check_battle_end()

func _apply_damage(attacker: Battler, target: Battler):
	var dmg = attacker.attack
	target.hp = max(0, target.hp - dmg)
	print("%s [%s] atacou %s por %d! HP: %d/%d" % [
		attacker.char_name, _zone_name(attacker.zone),
		target.char_name, dmg, target.hp, target.max_hp
	])

# ==========================================
# MOVIMENTAÇÃO
# ==========================================
func _try_move(battler: Battler, direction: String):
	if battler.movement_points <= 0:
		return

	var destination = _get_move_destination(battler.zone, direction)
	if destination == -1:
		return

	battler.zone           = destination
	battler.movement_points -= 1
	_rebuild_zone_occupants()
	print("%s moveu para %s" % [battler.char_name, _zone_name(destination)])

func _get_move_destination(from_zone: int, direction: String) -> int:
	match from_zone:
		Battler.ZoneID.ALLY_BACK:
			match direction:
				"up":    return Battler.ZoneID.ALLY_LEFT
				"left":  return Battler.ZoneID.ALLY_LEFT
				"right": return Battler.ZoneID.ALLY_RIGHT
		Battler.ZoneID.ALLY_LEFT:
			match direction:
				"up":    return Battler.ZoneID.ALLY_FRONT
				"down":  return Battler.ZoneID.ALLY_BACK
				"right": return Battler.ZoneID.ALLY_RIGHT
		Battler.ZoneID.ALLY_RIGHT:
			match direction:
				"up":    return Battler.ZoneID.ALLY_FRONT
				"down":  return Battler.ZoneID.ALLY_BACK
				"left":  return Battler.ZoneID.ALLY_LEFT
		Battler.ZoneID.ALLY_FRONT:
			match direction:
				"down":  return Battler.ZoneID.ALLY_LEFT
				"left":  return Battler.ZoneID.ALLY_LEFT
				"right": return Battler.ZoneID.ALLY_RIGHT
		# Inimigo — direções espelhadas (up = avançar = ir para frente aliada)
		Battler.ZoneID.ENEMY_BACK:
			match direction:
				"up":    return Battler.ZoneID.ENEMY_LEFT
				"left":  return Battler.ZoneID.ENEMY_LEFT
				"right": return Battler.ZoneID.ENEMY_RIGHT
		Battler.ZoneID.ENEMY_LEFT:
			match direction:
				"up":    return Battler.ZoneID.ENEMY_FRONT
				"down":  return Battler.ZoneID.ENEMY_BACK
				"right": return Battler.ZoneID.ENEMY_RIGHT
		Battler.ZoneID.ENEMY_RIGHT:
			match direction:
				"up":    return Battler.ZoneID.ENEMY_FRONT
				"down":  return Battler.ZoneID.ENEMY_BACK
				"left":  return Battler.ZoneID.ENEMY_LEFT
		Battler.ZoneID.ENEMY_FRONT:
			match direction:
				"down":  return Battler.ZoneID.ENEMY_LEFT
				"left":  return Battler.ZoneID.ENEMY_LEFT
				"right": return Battler.ZoneID.ENEMY_RIGHT
	return -1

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
	if enemy.hp <= 0:
		battle_over = true
		print("Vitória!")
		GameData.highest_floor_unlocked += 1
		GameData.save()
		return
	if player.hp <= 0:
		battle_over = true
		print("Derrota!")

# ==========================================
# UI
# ==========================================
func _on_attack_pressed():
	pass

func _update_ui():
	label_player_hp.text  = "%s  HP: %d/%d" % [player.char_name, player.hp, player.max_hp]
	label_enemy_hp.text   = "%s  HP: %d/%d" % [enemy.char_name,  enemy.hp,  enemy.max_hp]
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
