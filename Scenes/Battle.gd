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

@onready var label_enemy_hp: Label      = $CanvasLayer/UI/LabelEnemyHP
@onready var label_player_hp: Label     = $CanvasLayer/UI/LabelPlayerHP
@onready var action_bar_ui: ProgressBar = $CanvasLayer/UI/ActionBar
@onready var label_action_pts: Label    = $CanvasLayer/UI/LabelActionPoints
@onready var btn_attack: Button         = $CanvasLayer/UI/BtnAttack

# ==========================================
# ESTADO DA BATALHA
# ==========================================
var player: Battler
var enemy: Battler
var all_battlers: Array = []

var join_window_active: bool  = false
var join_window_timer: float  = 0.0
const JOIN_WINDOW: float      = 0.5

var battle_over: bool = false

# ==========================================
# INICIALIZAÇÃO
# ==========================================
func _ready():
	_setup_battlers()
	btn_attack.pressed.connect(_on_attack_pressed)
	_update_ui()

func _setup_battlers():
	player            = Battler.new()
	player.char_name  = GameData.char_name
	player.team       = Battler.Team.ALLY
	player.hp         = 100
	player.max_hp     = 100
	player.attack     = 20
	player.action_speed = 0.3
	player.zone       = Battler.ZoneID.ALLY_BACK

	enemy             = Battler.new()
	enemy.char_name   = "Goblin"
	enemy.team        = Battler.Team.ENEMY
	enemy.hp          = 60
	enemy.max_hp      = 60
	enemy.attack      = 10
	enemy.action_speed = 0.25
	enemy.zone        = Battler.ZoneID.ENEMY_BACK

	all_battlers = [player, enemy]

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

		# Durante a janela, barras continuam enchendo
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

	# Enchimento normal
	for b in all_battlers:
		if b.is_acting or b.bar_frozen:
			continue
		b.action_bar += b.action_speed * delta
		if b.action_bar >= 1.0:
			b.action_bar  = 1.0
			b.is_acting   = true
			# Primeiro a encher — abre a janela de 0.5s
			if not join_window_active:
				join_window_active = true
				join_window_timer  = JOIN_WINDOW

# ==========================================
# RESOLUÇÃO DE AÇÕES
# ==========================================
func _resolve_actions():
	# Pausa barras de quem não está agindo
	for b in all_battlers:
		if not b.is_acting:
			b.bar_frozen = true

	var acting: Array = all_battlers.filter(func(b): return b.is_acting)

	# Ordena por quem encheu primeiro (por enquanto mantém a ordem da lista)
	for attacker in acting:
		var targets: Array = all_battlers.filter(func(b): return b.team != attacker.team and b.hp > 0)
		if targets.is_empty():
			continue
		_apply_damage(attacker, targets[0])

	# Reseta quem agiu
	for b in acting:
		b.is_acting  = false
		b.action_bar = 0.0

	# Descongela todos
	for b in all_battlers:
		b.bar_frozen = false

	_check_battle_end()

func _apply_damage(attacker: Battler, target: Battler):
	var dmg = attacker.attack
	target.hp = max(0, target.hp - dmg)
	print("%s atacou %s por %d de dano! HP: %d/%d" % [
		attacker.char_name, target.char_name, dmg, target.hp, target.max_hp
	])

# ==========================================
# CONDIÇÃO DE FIM DE BATALHA
# ==========================================
func _check_battle_end():
	if enemy.hp <= 0:
		battle_over = true
		print("Vitória!")
		GameData.highest_floor_unlocked += 1
		GameData.save()
		# TODO: mostrar tela de vitória e voltar ao mapa
		return

	if player.hp <= 0:
		battle_over = true
		print("Derrota!")
		# TODO: mostrar tela de derrota

# ==========================================
# UI
# ==========================================
func _on_attack_pressed():
	pass  # Fase 1: ataque já é a ação padrão, botão será expandido nas próximas fases

func _update_ui():
	label_player_hp.text = "%s  HP: %d / %d" % [player.char_name, player.hp, player.max_hp]
	label_enemy_hp.text  = "%s  HP: %d / %d" % [enemy.char_name,  enemy.hp,  enemy.max_hp]
	action_bar_ui.value  = player.action_bar * 100.0
	label_action_pts.text = "Ação: PRONTO" if player.is_acting else "Ação: —"
