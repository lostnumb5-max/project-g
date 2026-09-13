extends Node2D

# ==========================================
# ESTADOS DA CRIAÇÃO (WIZARD)
# ==========================================
enum Step { GENDER, SKIN, FACE, HAIR, OUTFIT, NAME }
var current_step: int = Step.GENDER

# ==========================================
# REFERÊNCIAS AOS NÓS
# ==========================================
@onready var character_rig: CharacterRig = $CharacterRig/Body
@onready var camera: Camera2D = $Camera2D

# Navegação
@onready var btn_next: Button = $CanvasLayer/UI/Navigation/BtnNext
@onready var btn_prev: Button = $CanvasLayer/UI/Navigation/BtnPrev

# Painéis
@onready var panel_gender: Control  = $CanvasLayer/UI/Panels/PanelGender
@onready var panel_skin: Control    = $CanvasLayer/UI/Panels/PanelSkin
@onready var panel_face: Control    = $CanvasLayer/UI/Panels/PanelFace
@onready var panel_hair: Control    = $CanvasLayer/UI/Panels/PanelHair
@onready var panel_outfit: Control  = $CanvasLayer/UI/Panels/PanelOutfit
@onready var panel_name: Control    = $CanvasLayer/UI/Panels/PanelName

# Gênero
@onready var btn_male: Button   = $CanvasLayer/UI/Panels/PanelGender/BtnMale
@onready var btn_female: Button = $CanvasLayer/UI/Panels/PanelGender/BtnFemale

# Pele
@onready var btn_skin_left: Button  = $CanvasLayer/UI/Panels/PanelSkin/BtnSkinLeft
@onready var btn_skin_right: Button = $CanvasLayer/UI/Panels/PanelSkin/BtnSkinRight

# Rosto — categorias
@onready var btn_olhos: Button       = $CanvasLayer/UI/Panels/PanelFace/Categorias/BtnOlhos
@onready var btn_boca: Button        = $CanvasLayer/UI/Panels/PanelFace/Categorias/BtnBoca
@onready var btn_nariz: Button       = $CanvasLayer/UI/Panels/PanelFace/Categorias/BtnNariz
@onready var btn_sobrancelha: Button = $CanvasLayer/UI/Panels/PanelFace/Categorias/BtnSobrancelha
@onready var btn_cabeca: Button      = $CanvasLayer/UI/Panels/PanelFace/Categorias/BtnCabeca

# Rosto — setas de frame
@onready var face_left: Button  = $CanvasLayer/UI/Panels/PanelFace/SetasFrames/BtnLeft
@onready var face_right: Button = $CanvasLayer/UI/Panels/PanelFace/SetasFrames/BtnRight

# Cabelo — setas de frame e cor
@onready var hair_frame_left: Button  = $CanvasLayer/UI/Panels/PanelHair/SetasFrames/BtnLeft
@onready var hair_frame_right: Button = $CanvasLayer/UI/Panels/PanelHair/SetasFrames/BtnRight
@onready var hair_color_left: Button  = $CanvasLayer/UI/Panels/PanelHair/SetasCor/BtnLeft
@onready var hair_color_right: Button = $CanvasLayer/UI/Panels/PanelHair/SetasCor/BtnRight

# Roupa
@onready var btn_outfit_1: Button = $CanvasLayer/UI/Panels/PanelOutfit/BtnOutfit1
@onready var btn_outfit_2: Button = $CanvasLayer/UI/Panels/PanelOutfit/BtnOutfit2
@onready var btn_outfit_3: Button = $CanvasLayer/UI/Panels/PanelOutfit/BtnOutfit3

# Nome
@onready var name_input: LineEdit = $CanvasLayer/UI/Panels/PanelName/LineEditName

# ==========================================
# VARIÁVEIS DE CONTROLE
# ==========================================
var active_face_part: String = "eyes"
var chosen_outfit_idx: int = 0
var _cam_default_pos: Vector2

var starter_outfits = {
	"masculino": ["outfit_m_01", "outfit_m_02", "outfit_m_03"],
	"feminino":  ["outfit_f_01", "outfit_f_02", "outfit_f_03"]
}

# Botões de categoria do rosto — usados para destacar o selecionado
var _face_category_buttons: Dictionary = {}

# ==========================================
# INICIALIZAÇÃO
# ==========================================
func _ready():
	_cam_default_pos = camera.position
	_face_category_buttons = {
		"eyes":       btn_olhos,
		"mouth":      btn_boca,
		"nose":       btn_nariz,
		"eyebrows":   btn_sobrancelha,
		"head":       btn_cabeca,
	}
	_connect_signals()
	_update_wizard_ui()

func _connect_signals():
	btn_next.pressed.connect(_on_next_pressed)
	btn_prev.pressed.connect(_on_prev_pressed)

	# Gênero
	btn_male.pressed.connect(func(): _set_gender("masculino"))
	btn_female.pressed.connect(func(): _set_gender("feminino"))

	# Pele
	btn_skin_left.pressed.connect(func():  _cycle_color("skin", -1))
	btn_skin_right.pressed.connect(func(): _cycle_color("skin",  1))

	# Rosto — categorias
	btn_olhos.pressed.connect(func():       _set_face_part("eyes"))
	btn_boca.pressed.connect(func():        _set_face_part("mouth"))
	btn_nariz.pressed.connect(func():       _set_face_part("nose"))
	btn_sobrancelha.pressed.connect(func(): _set_face_part("eyebrows"))
	btn_cabeca.pressed.connect(func():      _set_face_part("head"))

	# Rosto — setas de frame
	face_left.pressed.connect(func():  _cycle_frame(active_face_part, -1))
	face_right.pressed.connect(func(): _cycle_frame(active_face_part,  1))

	# Cabelo
	hair_frame_left.pressed.connect(func():  _cycle_frame("hair", -1))
	hair_frame_right.pressed.connect(func(): _cycle_frame("hair",  1))
	hair_color_left.pressed.connect(func():  _cycle_color("hair", -1))
	hair_color_right.pressed.connect(func(): _cycle_color("hair",  1))

	# Roupa
	btn_outfit_1.pressed.connect(func(): _select_outfit(0))
	btn_outfit_2.pressed.connect(func(): _select_outfit(1))
	btn_outfit_3.pressed.connect(func(): _select_outfit(2))

# ==========================================
# WIZARD — NAVEGAÇÃO ENTRE ETAPAS
# ==========================================
func _update_wizard_ui():
	panel_gender.hide()
	panel_skin.hide()
	panel_face.hide()
	panel_hair.hide()
	panel_outfit.hide()
	panel_name.hide()

	btn_prev.visible = (current_step > Step.GENDER)

	match current_step:
		Step.GENDER:
			panel_gender.show()
			btn_next.text = "Confirmar Gênero"
		Step.SKIN:
			panel_skin.show()
			btn_next.text = "Confirmar Pele"
			_zoom_face(false)
		Step.FACE:
			panel_face.show()
			_set_face_part("eyes")
			btn_next.text = "Confirmar Rosto"
			_zoom_face(true)
		Step.HAIR:
			panel_hair.show()
			btn_next.text = "Confirmar Cabelo"
			_zoom_hair()
			# Sincroniza visual do cabelo ao entrar no painel
			character_rig.update_part("hair", character_rig.current_look.get("hair_frame", 0))
			character_rig.update_color("hair", character_rig.current_look.get("hair_color_idx", 0))
		Step.OUTFIT:
			panel_outfit.show()
			_select_outfit(0)
			btn_next.text = "Confirmar Roupa"
			_zoom_face(false)
		Step.NAME:
			panel_name.show()
			btn_next.text = "Criar Personagem!"

func _on_next_pressed():
	if current_step == Step.NAME:
		_finalize_character()
	else:
		current_step += 1
		_update_wizard_ui()

func _on_prev_pressed():
	current_step -= 1
	_update_wizard_ui()

# ==========================================
# LÓGICA DE CADA ETAPA
# ==========================================
func _set_gender(g: String):
	character_rig.set_gender(g)
	btn_male.modulate   = Color.YELLOW if g == "masculino" else Color.WHITE
	btn_female.modulate = Color.YELLOW if g == "feminino"  else Color.WHITE

func _cycle_color(part: String, direction: int):
	var current_idx: int = int(character_rig.current_look.get(part + "_color_idx", 0))
	var max_c: int = character_rig.get_max_colors(part)
	if max_c <= 1:
		return
	var new_idx: int = (current_idx + direction) % max_c
	if new_idx < 0:
		new_idx += max_c
	character_rig.update_color(part, new_idx)

func _set_face_part(part: String):
	active_face_part = part
	for p in _face_category_buttons:
		_face_category_buttons[p].modulate = Color.YELLOW if p == part else Color.WHITE

func _cycle_frame(part: String, direction: int):
	var key: String  = part + "_frame"
	var current_idx: int = int(character_rig.current_look.get(key, 0))
	var max_f: int = character_rig.get_max_frames(part)
	if max_f <= 1:
		return
	var new_idx: int = (current_idx + direction) % max_f
	if new_idx < 0:
		new_idx += max_f
	character_rig.update_part(part, new_idx)

func _select_outfit(slot: int):
	chosen_outfit_idx = slot
	btn_outfit_1.modulate = Color.YELLOW if slot == 0 else Color.WHITE
	btn_outfit_2.modulate = Color.YELLOW if slot == 1 else Color.WHITE
	btn_outfit_3.modulate = Color.YELLOW if slot == 2 else Color.WHITE
	var outfit_id = starter_outfits[character_rig.current_gender][slot]
	print("Roupa selecionada: ", outfit_id)

func _zoom_hair() -> void:
	if camera == null:
		return
	var char_pos: Vector2 = $CharacterRig.global_position
	var face_pos: Vector2 = char_pos + Vector2(-125, -400)
	var tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(camera, "position", face_pos, 0.30)
	tween.parallel().tween_property(camera, "zoom", Vector2(1.8, 1.8), 0.30)

func _zoom_face(zoom_in: bool) -> void:
	if camera == null:
		return
	var tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	if zoom_in:
		# O CharacterRig está em (224, 384) scale 5 — a cabeça fica ~150px acima
		var char_pos: Vector2 = $CharacterRig.global_position
		var face_pos: Vector2 = char_pos + Vector2(-75, -375)
		tween.tween_property(camera, "position", face_pos, 0.35)
		tween.parallel().tween_property(camera, "zoom", Vector2(2.5, 2.5), 0.35)
	else:
		tween.tween_property(camera, "position", _cam_default_pos, 0.25)
		tween.parallel().tween_property(camera, "zoom", Vector2(1.0, 1.0), 0.25)

func _finalize_character():
	var char_name = name_input.text.strip_edges()
	if char_name == "":
		print("Por favor, digite um nome!")
		return

	GameData.char_name = char_name
	GameData.gender    = character_rig.current_gender
	GameData.look      = character_rig.current_look.duplicate()
	GameData.outfit_id = starter_outfits[character_rig.current_gender][chosen_outfit_idx]
	GameData.save()
	get_tree().change_scene_to_file("res://Scenes/CityMap.tscn")
