extends Node2D

@onready var label_boas_vindas: Label = $CanvasLayer/UI/LabelBoasVindas
@onready var label_den:         Label = $CanvasLayer/UI/Den/LabelDen

# Sprite name → scene to load (empty string = "em breve")
const SPRITE_SCENES: Dictionary = {
	"11": "res://Scenes/TowerMap.tscn",
	"07": "res://Scenes/GuildScreen.tscn",
	"06": "res://Scenes/Terma.tscn",
	"05": "res://Scenes/ForjaScreen.tscn",
	"04": "res://Scenes/HospitalScreen.tscn",
}

const SPRITE_LABELS: Dictionary = {
	"11": "Torre",
	"07": "Guild",
	"06": "Terma",
	"05": "Forja",
	"04": "Hospital",
}

# Checked in descending z-order so foreground wins
const SPRITE_CHECK_ORDER: Array = ["04", "05", "06", "07", "11"]

var _shader_mats: Dictionary = {}   # sprite_name → ShaderMaterial
var _sprite_images: Dictionary = {} # sprite_name → Image (for pixel-perfect hit)
var _hovered: String = ""
var _tooltip: Label  = null

# ── Retractable side buttons ──────────────────────────────────────────────────
# right = true  → button slides left  to reveal (right edge of screen)
# right = false → button slides right to reveal (left  edge of screen)
const SIDE_INFOS: Array = [
	# Right side
	{"node": "Back_08", "scene": "res://Scenes/GrimoireScreen.tscn", "right": true},
	{"node": "Back_01", "scene": "res://Scenes/TowerMap.tscn",       "right": true},
	{"node": "Back_02", "scene": "res://Scenes/GuildScreen.tscn",    "right": true},
	{"node": "Back_03", "scene": "res://Scenes/CharacterScreen.tscn","right": true},
	# Left side (flip_h)
	{"node": "Back_06", "scene": "res://Scenes/HospitalScreen.tscn","right": false},
	{"node": "Back_05", "scene": "res://Scenes/ForjaScreen.tscn",   "right": false},
	{"node": "Back_04", "scene": "res://Scenes/Terma.tscn",         "right": false},
	{"node": "Back_07", "scene": "res://Scenes/Shop.tscn",          "right": false},
]

# Sprite dimensions: region 188 × 24 px × scale 2.05
const _SIDE_W: float = 188.0 * 2.05  # ≈ 385.4
const _SIDE_H: float = 24.0  * 2.05  # ≈ 49.2
const _VIEWPORT_W: float = 480.0

# Right buttons: hidden at x=399 (only tip visible), revealed at x=95 (full button on screen)
const _RIGHT_HIDDEN_X:   float = 399.0
const _RIGHT_REVEALED_X: float = 95.0

# Left buttons (flip_h): hidden at x=-306 (only tip visible at x=0..79), revealed at x=0
const _LEFT_HIDDEN_X:   float = -306.0
const _LEFT_REVEALED_X: float = 0.0

var _side_nodes:      Array = []  # Sprite2D or null, indexed by SIDE_INFOS
var _side_tweens:     Array = []  # Tween or null
var _side_expanded:   Array = []  # bool
var _side_mats:       Array = []  # ShaderMaterial or null

func _ready() -> void:
	GameData.load_game()
	label_boas_vindas.text = "Bem-vindo, %s!" % GameData.char_name
	label_den.text         = "%d Den" % GameData.den

	# Hide legacy buttons (replaced by sprite / side-menu interactions)
	for bname in ["BtnTorre","BtnGuild","BtnTreino","BtnLoja","BtnTerma","BtnGrimorios","BtnStatus"]:
		var b = get_node_or_null("CanvasLayer/UI/" + bname)
		if b:
			b.hide()

	# Load shader and attach to interactive city sprites; cache images for pixel check
	var shader: Shader = load("res://Sprites/Shaders/sprite_outline_hover.gdshader")
	for sname in SPRITE_CHECK_ORDER:
		var sp: Sprite2D = get_node_or_null("CanvasLayer/City/" + sname)
		if sp == null:
			continue
		var mat := ShaderMaterial.new()
		mat.shader = shader
		sp.material = mat
		_shader_mats[sname] = mat

		var img: Image = Image.load_from_file("res://Sprites/Map/City/" + sname + ".png")
		if img == null and sp.texture:
			img = sp.texture.get_image()
		if img:
			_sprite_images[sname] = img

	# Floating tooltip
	_tooltip = Label.new()
	_tooltip.add_theme_font_size_override("font_size", 13)
	_tooltip.modulate = Color.WHITE
	_tooltip.visible  = false
	$CanvasLayer/UI.add_child(_tooltip)

	# Retractable edge buttons
	_setup_side_buttons()

func _setup_side_buttons() -> void:
	var hover_shader: Shader = load("res://Sprites/Shaders/sprite_outline_hover.gdshader")
	var glow_shader:  Shader = load("res://Sprites/Shaders/panel_glow.gdshader")
	for i in SIDE_INFOS.size():
		var info   = SIDE_INFOS[i]
		var sp: Sprite2D = get_node_or_null("CanvasLayer/UI/" + info.node)
		_side_nodes.append(sp)
		_side_tweens.append(null)
		_side_expanded.append(false)

		if sp == null:
			_side_mats.append(null)
			continue

		# Snap to correct hidden position at startup
		sp.position.x = _RIGHT_HIDDEN_X if info.right else _LEFT_HIDDEN_X

		# Outline hover shader on the main Back_N strip
		var mat := ShaderMaterial.new()
		mat.shader = hover_shader
		sp.material = mat
		_side_mats.append(mat)

		# Subtle inner-glow shader on Icon2 (the panel background sprite)
		var icon2: Sprite2D = sp.get_node_or_null("Icon2")
		if icon2:
			var gmat := ShaderMaterial.new()
			gmat.shader = glow_shader
			icon2.material = gmat

# ──────────────────────────────────────────────────────────────────────────────
func _input(event: InputEvent) -> void:
	if event is InputEventMouse:
		var mpos: Vector2 = event.position

		# Side button hover
		_check_side_hover(mpos)

		# Side button click when revealed
		if event is InputEventMouseButton \
				and event.pressed \
				and event.button_index == MOUSE_BUTTON_LEFT:
			for i in _side_nodes.size():
				if not _side_expanded[i]:
					continue
				var sp = _side_nodes[i]
				if sp == null:
					continue
				if _side_rect(sp).has_point(mpos):
					get_tree().change_scene_to_file(SIDE_INFOS[i].scene)
					return

		# City sprite hover & click
		var hit: String = _sprite_at(mpos)

		if hit != _hovered:
			_set_hover(_hovered, false)
			_set_hover(hit, true)
			_hovered = hit

		if _tooltip:
			if hit != "":
				_tooltip.text     = SPRITE_LABELS.get(hit, "")
				_tooltip.position = mpos + Vector2(14, -22)
				_tooltip.visible  = true
			else:
				_tooltip.visible = false

		if event is InputEventMouseButton \
				and event.pressed \
				and event.button_index == MOUSE_BUTTON_LEFT \
				and hit != "":
			_navigate(hit)

	# Touch: one tap navigates directly
	elif event is InputEventScreenTouch and event.pressed:
		var tpos: Vector2 = event.position

		# Side buttons — tap anywhere in their current rect (tip or expanded)
		for i in _side_nodes.size():
			var sp = _side_nodes[i]
			if sp == null:
				continue
			if _side_rect(sp).has_point(tpos):
				get_tree().change_scene_to_file(SIDE_INFOS[i].scene)
				return

		# City sprites
		var hit := _sprite_at(tpos)
		if hit != "":
			_navigate(hit)

# Returns bounding rect of a side button sprite in screen space (its current position)
func _side_rect(sp: Sprite2D) -> Rect2:
	return Rect2(sp.position.x, sp.position.y, _SIDE_W, _SIDE_H)

func _check_side_hover(mpos: Vector2) -> void:
	for i in _side_nodes.size():
		var sp = _side_nodes[i]
		if sp == null:
			continue
		var in_area := _side_rect(sp).has_point(mpos)
		if in_area and not _side_expanded[i]:
			_expand_side(i)
		elif not in_area and _side_expanded[i]:
			_collapse_side(i)

func _expand_side(i: int) -> void:
	_side_expanded[i] = true
	var sp: Sprite2D = _side_nodes[i]
	if _side_tweens[i]:
		_side_tweens[i].kill()
	var target_x: float = _RIGHT_REVEALED_X if SIDE_INFOS[i].right else _LEFT_REVEALED_X
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(sp, "position:x",    target_x,               0.25)\
		.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tw.tween_property(sp, "self_modulate", Color(1.3, 1.3, 1.3),   0.15)
	_side_tweens[i] = tw
	if _side_mats[i]:
		_side_mats[i].set_shader_parameter("hover", 1.0)

func _collapse_side(i: int) -> void:
	_side_expanded[i] = false
	var sp: Sprite2D = _side_nodes[i]
	if _side_tweens[i]:
		_side_tweens[i].kill()
	var hidden_x: float = _RIGHT_HIDDEN_X if SIDE_INFOS[i].right else _LEFT_HIDDEN_X
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(sp, "position:x",    hidden_x,   0.2)\
		.set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_CUBIC)
	tw.tween_property(sp, "self_modulate", Color.WHITE, 0.2)
	_side_tweens[i] = tw
	if _side_mats[i]:
		_side_mats[i].set_shader_parameter("hover", 0.0)

func _set_hover(sname: String, on: bool) -> void:
	if sname == "":
		return
	var sp: Sprite2D = get_node_or_null("CanvasLayer/City/" + sname)
	if sp:
		sp.self_modulate = Color(1.35, 1.35, 1.35) if on else Color.WHITE
	if _shader_mats.has(sname):
		_shader_mats[sname].set_shader_parameter("hover", 1.0 if on else 0.0)

func _navigate(sname: String) -> void:
	var scene: String = SPRITE_SCENES.get(sname, "")
	if scene != "":
		get_tree().change_scene_to_file(scene)

# ──────────────────────────────────────────────────────────────────────────────
func _sprite_at(screen_pos: Vector2) -> String:
	var by_z := SPRITE_CHECK_ORDER.duplicate()
	by_z.sort_custom(func(a, b):
		var sa: Sprite2D = get_node_or_null("CanvasLayer/City/" + a)
		var sb: Sprite2D = get_node_or_null("CanvasLayer/City/" + b)
		var za: int = sa.z_index if sa else 0
		var zb: int = sb.z_index if sb else 0
		return za > zb
	)

	for sname in by_z:
		var sp: Sprite2D = get_node_or_null("CanvasLayer/City/" + sname)
		if sp == null or not sp.visible:
			continue

		var local: Vector2 = sp.get_global_transform().affine_inverse() * screen_pos
		var rect:  Rect2   = sp.get_rect()
		if not rect.has_point(local):
			continue

		if _sprite_images.has(sname):
			var img: Image = _sprite_images[sname]
			var uv: Vector2 = (local - rect.position) / rect.size
			var px: Vector2i = Vector2i(
				int(uv.x * img.get_width()),
				int(uv.y * img.get_height())
			)
			px = px.clamp(Vector2i.ZERO, Vector2i(img.get_width() - 1, img.get_height() - 1))
			if img.get_pixelv(px).a < 0.01:
				continue

		return sname

	return ""
