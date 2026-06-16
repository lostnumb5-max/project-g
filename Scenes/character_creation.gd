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

# Controles Globais de Navegação
@onready var btn_next: Button = $CanvasLayer/UI/Navigation/BtnNext
@onready var btn_prev: Button = $CanvasLayer/UI/Navigation/BtnPrev

# Painéis de cada Etapa
@onready var panel_gender: Control = $CanvasLayer/UI/Panels/PanelGender
@onready var panel_skin: Control = $CanvasLayer/UI/Panels/PanelSkin
@onready var panel_face: Control = $CanvasLayer/UI/Panels/PanelFace
@onready var panel_hair: Control = $CanvasLayer/UI/Panels/PanelHair
@onready var panel_outfit: Control = $CanvasLayer/UI/Panels/PanelOutfit
@onready var panel_name: Control = $CanvasLayer/UI/Panels/PanelName

# --- Referências Internas dos Painéis ---
# Gênero
@onready var btn_male: Button = panel_gender.get_node("BtnMale")
@onready var btn_female: Button = panel_gender.get_node("BtnFemale")

# Pele (Usa setas simples)
@onready var btn_skin_left: Button = panel_skin.get_node("BtnSkinLeft")
@onready var btn_skin_right: Button = panel_skin.get_node("BtnSkinRight")

# Face (Categorias)
@onready var face_categories = panel_face.get_node("Categorias")
@onready var face_arrows = panel_face.get_node("SetasFrames")

# Hair (Setas Frame e Cor)
@onready var hair_arrows_frame = panel_hair.get_node("SetasFrames")
@onready var hair_arrows_color = panel_hair.get_node("SetasCor")

# Outfit (Três Botões)
@onready var btn_outfit_1: Button = panel_outfit.get_node("BtnOutfit1")
@onready var btn_outfit_2: Button = panel_outfit.get_node("BtnOutfit2")
@onready var btn_outfit_3: Button = panel_outfit.get_node("BtnOutfit3")

# Nome
@onready var name_input: LineEdit = panel_name.get_node("LineEditName")

# ==========================================
# VARIÁVEIS DE CONTROLE INTERNO
# ==========================================
var active_part: String = "" # Ex: "eyes", "hair", "skin"
var max_idx: int = 0
var max_color: int = 0
var chosen_outfit_idx: int = 1

# Roupas iniciais (IDs dos Resources de Equipamento)
# Diferentes baseado no gênero escolhido!
var starter_outfits = {
	"masculino": ["outfit_m_01", "outfit_m_02", "outfit_m_03"],
	"feminino": ["outfit_f_01", "outfit_f_02", "outfit_f_03"]
}

func _ready():
	_connect_signals()
	_update_wizard_ui()

func _connect_signals():
	# Navegação
	btn_next.pressed.connect(_on_next_pressed)
	btn_prev.pressed.connect(_on_prev_pressed)
	
	# Gênero
	btn_male.pressed.connect(func(): _set_gender("masculino"))
	btn_female.pressed.connect(func(): _set_gender("feminino"))
	
	# Pele
	btn_skin_left.pressed.connect(func(): _cycle_color("skin", -1))
	btn_skin_right.pressed.connect(func(): _cycle_color("skin", 1))
	
	# Face e Cabelo (Conecte seus botões de categoria aqui, ex: BtnOlhos)
	# ... (Mantenha as lógicas de botões de categorias do script anterior para selecionar active_part)
	
	# Roupas
	btn_outfit_1.pressed.connect(func(): _equip_starter(0))
	btn_outfit_2.pressed.connect(func(): _equip_starter(1))
	btn_outfit_3.pressed.connect(func(): _equip_starter(2))

# ==========================================
# LÓGICA DO WIZARD (MÁQUINA DE ESTADOS)
# ==========================================
func _update_wizard_ui():
	# Esconde todos os painéis primeiro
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
			btn_next.disabled = false # Habilitar apenas se escolheu
		Step.SKIN:
			panel_skin.show()
			active_part = "skin"
			max_color = character_rig.get_max_colors("skin")
			btn_next.text = "Confirmar Pele"
		Step.FACE:
			panel_face.show()
			# Foca a câmera no rosto
			# mover_camera(CAM_POS_FACE, CAM_ZOOM_FACE)
			btn_next.text = "Confirmar Rosto"
		Step.HAIR:
			panel_hair.show()
			active_part = "hair"
			btn_next.text = "Confirmar Cabelo"
		Step.OUTFIT:
			panel_outfit.show()
			# Foca a câmera no corpo inteiro
			# mover_camera(CAM_POS_BODY, CAM_ZOOM_BODY)
			btn_next.text = "Confirmar Roupa"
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
	if current_step > Step.GENDER:
		current_step -= 1
		_update_wizard_ui()

# ==========================================
# LÓGICA ESPECÍFICA DE CADA ETAPA
# ==========================================
func _set_gender(g: String):
	character_rig.set_gender(g)
	# Destaque visual no botão selecionado
	btn_male.modulate = Color.YELLOW if g == "masculino" else Color.WHITE
	btn_female.modulate = Color.YELLOW if g == "feminino" else Color.WHITE

func _cycle_color(part: String, direction: int):
	var current_idx = character_rig.current_look[part + "_color_idx"]
	var max_c = character_rig.get_max_colors(part)
	
	var new_idx = (current_idx + direction + max_c) % max_c
	character_rig.update_color(part, new_idx)

func _equip_starter(outfit_slot: int):
	chosen_outfit_idx = outfit_slot
	var outfit_id = starter_outfits[character_rig.current_gender][outfit_slot]
	
	# Usa a função equipar_item que você já tem no CharacterRig!
	# var res = load("res://itens/roupas/" + outfit_id + ".tres")
	# character_rig.equipar_item(res)
	print("Vestiu roupa: ", outfit_id)

func _finalize_character():
	var char_name = name_input.text.strip_edges()
	if char_name == "":
		print("Por favor, digite um nome!")
		return
		
	print("Personagem Criado! Nome: ", char_name)
	# Aqui você salva o 'current_look' do Rig, o 'current_gender' e o Nome no seu Save System.
	# E depois troca para a cena do Mapa (SagaMap)!
