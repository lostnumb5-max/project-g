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
@onready var label_enemy_hp:  Label      = $CanvasLayer/UI/LabelEnemyHP
@onready var label_player_hp: Label      = $CanvasLayer/UI/LabelPlayerHP
@onready var action_bar_ui:   ProgressBar = $CanvasLayer/UI/ActionBar
@onready var hp_bar:          ProgressBar = $CanvasLayer/UI/HPBar
@onready var mp_bar:          ProgressBar = $CanvasLayer/UI/MPBar
@onready var label_action_pts: Label     = $CanvasLayer/UI/LabelActionPoints
@onready var btn_attack:  Button         = $CanvasLayer/UI/BtnAttack
@onready var btn_revive:  Button         = $CanvasLayer/UI/BtnRevive
@onready var btn_modo:    Button         = $CanvasLayer/UI/BtnModo
@onready var btn_magic1:  Button         = $CanvasLayer/UI/BtnMagic1
@onready var btn_magic2:  Button         = $CanvasLayer/UI/BtnMagic2
@onready var btn_item:    Button         = $CanvasLayer/UI/BtnItem

# Ícones dos botões
var _icon_atk_n:   Texture2D
var _icon_atk_s:   Texture2D
var _icon_mag_n:   Texture2D
var _icon_mag_s:   Texture2D
var _icon_mag1_n:  Texture2D
var _icon_mag1_s:  Texture2D
var _icon_ite_n:   Texture2D
var _icon_ite_s:   Texture2D
var _icon_rev_n:   Texture2D
var _icon_rev_s:   Texture2D
var _icon_dod:     Texture2D
var _icon_def:     Texture2D

# UI — Fase 2
@onready var btn_move_up: Button        = $CanvasLayer/UI/BtnMoveUp
@onready var btn_move_down: Button      = $CanvasLayer/UI/BtnMoveDown
@onready var btn_move_left: Button      = $CanvasLayer/UI/BtnMoveLeft
@onready var btn_move_right: Button     = $CanvasLayer/UI/BtnMoveRight
@onready var label_zone: Label          = $CanvasLayer/UI/LabelZone
@onready var label_move_pts: Label      = $CanvasLayer/UI/LabelMovePoints

# Overlay de resultado
@onready var result_overlay: ColorRect      = $CanvasLayer/ResultOverlay
@onready var label_result_text: Label       = $CanvasLayer/ResultOverlay/LabelResultText
@onready var label_timer: Label             = $CanvasLayer/ResultOverlay/LabelTimer

# Overlay de derrota
@onready var defeat_overlay: ColorRect      = $CanvasLayer/DefeatOverlay
@onready var label_derrota: Label           = $CanvasLayer/DefeatOverlay/LabelDerrota
@onready var btn_tentar_novamente: Button   = $CanvasLayer/DefeatOverlay/BtnTentarNovamente
@onready var btn_voltar_cidade: Button      = $CanvasLayer/DefeatOverlay/BtnVoltarCidade

# ==========================================
# VISUAL POR BLOCOS (PLACEHOLDER)
# ==========================================
var zone_positions: Dictionary = {}
const ZONE_SIZE    = Vector2(130, 70)
const BATTLER_SIZE = Vector2(48, 48)

# Perspectiva pseudo-3D
const PERSP_SCALE_TOP    := 0.50   # escala no topo (inimigos distantes)
const PERSP_SCALE_BOTTOM := 1.30   # escala na base (jogador próximo)

# Câmera / foco
var _camera: Camera2D    = null
var _cam_tween: Tween    = null
const CAM_ZOOM_FOCUS     := Vector2(1.7, 1.7)
const CAM_ZOOM_SPEED     := 0.28

const ZONE_COLOR_ALLY   = Color(0.20, 0.35, 0.70, 0.45)
const ZONE_COLOR_ENEMY  = Color(0.70, 0.20, 0.20, 0.45)
const ZONE_COLOR_CENTER = Color(0.50, 0.50, 0.50, 0.45)
const ZONE_BORDER       = Color(1.0, 1.0, 1.0, 0.6)

var _pulse_time: float = 0.0

func _update_zone_visuals(delta: float) -> void:
	_pulse_time += delta
	var pulse_slow := (sin(_pulse_time * 3.5) * 0.5 + 0.5)   # 0..1 lento
	var pulse_fast := (sin(_pulse_time * 8.0) * 0.5 + 0.5)   # 0..1 rápido

	var attackable_zones: Array = []
	if _is_target_selection_active():
		attackable_zones = _get_attackable_zones(player)

	for zone_id in zone_nodes:
		var zone_node: Node2D = zone_nodes[zone_id]
		var base_sp:   Sprite2D = zone_node.get_node_or_null("Base")
		var frame_sp:  Sprite2D = zone_node.get_node_or_null("Frame")
		if base_sp == null:
			continue

		var occupants: Array = zone_occupants.get(zone_id, [])
		var has_enemy: bool    = occupants.any(func(b): return b.team == Battler.Team.ENEMY and b.hp > 0)
		var has_ally: bool     = occupants.any(func(b): return b.team == Battler.Team.ALLY  and b.hp > 0)
		var is_player_zone: bool = player != null and player.zone == zone_id
		var is_targeted: bool    = selected_target != null and selected_target.zone == zone_id
		var is_attackable: bool  = attackable_zones.has(zone_id)
		var has_dead_only: bool  = (not occupants.is_empty()) and \
								   occupants.all(func(b): return b.hp <= 0)

		var base_col: Color
		var frame_col: Color
		var zone_sc := 1.0

		if is_targeted:
			# Zona do alvo selecionado — amarelo pulsante rápido
			var a := 0.55 + pulse_fast * 0.35
			base_col  = Color(1.0, 0.88, 0.1, a)
			frame_col = Color(1.0, 0.95, 0.0, 1.0)
			zone_sc   = 1.0 + pulse_fast * 0.06
		elif is_attackable:
			# Zona atacável mas não selecionada — laranja suave pulsante
			var a := 0.35 + pulse_slow * 0.25
			base_col  = Color(1.0, 0.55, 0.15, a)
			frame_col = Color(1.0, 0.65, 0.3, 0.8 + pulse_slow * 0.2)
			zone_sc   = 1.0 + pulse_slow * 0.025
		elif is_player_zone:
			# Zona do jogador — verde claro
			base_col  = Color(0.25, 0.95, 0.35, 0.50)
			frame_col = Color(0.4,  1.0,  0.5,  0.85)
		elif has_enemy and has_ally:
			# Zona mista (rara) — roxo
			base_col  = Color(0.75, 0.25, 0.85, 0.45)
			frame_col = Color(0.85, 0.45, 1.0,  0.75)
		elif has_enemy:
			# Inimigo presente — vermelho
			base_col  = Color(0.90, 0.20, 0.20, 0.45)
			frame_col = Color(1.0,  0.40, 0.40, 0.80)
		elif has_ally:
			# Aliado presente — azul
			base_col  = Color(0.20, 0.45, 1.00, 0.45)
			frame_col = Color(0.40, 0.60, 1.0,  0.80)
		elif has_dead_only:
			# Zona com mortos — escuro esmaecido
			base_col  = Color(0.15, 0.15, 0.15, 0.35)
			frame_col = Color(0.35, 0.35, 0.35, 0.50)
		else:
			# Zona vazia — neutro muito transparente
			base_col  = Color(1.0, 1.0, 1.0, 0.18)
			frame_col = Color(1.0, 1.0, 1.0, 0.40)

		base_sp.self_modulate  = base_col
		if frame_sp:
			frame_sp.self_modulate = frame_col
		zone_node.scale = Vector2(zone_sc, zone_sc)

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
	# Sincroniza os nós de zona com as posições calculadas
	for zone_id in zone_nodes:
		if zone_positions.has(zone_id):
			zone_nodes[zone_id].position = zone_positions[zone_id]

func _draw():
	var font = ThemeDB.fallback_font

	# Desenha os combatentes como blocos (ordenados por Y para z-order correto)
	var sorted_battlers = all_battlers.duplicate()
	sorted_battlers.sort_custom(func(a, b_): return a.visual_pos.y < b_.visual_pos.y)

	for b in sorted_battlers:
		if b.hp <= 0:
			continue
		var pos = b.visual_pos

		# Offset lateral para múltiplos na mesma zona lógica
		var occupants = zone_occupants.get(b.zone, [])
		var idx = occupants.find(b)
		var offset = Vector2((idx - (occupants.size() - 1) / 2.0) * (BATTLER_SIZE.x + 4), 0)
		pos += offset

		# Tamanho escalado por perspectiva
		var ps     = _get_perspective_scale(pos.y)
		var bsize  = BATTLER_SIZE * ps

		# Bloco colorido — pula o player (ele tem sprite próprio)
		if b != player:
			var color: Color
			if b.team == Battler.Team.ALLY:
				color = Color.MEDIUM_SEA_GREEN
			else:
				color = Color.TOMATO
			var rect = Rect2(pos - bsize / 2.0, bsize)
			draw_rect(rect, color)
			draw_rect(rect, Color.WHITE, false, 2.0)

		# Nome
		var font_sz = int(lerp(9.0, 12.0, ps / PERSP_SCALE_BOTTOM))
		draw_string(font, pos + Vector2(-bsize.x / 2.0, -bsize.y / 2.0 - 4),
					b.char_name, HORIZONTAL_ALIGNMENT_LEFT, -1, font_sz, Color.WHITE)

		# Barra de HP
		var hp_ratio  = float(b.hp) / float(b.max_hp)
		var bar_h     = maxf(3.0, 5.0 * ps)
		var bar_y     = pos.y + bsize.y / 2.0 + 3
		var bar_left  = pos.x - bsize.x / 2.0
		draw_rect(Rect2(Vector2(bar_left, bar_y), Vector2(bsize.x, bar_h)), Color.DARK_RED)
		draw_rect(Rect2(Vector2(bar_left, bar_y), Vector2(bsize.x * hp_ratio, bar_h)), Color.LIME_GREEN)

		# Barra de ação (amarela)
		var action_y = bar_y + bar_h + 2
		var act_h    = maxf(2.0, 4.0 * ps)
		draw_rect(Rect2(Vector2(bar_left, action_y), Vector2(bsize.x, act_h)), Color(0.2, 0.2, 0.0))
		draw_rect(Rect2(Vector2(bar_left, action_y), Vector2(bsize.x * b.action_bar, act_h)), Color.YELLOW)

		# Pontos de status ativos
		if not b.active_statuses.is_empty():
			var dot_x = bar_left + 3.0
			for entry in b.active_statuses:
				var sd = StatusDatabase.get_status(entry["id"])
				var dot_col = sd.get("cor", Color.WHITE)
				draw_circle(Vector2(dot_x, action_y + act_h + 4), maxf(2.0, 3.0 * ps), dot_col)
				dot_x += 7.0


	# Indicadores de seleção de alvo
	if _is_target_selection_active():
		var valid_zones = _get_attackable_zones(player)
		for b in all_battlers:
			if b.team != Battler.Team.ENEMY or b.hp <= 0:
				continue
			var occ2 = zone_occupants.get(b.zone, [])
			var i2   = occ2.find(b)
			var off2 = Vector2((i2 - (occ2.size() - 1) / 2.0) * (BATTLER_SIZE.x + 4), 0)
			var p2   = b.visual_pos + off2
			var r    = BATTLER_SIZE.x / 2.0

			if b == selected_target:
				draw_arc(p2, r + 6, 0, TAU, 32, Color(1.0, 0.85, 0.0), 3.0)
			elif valid_zones.has(b.zone):
				draw_arc(p2, r + 4, 0, TAU, 32, Color(1.0, 1.0, 0.6, 0.9), 2.0)
			else:
				draw_arc(p2, r + 4, 0, TAU, 32, Color(0.5, 0.5, 0.5, 0.5), 1.5)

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

# Ação selecionada pelo jogador (muda ícone imediatamente ao tocar)
var selected_action: String  = "attack"  # "attack" | "magic1" | "magic2" | "item"
var _prev_selected_action: String = "attack"
var _btn_bob_tween: Tween = null
var _btn_bob_origin_y: float = 0.0
var _label_no_skills: Label = null

# Hold-to-select nos botões de magia
var _magic_hold_slot: int    = -1   # 0 = magic1, 1 = magic2
var _magic_hold_timer: float = 0.0
const MAGIC_HOLD_THRESHOLD: float = 0.4

# Painel de seleção de magia (criado dinamicamente)
var _magic_picker: Control = null

# Hold-to-select no botão de item
var _item_hold_timer: float  = 0.0
var _item_hold_active: bool  = false

# Item selecionado para uso
var _item_picker: Control     = null
var _selected_item_id: String = ""

# ==========================================
# NÚMEROS FLUTUANTES
# ==========================================
var _floaters: Array = []
var _floater_layer: CanvasLayer = null
const FLOATER_DURATION: float = 1.5
const FLOATER_GRAVITY:  float = 380.0

func _init_floater_layer() -> void:
	_floater_layer = CanvasLayer.new()
	_floater_layer.layer = 20
	add_child(_floater_layer)

func _add_floater(world_pos: Vector2, text: String, color: Color, is_crit: bool = false) -> void:
	if _floater_layer == null:
		_init_floater_layer()

	var lbl := Label.new()
	lbl.text = text
	lbl.add_theme_font_size_override("font_size", 20 if is_crit else 14)
	lbl.modulate = color
	lbl.position = world_pos - Vector2(30.0, 0.0)
	_floater_layer.add_child(lbl)

	_floaters.append({
		"label":      lbl,
		"life":       FLOATER_DURATION,
		"elapsed":    0.0,
		"pos":        world_pos,
		"vel_x":      randf_range(-65.0, 65.0),
		"vel_y":      randf_range(-210.0, -260.0),
		"base_color": color,
		"is_crit":    is_crit,
	})

func _update_floaters(delta: float) -> void:
	var i: int = _floaters.size() - 1
	while i >= 0:
		var f: Dictionary = _floaters[i]
		f["life"]    -= delta
		f["elapsed"] += delta

		if f["life"] <= 0.0:
			f["label"].queue_free()
			_floaters.remove_at(i)
			i -= 1
			continue

		var elapsed: float = f["elapsed"]
		var t: float = 1.0 - (f["life"] / FLOATER_DURATION)

		# Física de parábola
		f["vel_y"] += FLOATER_GRAVITY * delta
		f["pos"] = f["pos"] + Vector2(f["vel_x"] * delta, f["vel_y"] * delta)

		# Scale punch
		var punch_t: float = minf(elapsed / 0.12, 1.0)
		var sc: float      = lerp(0.15, 1.0, punch_t)
		var is_crit: bool  = f["is_crit"]
		if is_crit and elapsed < 0.22:
			sc *= lerp(1.55, 1.0, elapsed / 0.22)
		f["label"].scale = Vector2(sc, sc)

		# Alpha: cheio até 55%, depois fade
		var alpha: float = 1.0 if t < 0.55 else (1.0 - (t - 0.55) / 0.45)

		# Flash em críticos nos primeiros 0.10 s
		var draw_col: Color = f["base_color"]
		if is_crit and elapsed < 0.10:
			draw_col = draw_col.lerp(Color.WHITE, 1.0 - (elapsed / 0.10))

		# Tremida em críticos nos primeiros 0.20 s
		var shake_x: float = 0.0
		if is_crit and elapsed < 0.20:
			var decay: float = 1.0 - (elapsed / 0.20)
			shake_x = sin(elapsed * 90.0) * 5.0 * decay

		f["label"].modulate = Color(draw_col.r, draw_col.g, draw_col.b, alpha)
		f["label"].position = f["pos"] + Vector2(shake_x - 30.0, 0.0)

		i -= 1

# Sprite do personagem jogador
var _player_char: Node2D       = null
var _player_rig:  CharacterRig = null
var _player_anim: AnimationPlayer = null

const _ATTACK_ANIMS: Array = ["Ataque_Normal_1", "Ataque_Normal_2", "Ataque_Normal_3"]
const _CRIT_ANIMS:   Array = ["Ataque_Critico_1", "Ataque_Critico_2"]
const _DMG_ANIMS:    Array = ["Tomar_Dano_1", "Tomar_Dano_2"]

# Alvo selecionado pelo jogador
var selected_target: Battler = null

# ==========================================
# LOG DE BATALHA
# ==========================================
var _target_blocked_msg: String = ""
var _target_blocked_timer: float = 0.0
const TARGET_BLOCKED_DURATION: float = 1.2
var _label_target: Label = null

# Fases de animação do CENTER
# 0 = NORMAL  1 = ADVANCING  2 = RETREATING
var anim_phase: int   = 0
var anim_timer: float = 0.0
const ADVANCE_DURATION: float = 0.4
const RETREAT_DURATION: float = 0.3
var anim_entries: Array  = []   # [{battler, from, to}]
var pending_damage: Array = []  # [{attacker, targets}]
var center_acting: Array  = []  # todos que foram ao CENTER neste round

# Resultado entre batalhas
var showing_result: bool     = false
var result_timer: float      = 0.0
const RESULT_DURATION: float = 10.0

# XP, Den e drops acumulados neste sublevel
var xp_sublevel: int         = 0
var den_sublevel: int        = 0
var drops_sublevel: Array    = []

# ==========================================
# INICIALIZAÇÃO
# ==========================================
func _ready():
	_init_floater_layer()
	_compute_zone_positions()
	_load_icons()
	_setup_battlers()
	_init_visual_positions()
	_connect_buttons()
	result_overlay.hide()
	defeat_overlay.hide()
	btn_revive.hide()

	_label_target = Label.new()
	_label_target.name = "LabelTarget"
	_label_target.position = Vector2(8, 326)
	_label_target.add_theme_font_size_override("font_size", 12)
	_label_target.modulate = Color(1.0, 0.95, 0.5)
	$CanvasLayer/UI.add_child(_label_target)

	_label_no_skills = Label.new()
	_label_no_skills.name = "LabelNoSkills"
	_label_no_skills.text = "Não há habilidades selecionáveis"
	_label_no_skills.add_theme_font_size_override("font_size", 11)
	_label_no_skills.modulate = Color(1.0, 0.6, 0.3)
	_label_no_skills.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label_no_skills.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_label_no_skills.position = Vector2(0, -32)
	_label_no_skills.hide()
	$CanvasLayer/UI.add_child(_label_no_skills)

	_spawn_player_char()

	# Câmera centrada no viewport (UI em CanvasLayer não é afetada)
	_camera = Camera2D.new()
	_camera.position = get_viewport_rect().size / 2.0
	add_child(_camera)

	# Restaura último item selecionado (se ainda estiver no inventário)
	if GameData.last_item_id != "" and GameData.inventory.has(GameData.last_item_id):
		_selected_item_id = GameData.last_item_id

	_update_ui()
	_start_bob(btn_attack)

func _init_visual_positions() -> void:
	for b in all_battlers:
		b.visual_pos = zone_positions.get(b.zone, Vector2.ZERO)

func _log(_text: String) -> void:
	pass

func _load_icons() -> void:
	_icon_atk_n = load("res://Sprites/Icons/Battle_ATKFRAME_0.png")
	_icon_atk_s = load("res://Sprites/Icons/Battle_ATKFRAME_1.png")
	_icon_mag_n  = load("res://Sprites/Icons/Battle_MAGFRAME_0.png")
	_icon_mag_s  = load("res://Sprites/Icons/Battle_MAGFRAME_1.png")
	_icon_mag1_n = load("res://Sprites/Icons/Battle_MAGFRAME_00.png")
	_icon_mag1_s = load("res://Sprites/Icons/Battle_MAGFRAME_11.png")
	_icon_ite_n = load("res://Sprites/Icons/Battle_ITEFRAME_0.png")
	_icon_ite_s = load("res://Sprites/Icons/Battle_ITEFRAME_1.png")
	_icon_rev_n = load("res://Sprites/Icons/Battle_REVFRAME_0.png")
	_icon_rev_s = load("res://Sprites/Icons/Battle_REVFRAME_1.png")
	_icon_dod   = load("res://Sprites/Icons/Battle_DODMODE.png")
	_icon_def   = load("res://Sprites/Icons/Battle_DEFMODE.png")

	# Ícone inicial estático para magic/item (sem estado selecionado ainda)
	btn_magic1.icon = _icon_mag1_n
	btn_magic2.icon = _icon_mag_n
	btn_item.icon   = _icon_ite_n

func _setup_battlers():
	# ── Jogador — stats do GameData ──────────────────────────
	player               = Battler.new()
	player.char_name     = GameData.char_name
	player.team          = Battler.Team.ALLY
	player.nivel         = GameData.nivel_jogador
	player.forca         = GameData.forca_jogador
	player.destreza      = GameData.destreza_jogador
	player.inteligencia  = GameData.inteligencia_jogador
	player.agilidade     = GameData.agilidade_jogador
	player.constituicao  = GameData.constituicao_jogador
	player.hp_base       = 50
	player.mp_base       = 10
	player.vel_base      = 0.15
	player.weapon_range  = "short"

	# Arma equipada (ARMA_DIR); desarmado = 5
	var weapon_id = GameData.equipped.get("ARMA_DIR", "")
	if weapon_id != "":
		player.weapon_damage = ItemDatabase.get_item(weapon_id).get("ataque", 5)
	else:
		player.weapon_damage = 5

	player.init_stats()

	# Bônus de equipamento aplicados após init_stats
	var equip        = GameData.stats_equipamento()
	player.def_fis  += equip["defesa"]
	player.attack   += equip["ataque"]
	var hand_def     = equip["defesa_mao"]
	player.ebloq     = int(hand_def * (1.0 + GameData.forca_jogador / 100.0))

	# HP/MP persistente entre batalhas
	if GameData.hp_atual_jogador > 0:
		player.hp = mini(GameData.hp_atual_jogador, player.max_hp)
	if GameData.mp_atual_jogador > 0:
		player.mp = mini(GameData.mp_atual_jogador, player.max_mp)

	# Bônus de proficiência com a arma equipada
	var prof_weapon_id = GameData.equipped.get("ARMA_DIR", "")
	var prof_class     = ItemDatabase.get_weapon_class(prof_weapon_id)
	if prof_class != "":
		player.attack += GameData.get_weapon_proficiency_bonus(prof_class)

	player.zone          = Battler.ZoneID.ALLY_BACK
	player.reaction_mode = Battler.ReactionMode.DODGE

	# ── Membros do esquadrão ──────────────────────────────────
	var squad_ally = []
	var formation: Dictionary = GameData.squad.get("formation", {})

	var leader_id = GameData.squad.get("leader_id", "")
	if leader_id != "":
		var b = _create_battler_from_member(GameData.get_member(leader_id))
		if b != null:
			# Líder começa em ALLY_BACK por padrão
			b.zone = Battler.ZoneID.ALLY_BACK
			squad_ally.append(b)

	for mid in formation.keys():
		if mid == leader_id:
			continue  # líder já adicionado
		var b = _create_battler_from_member(GameData.get_member(mid))
		if b != null:
			b.zone = _zone_string_to_id(formation[mid])
			squad_ally.append(b)


	# Inimigos sorteados pelo banco de dados
	var spawned = EnemyDatabase.spawn_enemies(GameData.current_floor, GameData.current_sublevel)
	for e in spawned:
		e.reaction_mode = Battler.ReactionMode.DEFENSE if e.postura > 0 else Battler.ReactionMode.DODGE

	if GameData.squad.get("player_joins", true):
		all_battlers = [player] + squad_ally + spawned
	else:
		all_battlers = squad_ally + spawned
	_rebuild_zone_occupants()
	print("Batalha %d-%d: %d aliado(s), %d inimigo(s)" % [
		GameData.current_floor, GameData.current_sublevel,
		squad_ally.size(), spawned.size()
	])

func _create_battler_from_member(mdata: Dictionary) -> Battler:
	if mdata.is_empty():
		return null
	var b             = Battler.new()
	b.member_id       = mdata.get("id", "")
	b.char_name       = mdata.get("nome", "?")
	b.team            = Battler.Team.ALLY
	b.nivel           = mdata.get("nivel", 1)
	b.forca           = mdata.get("forca", 5)
	b.destreza        = mdata.get("destreza", 5)
	b.inteligencia    = mdata.get("inteligencia", 5)
	b.agilidade       = mdata.get("agilidade", 5)
	b.constituicao    = mdata.get("constituicao", 5)
	b.hp_base         = mdata.get("hp_base", 30)
	b.mp_base         = mdata.get("mp_base", 10)
	b.vel_base        = mdata.get("vel_base", 0.15)
	b.weapon_range    = mdata.get("weapon_range", "short")

	var weapon_id = mdata.get("equipped", {}).get("ARMA_DIR", "")
	b.weapon_damage = ItemDatabase.get_item(weapon_id).get("ataque", 5) if weapon_id != "" else 5
	b.init_stats()

	# Bônus de equipamento
	var equip    = GameData.stats_equipamento_membro(b.member_id)
	b.def_fis   += equip["defesa"]
	b.attack    += equip["ataque"]
	b.ebloq      = int(equip["defesa_mao"] * (1.0 + b.forca / 100.0))

	# HP persistente entre batalhas
	var hp_salvo = mdata.get("hp_atual", -1)
	if hp_salvo > 0:
		b.hp = mini(hp_salvo, b.max_hp)

	# Personalidade
	var pers   = mdata.get("personalidade", {})
	b.arraigo  = pers.get("arraigo", 0)
	b.postura  = pers.get("postura", 0)
	b.mira     = pers.get("mira",    0)
	b.coesao   = pers.get("coesao",  0)
	b.tatica   = pers.get("tatica",  0)
	b.reaction_mode = Battler.ReactionMode.DEFENSE if b.postura > 0 else Battler.ReactionMode.DODGE

	return b

func _save_member_hp() -> void:
	# Persiste HP/MP do jogador
	if player:
		GameData.hp_atual_jogador = player.hp
		GameData.mp_atual_jogador = player.mp
	for b in all_battlers:
		if b.member_id == "":
			continue
		var mdata = GameData.get_member(b.member_id)
		if not mdata.is_empty():
			mdata["hp_atual"] = b.hp

func _play_player_anim(anim_name: String) -> void:
	if _player_anim:
		_player_anim.play(anim_name)

func _on_player_anim_finished(anim_name: String) -> void:
	if anim_name != "Idle_Batalha" and anim_name != "Idle_Normal" \
			and anim_name != "Idle_01" and _player_anim:
		_player_anim.play("Idle_Batalha")

func _add_hover(btn: Button) -> void:
	btn.mouse_entered.connect(func(): btn.modulate = Color(1.4, 1.4, 1.4))
	btn.mouse_exited.connect(func():  btn.modulate = Color.WHITE)

func _connect_buttons():
	for b in [btn_attack, btn_magic1, btn_magic2, btn_item, btn_revive, btn_modo]:
		_add_hover(b)
	btn_attack.pressed.connect(_on_attack_pressed)
	btn_magic1.button_down.connect(func(): _on_magic_down(0))
	btn_magic1.button_up.connect(func():   _on_magic_up(0))
	btn_magic2.button_down.connect(func(): _on_magic_down(1))
	btn_magic2.button_up.connect(func():   _on_magic_up(1))
	btn_item.button_down.connect(_on_item_down)
	btn_item.button_up.connect(_on_item_up)
	btn_move_up.pressed.connect(func():    _try_move(player, "up"))
	btn_move_down.pressed.connect(func():  _try_move(player, "down"))
	btn_move_left.pressed.connect(func():  _try_move(player, "left"))
	btn_move_right.pressed.connect(func(): _try_move(player, "right"))
	btn_tentar_novamente.pressed.connect(_on_tentar_novamente)
	btn_voltar_cidade.pressed.connect(_on_voltar_cidade)
	btn_revive.pressed.connect(_on_revive_pressed)
	btn_modo.pressed.connect(_on_modo_pressed)

# ==========================================
# SISTEMA DE STATUS
# ==========================================
func _apply_status(target: Battler, status_id: String, stacks: int, rounds: int) -> void:
	var sdata = StatusDatabase.get_status(status_id)
	if sdata.is_empty():
		return
	for entry in target.active_statuses:
		if entry["id"] == status_id:
			entry["stacks"]     = mini(entry["stacks"] + stacks, sdata["max_stacks"])
			entry["rounds_left"] = maxi(entry["rounds_left"], rounds)
			_recalc_status_bonuses(target)
			return
	target.active_statuses.append({"id": status_id, "stacks": stacks, "rounds_left": rounds})
	_recalc_status_bonuses(target)
	var sn = StatusDatabase.get_status(status_id).get("nome", status_id)
	var sc = StatusDatabase.get_status(status_id).get("cor", Color.WHITE)
	_add_floater(zone_positions.get(target.zone, target.visual_pos), sn, sc)

func _recalc_status_bonuses(b: Battler) -> void:
	b.def_fis_bonus = 0
	b.speed_penalty = 0.0
	for entry in b.active_statuses:
		var sdata = StatusDatabase.get_status(entry["id"])
		match sdata.get("tipo", ""):
			"buff_def":
				b.def_fis_bonus += sdata.get("power_flat", 0) * entry["stacks"]
			"debuff_speed":
				b.speed_penalty += b.action_speed * sdata.get("power_ratio_speed", 0.0) * entry["stacks"]

# Processa os status ativos de um combatente no início de sua ação.
# Retorna true se o combatente está atordoado e deve pular esta ação.
func _tick_statuses(b: Battler) -> bool:
	var stunned = false
	var expired: Array = []
	for entry in b.active_statuses:
		var sdata = StatusDatabase.get_status(entry["id"])
		var bpos = zone_positions.get(b.zone, b.visual_pos)
		match sdata.get("tipo", ""):
			"dot":
				var dmg = maxi(1, int(b.max_hp * sdata["power_ratio"] * entry["stacks"]))
				b.hp = max(0, b.hp - dmg)
				_add_floater(bpos, "-%d  %s" % [dmg, sdata["nome"]], sdata.get("cor", Color.RED))
				if b.hp <= 0:
					_log("%s caiu por %s!" % [b.char_name, sdata["nome"]])
			"hot":
				var heal = maxi(1, int(b.max_hp * sdata["power_ratio"] * entry["stacks"]))
				b.hp = mini(b.max_hp, b.hp + heal)
				_add_floater(bpos, "+%d  %s" % [heal, sdata["nome"]], sdata.get("cor", Color.GREEN))
			"stun":
				stunned = true
				_add_floater(bpos, "ATORDOADO", sdata.get("cor", Color.YELLOW))
				_log("%s está atordoado!" % b.char_name)
		entry["rounds_left"] -= 1
		if entry["rounds_left"] <= 0:
			expired.append(entry)
	for e in expired:
		b.active_statuses.erase(e)
		print("  Status '%s' expirou em %s." % [StatusDatabase.get_status(e["id"]).get("nome", e["id"]), b.char_name])
	_recalc_status_bonuses(b)
	return stunned

# ==========================================
# SPRITE DO JOGADOR
# ==========================================
func _spawn_player_char() -> void:
	var scene = load("res://Scenes/Player_Character.tscn") as PackedScene
	_player_char = scene.instantiate()
	_player_rig  = _player_char.get_node("Body") as CharacterRig

	_player_char.position = player.visual_pos
	_player_char.scale    = Vector2(_get_perspective_scale(player.visual_pos.y),
								   _get_perspective_scale(player.visual_pos.y))
	_player_char.z_index  = int(player.visual_pos.y)
	add_child(_player_char)

	# apply_look só pode ser chamado após add_child (@onready dos sprites resolve na árvore)
	GameData.apply_look_to_rig(_player_rig)

	_player_anim = _player_char.get_node_or_null("AnimPlayer") as AnimationPlayer
	if _player_anim:
		_player_anim.play("Idle_Batalha")
		_player_anim.animation_finished.connect(_on_player_anim_finished)

# ==========================================
# PERSPECTIVA E CÂMERA
# ==========================================
func _get_perspective_scale(world_y: float) -> float:
	var vp_h := get_viewport_rect().size.y
	return lerp(PERSP_SCALE_TOP, PERSP_SCALE_BOTTOM, clampf(world_y / vp_h, 0.0, 1.0))

func _focus_camera(world_pos: Vector2) -> void:
	if _camera == null:
		return
	if _cam_tween:
		_cam_tween.kill()
	_cam_tween = create_tween().set_parallel(true)
	_cam_tween.tween_property(_camera, "zoom", CAM_ZOOM_FOCUS, CAM_ZOOM_SPEED) \
		.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	_cam_tween.tween_property(_camera, "position", world_pos, CAM_ZOOM_SPEED) \
		.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)

func _reset_camera() -> void:
	if _camera == null:
		return
	if _cam_tween:
		_cam_tween.kill()
	_cam_tween = create_tween().set_parallel(true)
	_cam_tween.tween_property(_camera, "zoom", Vector2(1.0, 1.0), CAM_ZOOM_SPEED) \
		.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	_cam_tween.tween_property(_camera, "position", get_viewport_rect().size / 2.0, CAM_ZOOM_SPEED) \
		.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)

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

	if anim_phase != 0:
		_update_anim(delta)
		if _player_char != null and player != null:
			_player_char.position = player.visual_pos
			var ps := _get_perspective_scale(player.visual_pos.y)
			_player_char.scale = Vector2(ps, ps)
			_player_char.z_index = int(player.visual_pos.y)
		_update_floaters(delta)
		queue_redraw()
		return

	if _magic_hold_slot >= 0:
		_magic_hold_timer += delta
		if _magic_hold_timer >= MAGIC_HOLD_THRESHOLD:
			_open_magic_picker(_magic_hold_slot)
			_magic_hold_slot  = -1
			_magic_hold_timer = 0.0

	if _item_hold_active:
		_item_hold_timer += delta
		if _item_hold_timer >= MAGIC_HOLD_THRESHOLD:
			_item_hold_active = false
			_item_hold_timer  = 0.0
			_open_item_picker()

	if _target_blocked_timer > 0.0:
		_target_blocked_timer -= delta
		if _target_blocked_timer <= 0.0:
			_target_blocked_msg = ""

	_update_visual_idle(delta)
	_update_action_bars(delta)
	_update_ui()
	if _player_char != null and player != null:
		_player_char.position = player.visual_pos
		var ps := _get_perspective_scale(player.visual_pos.y)
		_player_char.scale = Vector2(ps, ps)
		_player_char.z_index = int(player.visual_pos.y)
	_update_floaters(delta)
	_update_zone_visuals(delta)
	queue_redraw()

func _is_target_selection_active() -> bool:
	if battle_over or anim_phase != 0:
		return false
	if selected_action == "attack":
		return true
	if selected_action in ["magic1", "magic2"]:
		var slot  = 0 if selected_action == "magic1" else 1
		var sid   = GameData.player_skills["magic_slots"][slot]
		var sdata = SkillDatabase.get_skill(sid)
		return sdata.get("target", "") == "enemy_zone"
	return false

func _try_select_target(tap_pos: Vector2) -> void:
	var valid_zones = _get_attackable_zones(player)
	for b in all_battlers:
		if b.team != Battler.Team.ENEMY or b.hp <= 0:
			continue
		var occ = zone_occupants.get(b.zone, [])
		var idx = occ.find(b)
		var off = Vector2((idx - (occ.size() - 1) / 2.0) * (BATTLER_SIZE.x + 4), 0)
		var pos = b.visual_pos + off
		var bsize_hit = BATTLER_SIZE * _get_perspective_scale(pos.y)
		if Rect2(pos - bsize_hit / 2.0, bsize_hit).has_point(tap_pos):
			if valid_zones.has(b.zone):
				selected_target = b
			else:
				_target_blocked_msg   = "%s está protegido!" % b.char_name
				_target_blocked_timer = TARGET_BLOCKED_DURATION
			return

func _input(event: InputEvent):
	if showing_result and event.is_pressed():
		_dismiss_result()
		return
	if _is_target_selection_active() \
			and event is InputEventMouseButton \
			and event.button_index == MOUSE_BUTTON_LEFT \
			and event.pressed:
		_try_select_target(event.position)

# ==========================================
# ANIMAÇÃO DE POSIÇÃO (CENTER → target → origin)
# ==========================================
func _update_visual_idle(delta: float) -> void:
	var center_pos = zone_positions.get(Battler.ZoneID.CENTER, Vector2.ZERO)
	for b in all_battlers:
		var target: Vector2 = center_pos if b.is_acting \
							  else zone_positions.get(b.zone, b.visual_pos)
		# move_toward garante chegada linear; 1000px/s cobre qualquer zona em ≤0.5s
		b.visual_pos = b.visual_pos.move_toward(target, 1000.0 * delta)

func _update_anim(delta: float) -> void:
	anim_timer += delta
	var duration: float = ADVANCE_DURATION if anim_phase == 1 else RETREAT_DURATION
	var t: float = clampf(anim_timer / duration, 0.0, 1.0)

	for entry in anim_entries:
		(entry["battler"] as Battler).visual_pos = \
			(entry["from"] as Vector2).lerp(entry["to"], t)

	if t >= 1.0:
		if anim_phase == 1:  # ADVANCING concluído → aplica dano → RETREATING
			for dmg in pending_damage:
				for tgt in dmg["targets"]:
					_apply_damage(dmg["attacker"], tgt)
			pending_damage.clear()
			_start_retreat()
		else:                # RETREATING concluído → normaliza
			for b in all_battlers:
				b.bar_frozen = false
			anim_phase = 0
			anim_entries.clear()
			center_acting.clear()
			_check_battle_end()

func _start_retreat() -> void:
	_reset_camera()
	anim_entries.clear()
	for b in center_acting:
		anim_entries.append({
			"battler": b,
			"from":    b.visual_pos,
			"to":      zone_positions.get(b.zone, b.visual_pos)
		})
	anim_phase = 2
	anim_timer = 0.0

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
				b.action_bar += maxf(0.001, b.action_speed - b.speed_penalty) * delta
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
			b.action_bar += maxf(0.001, b.action_speed - b.speed_penalty) * delta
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
	var player_chosen = selected_target
	selected_target   = null

	for b in all_battlers:
		if not b.is_acting:
			b.bar_frozen = true

	var acting: Array = all_battlers.filter(func(b): return b.is_acting)

	# 0. Tick de status — remove atordoados da lista de ação
	var stunned_set: Array = []
	for b in acting:
		if _tick_statuses(b):
			stunned_set.append(b)
	for b in stunned_set:
		acting.erase(b)
		b.action_bar = 0.0

	center_acting = acting.duplicate()

	# 1. Pontos de movimento e reset de is_acting
	for b in acting:
		b.movement_points = min(b.movement_points + 1, 1)
		b.is_acting = false

	# 2. IA de movimento
	for b in acting:
		if b == player:
			continue
		_run_ai_movement(b)

	_rebuild_zone_occupants()

	# 3. Revive
	var revivers: Array = []
	for b in acting:
		if b == player or b.team == Battler.Team.ENEMY:
			continue
		var dead_ally = _find_dead_ally_in_zone(b.zone, b)
		if dead_ally != null:
			_revive(b, dead_ally)
			revivers.append(b)

	# 4. Montar lista de atacantes com seus alvos
	var attackers: Array = []  # [{battler, target_zone, targets}]
	for b in acting:
		if revivers.has(b):
			continue

		# Jogador com magia selecionada → executa magia no CENTER
		if b == player and selected_action in ["magic1", "magic2"]:
			var slot = 0 if selected_action == "magic1" else 1
			b.action_bar = 0.0
			_execute_magic(slot)
			continue

		# Jogador com item selecionado → usa o item instantaneamente
		if b == player and selected_action == "item" and _selected_item_id != "":
			b.action_bar = 0.0
			_execute_item(_selected_item_id)
			_selected_item_id = ""
			continue

		# Inimigo com skills — decide se usa uma antes de atacar
		if b.team == Battler.Team.ENEMY and not b.enemy_skills.is_empty() and b.mp > 0:
			var used_skill = false
			b.enemy_skills.shuffle()
			for eskill in b.enemy_skills:
				if b.mp < eskill["mp_cost"]:
					continue
				if randf() >= eskill["use_chance"]:
					continue
				b.mp -= eskill["mp_cost"]
				b.action_bar = 0.0
				var etargets = _get_enemy_skill_targets(b, eskill["target"])
				for t in etargets:
					_apply_status(t, eskill["status_id"], 1, eskill["rounds"])
				used_skill = true
				break
			if used_skill:
				continue

		var zones = _get_attackable_zones(b)
		if zones.is_empty():
			b.is_waiting = true
			b.wait_timer = Battler.WAIT_DURATION
			b.action_bar = 0.0
			continue
		var tz: int
		if b != player:
			tz = _get_ai_target_zone(b, zones)
		elif player_chosen != null and player_chosen.hp > 0 and zones.has(player_chosen.zone):
			tz = player_chosen.zone
		else:
			tz = zones[0]
		var tgts = zone_occupants.get(tz, []).filter(func(t): return t.hp > 0)
		b.action_bar = 0.0
		if not tgts.is_empty():
			attackers.append({"battler": b, "target_zone": tz, "targets": tgts})

	# Congela todos durante a animação
	for b in all_battlers:
		b.bar_frozen = true

	# Ninguém para atacar → só retira do CENTER
	if attackers.is_empty():
		_start_retreat()
		return

	# 5. Clash (aliados e inimigos ambos atacam) → se encontram no CENTER
	var has_ally  = attackers.any(func(e): return e["battler"].team == Battler.Team.ALLY)
	var has_enemy = attackers.any(func(e): return e["battler"].team == Battler.Team.ENEMY)

	# Dispara animação de ataque do jogador se ele está atacando
	var player_is_attacking = attackers.any(func(e): return e["battler"] == player)
	if player_is_attacking:
		_play_player_anim(_ATTACK_ANIMS[randi() % _ATTACK_ANIMS.size()])
		_focus_camera(player.visual_pos)

	if has_ally and has_enemy:
		for entry in attackers:
			for tgt in entry["targets"]:
				_apply_damage(entry["battler"], tgt)
		_start_retreat()
	else:
		anim_entries.clear()
		pending_damage.clear()
		var center_pos = zone_positions.get(Battler.ZoneID.CENTER, Vector2.ZERO)
		for entry in attackers:
			var b = entry["battler"]
			anim_entries.append({
				"battler": b,
				"from":    center_pos,
				"to":      zone_positions.get(entry["target_zone"], center_pos)
			})
			pending_damage.append({"attacker": b, "targets": entry["targets"]})
		anim_phase = 1  # ADVANCING
		anim_timer = 0.0

func _apply_damage(attacker: Battler, target: Battler):
	# Dano base (passivo — sempre aplicado se o ataque acertar)
	var effective_def = target.def_fis + target.def_fis_bonus
	var base_dmg = maxi(1, attacker.attack - effective_def)

	# Crítico
	var is_crit = randf() < attacker.crit_chance
	if is_crit:
		base_dmg = int(base_dmg * 2.0)

	# REAC: chance de ativar desvio ou defesa
	# Fórmula: REAC_defensor / DES_atacante (cap 90%)
	var des_atk = maxi(1, attacker.destreza)
	var reac_ratio = clampf(target.reac / float(des_atk), 0.0, 0.45)
	var reaction_triggered = randf() < reac_ratio

	var final_dmg  = base_dmg
	var react_text = ""

	if reaction_triggered:
		match target.reaction_mode:
			Battler.ReactionMode.DODGE:
				final_dmg  = 0
				react_text = " [DESVIOU]"
			Battler.ReactionMode.DEFENSE:
				final_dmg  = maxi(0, base_dmg - target.ebloq)
				react_text = " [BLOQUEOU -%d]" % target.ebloq

	target.hp = max(0, target.hp - final_dmg)

	# Animações de reação do jogador
	if target == player:
		if reaction_triggered and target.reaction_mode == Battler.ReactionMode.DODGE:
			_play_player_anim("Esquiva")
		elif reaction_triggered and target.reaction_mode == Battler.ReactionMode.DEFENSE:
			_play_player_anim("Defesa")
		elif is_crit:
			_play_player_anim("Tomar_Dano_Critico")
		else:
			_play_player_anim(_DMG_ANIMS[randi() % _DMG_ANIMS.size()])
	elif attacker == player and is_crit:
		# Jogador acertou um crítico — troca para animação crítica se ainda estiver atacando
		if _player_anim and _player_anim.is_playing():
			_play_player_anim(_CRIT_ANIMS[randi() % _CRIT_ANIMS.size()])

	var target_pos = zone_positions.get(target.zone, target.visual_pos)
	if reaction_triggered and target.reaction_mode == Battler.ReactionMode.DODGE:
		_add_floater(target_pos, "MISS", Color(0.7, 0.7, 0.7))
	elif reaction_triggered and target.reaction_mode == Battler.ReactionMode.DEFENSE:
		_add_floater(target_pos, "BLOCK  -%d" % final_dmg, Color(0.4, 0.8, 1.0))
	elif is_crit:
		_add_floater(target_pos, "-%d" % final_dmg, Color(1.0, 0.85, 0.2), true)
	else:
		_add_floater(target_pos, "-%d" % final_dmg, Color(1.0, 1.0, 1.0))

	var crit_text = " CRÍTICO" if is_crit else ""
	_log("%s→%s %d%s%s" % [attacker.char_name, target.char_name, final_dmg, crit_text, react_text])

	# Ganho de proficiência quando o jogador ataca com arma
	if attacker == player:
		var _wid = GameData.equipped.get("ARMA_DIR", "")
		var _wc  = ItemDatabase.get_weapon_class(_wid)
		if _wc != "":
			GameData.gain_weapon_proficiency_xp(_wc, 5)

	if target.hp <= 0 and target.team == Battler.Team.ENEMY:
		xp_sublevel  += target.xp_reward
		den_sublevel += target.den_reward
		_log("%s derrotado! +%dXP +%dDen" % [target.char_name, target.xp_reward, target.den_reward])
		_rolar_drops(target)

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

	if battler == player:
		var anim_mv = "Troca_Frente" if direction == "up" else "Troca_Tras"
		_play_player_anim(anim_mv)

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
		_reset_camera()
		_show_result()
		return
	var living_allies = all_battlers.filter(func(b): return b.team == Battler.Team.ALLY and b.hp > 0)
	if living_allies.is_empty():
		battle_over = true
		_reset_camera()
		_show_defeat()

# ==========================================
# RESULTADO E PROGRESSÃO DE ANDAR
# ==========================================
func _show_result():
	var total   = EnemyDatabase.get_battles_per_floor(GameData.current_floor)
	var done    = GameData.battles_won_on_floor + 1
	var is_last = done >= total

	# Aplica XP e Den
	var level_ups = GameData.ganhar_xp(xp_sublevel)
	var xp_next   = GameData.xp_proximo_nivel()
	GameData.den += den_sublevel

	var lines = ["— Batalha %d/%d concluída! —\n" % [done, total]]
	lines.append("+%d XP  (%d / %d)\n" % [xp_sublevel, GameData.xp_jogador, xp_next])
	lines.append("+%d Den  (total: %d Den)\n" % [den_sublevel, GameData.den])

	for lv in level_ups:
		lines.append("★ LEVEL UP! Nível %d! (+1 ponto livre)\n" % lv)
		_log("★ LEVEL UP! Nível %d!" % lv)
	if not level_ups.is_empty() and GameData.nivel_jogador % 5 == 0:
		lines.append("★ Bônus: +5 pontos livres!\n")

	# XP para membros sobreviventes que participaram da batalha
	for b in all_battlers:
		if b.team != Battler.Team.ALLY or b == player or b.member_id == "":
			continue
		if b.hp <= 0:
			continue  # mortos não ganham XP
		var mlvups = GameData.ganhar_xp_membro(b.member_id, xp_sublevel)
		var mdata  = GameData.get_member(b.member_id)
		for lv in mlvups:
			lines.append("★ %s LEVEL UP! Nível %d!\n" % [mdata.get("nome", "?"), lv])

	if not drops_sublevel.is_empty():
		var nomes = drops_sublevel.map(func(id): return ItemDatabase.get_item(id).get("nome", id))
		lines.append("Itens obtidos: %s\n" % ", ".join(nomes))

	if GameData.pontos_disponiveis > 0:
		lines.append("Pontos para distribuir: %d\n" % GameData.pontos_disponiveis)

	if is_last:
		lines.append("\nAndar %d completo!\n" % GameData.current_floor)
		for entry in _check_rank_ups():
			lines.append("⬆ RANK UP! %s → Rank %s!\n" % [entry["nome"], entry["novo_rank"]])
	else:
		lines.append("\nPróxima batalha: %d/%d" % [done + 1, total])

	label_result_text.text = "".join(lines)
	result_overlay.show()
	showing_result = true
	result_timer   = RESULT_DURATION

func _show_defeat():
	# Salva membros e marca jogador com 1 HP (precisa da Terma para recuperar)
	_save_member_hp()
	_injure_dead_members()
	GameData.hp_atual_jogador = 1
	GameData.save()
	var allies = all_battlers.filter(func(b): return b.team == Battler.Team.ALLY and b != player)
	var linhas = ["%s foi derrotado no andar %d!\n" % [GameData.char_name, GameData.current_floor]]
	for b in allies:
		linhas.append("%s: %d/%d HP\n" % [b.char_name, b.hp, b.max_hp])
	label_derrota.text        = "".join(linhas)
	btn_tentar_novamente.text = "Tentar Novamente"
	btn_voltar_cidade.text    = "Voltar à Cidade"
	defeat_overlay.show()

func _on_tentar_novamente():
	GameData.current_sublevel     = 1
	GameData.battles_won_on_floor = 0
	get_tree().change_scene_to_file("res://Scenes/Battle.tscn")

func _on_voltar_cidade():
	GameData.current_sublevel     = 1
	GameData.battles_won_on_floor = 0
	get_tree().change_scene_to_file("res://Scenes/CityMap.tscn")

func _dismiss_result():
	showing_result = false
	result_overlay.hide()

	var total = EnemyDatabase.get_battles_per_floor(GameData.current_floor)
	GameData.battles_won_on_floor += 1
	GameData.total_battles_won += 1

	if GameData.battles_won_on_floor >= total:
		_complete_floor()
	else:
		_start_next_sublevel()

func _start_next_sublevel():
	GameData.floor_progress[str(GameData.current_floor)] = GameData.battles_won_on_floor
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

	_save_member_hp()
	xp_sublevel    = 0
	den_sublevel   = 0
	drops_sublevel = []
	anim_phase     = 0
	anim_entries.clear()
	pending_damage.clear()
	center_acting.clear()
	selected_target       = null
	_target_blocked_msg   = ""
	_target_blocked_timer = 0.0
	# Tenta restaurar último item; limpa se não estiver mais no inventário
	if GameData.last_item_id != "" and GameData.inventory.has(GameData.last_item_id):
		_selected_item_id = GameData.last_item_id
	else:
		_selected_item_id = ""

	# Spawna novos inimigos
	var spawned = EnemyDatabase.spawn_enemies(GameData.current_floor, GameData.current_sublevel)
	all_battlers += spawned
	_rebuild_zone_occupants()
	for b in all_battlers:
		b.visual_pos = zone_positions.get(b.zone, Vector2.ZERO)

	battle_over        = false
	join_window_active = false
	print("Iniciando batalha %d/%d do andar %d" % [
		GameData.current_sublevel,
		EnemyDatabase.get_battles_per_floor(GameData.current_floor),
		GameData.current_floor
	])

func _injure_dead_members() -> void:
	for b in all_battlers:
		if b.team == Battler.Team.ALLY and b.member_id != "" and b.hp <= 0:
			GameData.injure_member(b.member_id, GameData.current_floor)

func _complete_floor():
	_save_member_hp()
	_injure_dead_members()
	var floor_str = str(GameData.current_floor)
	GameData.floors_cleared[floor_str] = true
	GameData.floor_progress.erase(floor_str)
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
	_toggle_action("attack")

func _slot_has_skills(slot: int) -> bool:
	var sid = GameData.player_skills["magic_slots"][slot]
	if sid == "" or sid == null:
		return false
	return not SkillDatabase.get_skill(sid).is_empty()

func _show_no_skills_msg() -> void:
	if _label_no_skills == null:
		return
	_label_no_skills.show()
	var t = create_tween()
	t.tween_interval(2.0)
	t.tween_callback(_label_no_skills.hide)

func _start_bob(btn: Button) -> void:
	if _btn_bob_tween:
		_btn_bob_tween.kill()
	_btn_bob_origin_y = btn.position.y
	_btn_bob_tween = create_tween().set_loops()
	_btn_bob_tween.tween_property(btn, "position:y", _btn_bob_origin_y - 5.0, 0.35) \
		.set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_SINE)
	_btn_bob_tween.tween_property(btn, "position:y", _btn_bob_origin_y, 0.35) \
		.set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_SINE)

func _stop_bob(btn: Button) -> void:
	if _btn_bob_tween:
		_btn_bob_tween.kill()
		_btn_bob_tween = null
	# snap back to rest position
	create_tween().tween_property(btn, "position:y", _btn_bob_origin_y, 0.12) \
		.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SINE)

func _get_action_btn(action: String) -> Button:
	match action:
		"attack":  return btn_attack
		"magic1":  return btn_magic1
		"magic2":  return btn_magic2
		"item":    return btn_item
	return null

func _set_selected_action(action: String) -> void:
	var old_btn = _get_action_btn(selected_action)
	if old_btn:
		_stop_bob(old_btn)
	selected_action = action
	if action != "":
		var new_btn = _get_action_btn(action)
		if new_btn:
			_start_bob(new_btn)
		_prev_selected_action = action
	_update_ui()

func _toggle_action(action: String) -> void:
	# Validate magic slots before accepting
	if action in ["magic1", "magic2"]:
		var slot = 0 if action == "magic1" else 1
		if not _slot_has_skills(slot):
			_show_no_skills_msg()
			return  # do not change selection

	var old_action = selected_action
	selected_action = "" if selected_action == action else action

	# Stop bob on previous button
	var old_btn = _get_action_btn(old_action)
	if old_btn:
		_stop_bob(old_btn)

	# Start bob on new selected button
	if selected_action != "":
		var new_btn = _get_action_btn(selected_action)
		if new_btn:
			_start_bob(new_btn)

	if selected_action != "":
		_prev_selected_action = selected_action
	_update_ui()

func _on_modo_pressed():
	player.reaction_mode = Battler.ReactionMode.DEFENSE \
		if player.reaction_mode == Battler.ReactionMode.DODGE \
		else Battler.ReactionMode.DODGE
	_update_ui()

func _on_revive_pressed():
	if not player.is_acting:
		return
	var dead_ally = _find_dead_ally_in_zone(player.zone, player)
	if dead_ally == null:
		return
	_revive(player, dead_ally)

func _rolar_drops(enemy: Battler) -> void:
	for drop in enemy.drops:
		if randf() <= drop["chance"]:
			var item_id = drop["item_id"]
			GameData.inventory.append(item_id)
			drops_sublevel.append(item_id)
			var nome = ItemDatabase.get_item(item_id).get("nome", item_id)
			print("Drop: %s" % nome)

func _revive(reviver: Battler, target: Battler) -> void:
	var hp_revive = max(1, int(target.max_hp * 0.20))
	target.hp         = hp_revive
	target.action_bar = 0.0
	target.is_waiting = false
	reviver.action_bar = 0.0
	_log("%s reanimou %s! (%d HP)" % [reviver.char_name, target.char_name, target.hp])

func _find_dead_ally_in_zone(zone_id: int, excluding: Battler) -> Battler:
	for b in all_battlers:
		if b == excluding:
			continue
		if b.team == Battler.Team.ALLY and b.hp <= 0 and b.zone == zone_id:
			return b
	return null

# ==========================================
# SISTEMA DE ITENS
# ==========================================
func _on_item_down() -> void:
	_item_hold_active = true
	_item_hold_timer  = 0.0
	# Tap imediato: seleciona o modo item (usa o item pré-selecionado)
	_toggle_action("item")

func _on_item_up() -> void:
	if _item_hold_active and _item_hold_timer < MAGIC_HOLD_THRESHOLD:
		# Toque rápido: confirma a ação (a seleção já foi feita no down)
		_item_hold_active = false
		_item_hold_timer  = 0.0
	else:
		_item_hold_active = false

# ==========================================
# SISTEMA DE MAGIAS
# ==========================================
func _on_magic_down(slot: int) -> void:
	_magic_hold_slot  = slot
	_magic_hold_timer = 0.0
	_toggle_action("magic%d" % (slot + 1))

func _on_magic_up(slot: int) -> void:
	if _magic_hold_slot == slot and _magic_hold_timer < MAGIC_HOLD_THRESHOLD:
		# Toque rápido: usa a magia do slot
		_magic_hold_slot  = -1
		_magic_hold_timer = 0.0
		# A ação já foi selecionada pelo _toggle_action no down
		# O player precisa estar pronto para agir
	else:
		_magic_hold_slot = -1

func _open_magic_picker(slot: int) -> void:
	if _magic_picker != null:
		_magic_picker.queue_free()

	var skills = GameData.get_usable_skills()
	if skills.is_empty():
		return

	var canvas = $CanvasLayer
	var panel  = PanelContainer.new()
	panel.name = "MagicPicker"
	var vbox   = VBoxContainer.new()

	var lbl = Label.new()
	lbl.text = "Slot %d — escolha uma magia:" % (slot + 1)
	vbox.add_child(lbl)

	for sid in skills:
		var sdata = SkillDatabase.get_skill(sid)
		var btn   = Button.new()
		btn.text  = "%s  (MP %d)" % [sdata["nome"], sdata["mp_cost"]]
		btn.pressed.connect(func():
			GameData.player_skills["magic_slots"][slot] = sid
			_magic_picker.queue_free()
			_magic_picker = null
		)
		vbox.add_child(btn)

	var btn_fechar = Button.new()
	btn_fechar.text = "Cancelar"
	btn_fechar.pressed.connect(func():
		_magic_picker.queue_free()
		_magic_picker = null
	)
	vbox.add_child(btn_fechar)

	panel.add_child(vbox)
	panel.position = Vector2(20, 200)
	canvas.add_child(panel)
	_magic_picker = panel

func _open_item_picker() -> void:
	if battle_over or anim_phase != 0:
		return
	if _item_picker != null:
		_item_picker.queue_free()
		_item_picker = null

	# Ao abrir o picker, força o modo item independente de toggle anterior
	_set_selected_action("item")

	# Filtra consumíveis do inventário (sem duplicatas)
	var seen: Dictionary = {}
	var consumables: Array = []
	for item_id in GameData.inventory:
		if seen.has(item_id):
			continue
		if ItemDatabase.get_item(item_id).get("tipo", "") == "consumivel":
			seen[item_id] = true
			consumables.append(item_id)

	if consumables.is_empty():
		_label_target.text = "Nenhum item disponível."
		return

	var panel = PanelContainer.new()
	var vbox  = VBoxContainer.new()
	panel.add_child(vbox)

	for item_id in consumables:
		var item = ItemDatabase.get_item(item_id)
		var qtd  = GameData.inventory.filter(func(i): return i == item_id).size()
		var btn  = Button.new()
		btn.text = "%s%s" % [item.get("nome", item_id), ("  ×%d" % qtd) if qtd > 1 else ""]
		var iid  = item_id
		btn.pressed.connect(func():
			_selected_item_id    = iid
			GameData.last_item_id = iid   # persiste para a próxima batalha
			selected_action      = "item"
			_item_picker.queue_free()
			_item_picker = null
			_update_ui()
		)
		vbox.add_child(btn)

	var btn_cancel = Button.new()
	btn_cancel.text = "Cancelar"
	btn_cancel.pressed.connect(func():
		_item_picker.queue_free()
		_item_picker = null
	)
	vbox.add_child(btn_cancel)

	panel.position = Vector2(20, 180)
	$CanvasLayer/UI.add_child(panel)
	_item_picker = panel

func _execute_item(item_id: String) -> void:
	var item = ItemDatabase.get_item(item_id)
	if item.is_empty():
		return
	var efeito = item.get("efeito", {})
	if efeito.is_empty():
		return

	GameData.inventory.erase(item_id)
	GameData.last_item_id = item_id   # lembra o último item usado

	var target_type = efeito.get("target", "self")
	var targets: Array = _get_item_targets(target_type)

	match efeito["tipo"]:
		"heal_hp":
			var valor = efeito.get("valor", 20)
			for t in targets:
				var antes = t.hp
				t.hp = mini(t.max_hp, t.hp + valor)
				_add_floater(zone_positions.get(t.zone, t.visual_pos),
							 "+%d  HP" % (t.hp - antes), Color(0.2, 1.0, 0.5))
		"heal_mp":
			var valor = efeito.get("valor", 10)
			for t in targets:
				var antes = t.mp
				t.mp = mini(t.max_mp, t.mp + valor)
				_add_floater(zone_positions.get(t.zone, t.visual_pos),
							 "+%d  MP" % (t.mp - antes), Color(0.4, 0.7, 1.0))
		"apply_status":
			var status_id = efeito.get("status_id", "")
			var rounds    = efeito.get("status_rounds", 2)
			for t in targets:
				_apply_status(t, status_id, 1, rounds)
		"cleanse":
			for t in targets:
				t.active_statuses = t.active_statuses.filter(func(e):
					return StatusDatabase.get_status(e["id"]).get("tipo","") in ["dot","buff_def"])
				_recalc_status_bonuses(t)
				_log("Debuffs removidos de %s" % t.char_name)

	_log("%s usou %s" % [player.char_name, item.get("nome","?")])
	_set_selected_action("attack")

func _get_item_targets(target_type: String) -> Array:
	match target_type:
		"self":
			return [player]
		"ally_zone":
			return zone_occupants.get(player.zone, []).filter(
				func(t): return t.team == Battler.Team.ALLY and t.hp > 0)
		"all_allies":
			return all_battlers.filter(func(t): return t.team == Battler.Team.ALLY and t.hp > 0)
		"enemy_zone":
			var zones = _get_attackable_zones(player)
			if zones.is_empty():
				return []
			var z = selected_target.zone if (selected_target != null and \
				selected_target.hp > 0 and zones.has(selected_target.zone)) else zones[0]
			return zone_occupants.get(z, []).filter(func(t): return t.hp > 0)
	return [player]

# Alvos para skills de inimigos (perspectiva do inimigo: "ally" = aliados do inimigo)
func _get_enemy_skill_targets(caster: Battler, target_type: String) -> Array:
	match target_type:
		"ally_zone":
			# Atinge aliados do jogador na zona fronteira mais próxima do inimigo
			var enemy_zones = _get_attackable_zones(caster)
			if enemy_zones.is_empty():
				return all_battlers.filter(func(t): return t.team == Battler.Team.ALLY and t.hp > 0)
			var z = enemy_zones[0]
			return zone_occupants.get(z, []).filter(func(t): return t.team == Battler.Team.ALLY and t.hp > 0)
		"all_allies":
			return all_battlers.filter(func(t): return t.team == Battler.Team.ALLY and t.hp > 0)
		"self":
			return [caster]
	return all_battlers.filter(func(t): return t.team == Battler.Team.ALLY and t.hp > 0)

func _execute_magic(slot: int) -> bool:
	var sid   = GameData.player_skills["magic_slots"][slot]
	var sdata = SkillDatabase.get_skill(sid)
	if sdata.is_empty():
		return false
	if player.mp < sdata["mp_cost"]:
		print("MP insuficiente!")
		return false

	player.mp -= sdata["mp_cost"]
	player.action_bar = 0.0

	# Ganha XP na árvore (1 por uso)
	var tree_id = sdata.get("tree", "")
	if tree_id != "":
		GameData.ganhar_xp_skill(tree_id, 1)

	match sdata["type"]:
		"damage":
			_magic_damage(sdata)
		"heal":
			_magic_heal(sdata)
		"buff":
			_magic_status_apply(sdata)
		"debuff":
			_magic_status_apply(sdata)
		"status":
			_magic_status_apply(sdata)
		"revive":
			_magic_revive(sdata)

	_log("%s usou %s" % [player.char_name, sdata["nome"]])
	return true

func _magic_damage(sdata: Dictionary) -> void:
	var mag_attack = int(player.inteligencia * sdata["power"] * 2)
	var targets: Array = _get_magic_targets(sdata["target"])
	for t in targets:
		var dmg = maxi(1, mag_attack - t.def_fis / 2)
		t.hp = max(0, t.hp - dmg)
		_add_floater(zone_positions.get(t.zone, t.visual_pos),
					 "-%d  MAG" % dmg, Color(0.85, 0.4, 1.0))
		_log("%s -%d MAG (%s)" % [t.char_name, dmg, sdata.get("nome","?")])
		if t.hp <= 0 and t.team == Battler.Team.ENEMY:
			xp_sublevel  += t.xp_reward
			den_sublevel += t.den_reward
			_rolar_drops(t)

func _magic_heal(sdata: Dictionary) -> void:
	var heal_amount = int(player.inteligencia * sdata["power"] * 2)
	var targets: Array = _get_magic_targets(sdata["target"])
	for t in targets:
		var antes = t.hp
		t.hp = min(t.max_hp, t.hp + heal_amount)
		_add_floater(zone_positions.get(t.zone, t.visual_pos),
					 "+%d  HP" % (t.hp - antes), Color(0.2, 1.0, 0.5))
		_log("%s +%d HP (%s)" % [t.char_name, t.hp - antes, sdata.get("nome","?")])

func _magic_revive(sdata: Dictionary) -> void:
	var dead: Battler = null
	match sdata.get("target", "ally_zone"):
		"ally_zone":
			dead = _find_dead_ally_in_zone(player.zone, null)
		_:
			for b in all_battlers:
				if b.team == Battler.Team.ALLY and b.hp <= 0:
					dead = b
					break
	if dead == null:
		_log("Sem aliados caídos para reviver.")
		return
	var hp_revive      = max(1, int(dead.max_hp * sdata["power"]))
	dead.hp            = hp_revive
	dead.action_bar    = 0.0
	dead.is_waiting    = false
	_add_floater(zone_positions.get(dead.zone, dead.visual_pos),
				 "REVIVE +%d" % hp_revive, Color(1.0, 0.9, 0.3))
	_log("%s reviveu %s! (+%d HP)" % [player.char_name, dead.char_name, hp_revive])

func _magic_status_apply(sdata: Dictionary) -> void:
	var status_id = sdata.get("status_id", "")
	if status_id == "":
		print("  Skill '%s' sem status_id definido." % sdata.get("nome", "?"))
		return
	var rounds = sdata.get("status_rounds",
		StatusDatabase.get_status(status_id).get("default_rounds", 2))
	var targets = _get_magic_targets(sdata["target"])
	for t in targets:
		_apply_status(t, status_id, 1, rounds)
		_log("%s→%s: %s" % [player.char_name, t.char_name,
			StatusDatabase.get_status(status_id).get("nome", status_id)])

func _get_magic_targets(target_type: String) -> Array:
	match target_type:
		"enemy_zone":
			var zones = _get_attackable_zones(player)
			if zones.is_empty():
				return []
			var z: int
			if selected_target != null and selected_target.hp > 0 and zones.has(selected_target.zone):
				z = selected_target.zone
			else:
				z = zones[0]
			return zone_occupants.get(z, []).filter(func(t): return t.hp > 0)
		"all_enemies":
			return all_battlers.filter(func(t): return t.team == Battler.Team.ENEMY and t.hp > 0)
		"ally_zone":
			return zone_occupants.get(player.zone, []).filter(
				func(t): return t.team == Battler.Team.ALLY and t.hp > 0)
		"all_allies":
			return all_battlers.filter(func(t): return t.team == Battler.Team.ALLY and t.hp > 0)
		"self":
			return [player]
	return []

func _update_ui():
	var player_joins = GameData.squad.get("player_joins", true)

	if player_joins:
		label_player_hp.text  = "%s  HP: %d/%d" % [player.char_name, player.hp, player.max_hp]
		action_bar_ui.value   = player.action_bar * 100.0
		label_action_pts.text = "Ação: PRONTO" if player.is_acting else "Ação: —"
		label_zone.text       = "Zona: " + _zone_name(player.zone)
		label_move_pts.text   = "Mov: %d" % player.movement_points

		# HPBar
		hp_bar.max_value = player.max_hp
		hp_bar.value     = player.hp
		var hp_ratio = float(player.hp) / float(player.max_hp) if player.max_hp > 0 else 0.0
		if hp_ratio > 0.6:
			hp_bar.modulate = Color(0.2, 0.9, 0.3)
		elif hp_ratio > 0.25:
			hp_bar.modulate = Color(1.0, 0.85, 0.1)
		else:
			hp_bar.modulate = Color(0.95, 0.2, 0.2)

		# MPBar
		mp_bar.max_value = max(1, player.max_mp)
		mp_bar.value     = player.mp
		mp_bar.modulate  = Color(0.2, 0.5, 1.0)

		# Ícone BtnModo (sem texto, só ícone)
		btn_modo.text = ""
		btn_modo.icon = _icon_dod if player.reaction_mode == Battler.ReactionMode.DODGE else _icon_def

		# Ícones dos botões de ação — mudam ao selecionar, não ao resolver
		btn_attack.icon = _icon_atk_s if selected_action == "attack" else _icon_atk_n
		btn_attack.text = ""
		btn_magic1.icon = _icon_mag1_s if selected_action == "magic1" else _icon_mag1_n
		btn_magic2.icon = _icon_mag_s  if selected_action == "magic2" else _icon_mag_n
		btn_item.icon   = _icon_ite_s if selected_action == "item"   else _icon_ite_n

		var can_move = player.movement_points > 0
		btn_move_up.disabled    = not can_move
		btn_move_down.disabled  = not can_move
		btn_move_left.disabled  = not can_move
		btn_move_right.disabled = not can_move

		var dead_nearby = player.hp > 0 and _find_dead_ally_in_zone(player.zone, player) != null
		if dead_nearby:
			btn_revive.show()
			btn_revive.disabled = not player.is_acting
			btn_revive.icon     = _icon_rev_s if player.is_acting else _icon_rev_n
			btn_revive.text     = ""
		else:
			btn_revive.hide()
	else:
		label_player_hp.text  = "[Modo Idle]"
		action_bar_ui.value   = 0.0
		hp_bar.value          = 0.0
		mp_bar.value          = 0.0
		label_action_pts.text = ""
		label_zone.text       = ""
		label_move_pts.text   = ""
		btn_modo.hide()
		btn_revive.hide()
		btn_move_up.hide()
		btn_move_down.hide()
		btn_move_left.hide()
		btn_move_right.hide()
		btn_attack.hide()

	var enemies = all_battlers.filter(func(b): return b.team == Battler.Team.ENEMY and b.hp > 0)
	label_enemy_hp.text = "Inimigos vivos: %d" % enemies.size()

	if _label_target != null:
		if _target_blocked_msg != "":
			_label_target.text     = "⚠ %s" % _target_blocked_msg
			_label_target.modulate = Color(1.0, 0.4, 0.4)
		elif selected_action == "item" and _selected_item_id != "":
			var iname = ItemDatabase.get_item(_selected_item_id).get("nome", _selected_item_id)
			_label_target.text     = "Item: %s" % iname
			_label_target.modulate = Color(0.6, 1.0, 0.8)
		elif selected_target != null and selected_target.hp > 0:
			_label_target.text     = "→ %s  HP %d/%d" % [selected_target.char_name, selected_target.hp, selected_target.max_hp]
			_label_target.modulate = Color(1.0, 0.95, 0.5)
		elif _is_target_selection_active():
			_label_target.text     = "Toque em um inimigo para mirar"
			_label_target.modulate = Color(0.8, 0.8, 0.8)
		else:
			_label_target.text = ""

func _check_rank_ups() -> Array:
	var floor_rank  = GameData.get_floor_rank(GameData.current_floor)
	var rank_order  = GameData.RANK_ORDER
	var floor_idx   = rank_order.find(floor_rank)
	var promotions  = []

	for b in all_battlers:
		if b.team != Battler.Team.ALLY or b.hp <= 0:
			continue  # mortos não sobem de rank

		var current_rank: String
		var nome: String

		if b == player:
			current_rank = GameData.rank_jogador
			nome         = GameData.char_name
		elif b.member_id != "":
			var mdata    = GameData.get_member(b.member_id)
			if mdata.is_empty(): continue
			current_rank = mdata.get("rank", "F")
			nome         = mdata.get("nome", "?")
		else:
			continue

		var current_idx = rank_order.find(current_rank)
		# Sobe um rank se o andar for de rank superior ao atual
		if floor_idx > current_idx:
			var novo_rank = rank_order[current_idx + 1]
			if b == player:
				GameData.rank_jogador = novo_rank
			else:
				GameData.get_member(b.member_id)["rank"] = novo_rank
			promotions.append({"nome": nome, "novo_rank": novo_rank})

	return promotions

func _zone_string_to_id(zone_str: String) -> Battler.ZoneID:
	match zone_str:
		"ALLY_FRONT": return Battler.ZoneID.ALLY_FRONT
		"ALLY_LEFT":  return Battler.ZoneID.ALLY_LEFT
		"ALLY_RIGHT": return Battler.ZoneID.ALLY_RIGHT
		"ALLY_BACK":  return Battler.ZoneID.ALLY_BACK
	return Battler.ZoneID.ALLY_BACK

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
