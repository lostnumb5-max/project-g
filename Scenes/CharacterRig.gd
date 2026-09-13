extends Node2D
class_name CharacterRig

# ==========================================
# REFERÊNCIAS AOS NÓS DE SPRITE (CORPO BASE)
# ==========================================
@onready var head_sprite: Sprite2D = $Quadril/Barriga/Torso/Pescoco/Cabeca
@onready var torso_base: Sprite2D = $Quadril/Barriga/Torso
@onready var pescoco_base: Sprite2D = $Quadril/Barriga/Torso/Pescoco
@onready var quadril_base: Sprite2D = $Quadril
@onready var barriga_base: Sprite2D = $Quadril/Barriga

# Braços
@onready var ombro_l_base: Sprite2D = $Quadril/Barriga/Torso/Ombro_D
@onready var braco_l_base: Sprite2D = $Quadril/Barriga/Torso/Ombro_D/Braco_D
@onready var antebraco_l_base: Sprite2D = $Quadril/Barriga/Torso/Ombro_D/Braco_D/Antebraco_D
@onready var mao_l_base: Sprite2D = $Quadril/Barriga/Torso/Ombro_D/Braco_D/Antebraco_D/Mao_D
@onready var ombro_r_base: Sprite2D = $Quadril/Barriga/Torso/Ombro_E
@onready var braco_r_base: Sprite2D = $Quadril/Barriga/Torso/Ombro_E/Braco_E
@onready var antebraco_r_base: Sprite2D = $Quadril/Barriga/Torso/Ombro_E/Braco_E/Antebraco_E
@onready var mao_r_base: Sprite2D = $Quadril/Barriga/Torso/Ombro_E/Braco_E/Antebraco_E/Mao_E

# Pernas
@onready var leg_l_base: Sprite2D = $Quadril/Perna_D
@onready var leg2_l_base: Sprite2D = $Quadril/Perna_D/CanelaD
@onready var feet_l_base: Sprite2D = $Quadril/Perna_D/CanelaD/Pe_D
@onready var toe_l_base: Sprite2D = $Quadril/Perna_D/CanelaD/Pe_D/Dedos_D
@onready var leg_r_base: Sprite2D = $Quadril/Perna_E
@onready var leg2_r_base: Sprite2D = $Quadril/Perna_E/CanelaE
@onready var feet_r_base: Sprite2D = $Quadril/Perna_E/CanelaE/Pe_E
@onready var toe_r_base: Sprite2D = $Quadril/Perna_E/CanelaE/Pe_E/Dedos_E

# Cabelo
@onready var hair_front_sprite: Sprite2D = $Quadril/Barriga/Torso/Pescoco/Cabeca/CabeloF
@onready var hair_back_sprite: Sprite2D = $Quadril/Barriga/Torso/Pescoco/Cabeca/CabeloF/CabeloB

# Rosto
@onready var eyes_sprite: Sprite2D = $Quadril/Barriga/Torso/Pescoco/Cabeca/Olhos
@onready var eyes_back_sprite: Sprite2D = $Quadril/Barriga/Torso/Pescoco/Cabeca/OlhosB
@onready var pupil_sprite: Sprite2D = $Quadril/Barriga/Torso/Pescoco/Cabeca/Pupil
@onready var mouth_sprite: Sprite2D = $Quadril/Barriga/Torso/Pescoco/Cabeca/Boca
@onready var eyebrows_sprite: Sprite2D = $Quadril/Barriga/Torso/Pescoco/Cabeca/Sobrancelha
@onready var nose_sprite: Sprite2D = $Quadril/Barriga/Torso/Pescoco/Cabeca/Nariz

# ==========================================
# REFERÊNCIAS DE EQUIPAMENTOS
# ==========================================
@onready var helmet_front_sprite: Sprite2D = $Quadril/Barriga/Torso/Pescoco/Cabeca/Head_F
@onready var helmet_back_sprite: Sprite2D = $Quadril/Barriga/Torso/Pescoco/Cabeca/Head_B
@onready var earring_sprite: Sprite2D = $Quadril/Barriga/Torso/Pescoco/Cabeca/Earring

@onready var torso_armor: Sprite2D = $Quadril/Barriga/Torso/ArmorOverlay
@onready var glove_l: Sprite2D = $Quadril/Barriga/Torso/ArmL/GloveOverlay
@onready var glove_r: Sprite2D = $Quadril/Barriga/Torso/ArmR/GloveOverlay
@onready var boot_l: Sprite2D = $Quadril/LegL/BootOverlay
@onready var boot_r: Sprite2D = $Quadril/LegR/BootOverlay

@onready var weapon_r: Sprite2D = $Quadril/Barriga/Torso/ArmR/Hand/WeaponR
@onready var weapon_l: Sprite2D = $Quadril/Barriga/Torso/ArmL/Hand/WeaponL
@onready var ring_l: Sprite2D = $Quadril/Barriga/Torso/ArmL/Hand/RingL
@onready var ring_r: Sprite2D = $Quadril/Barriga/Torso/ArmR/Hand/RingR

# ==========================================
# PALETAS DE CORES
# ==========================================
const CORES_PELE = [
	Color(1.0, 0.87, 0.77), # Clara
	Color(0.9, 0.75, 0.60), # Parda clara
	Color(0.7, 0.50, 0.35), # Parda escura
	Color(0.4, 0.25, 0.15), # Negra
	Color(0.2, 0.12, 0.08)  # Negra escura
]

const CORES_CABELO = [
	Color(0.679, 0.679, 0.679, 1.0), # Cinza/Original
	Color(0.2, 0.1, 0),              # Castanho Escuro
	Color(0.8, 0.2, 0.2),            # Ruivo
	Color(0.9, 0.9, 0.5),            # Loiro
	Color(0.1, 0.1, 0.1)             # Preto
]

const CORES_BOCA = [
	Color(1, 1, 1),       # Original
	Color(1, 0.5, 0.5),   # Rosado
	Color(0.8, 0.1, 0.1), # Vermelho
	Color(0.5, 0.2, 0.2)  # Vinho
]

const CORES_OLHOS = [
	Color(0.2, 0.5, 0.9), # Azul
	Color(0.2, 0.7, 0.3), # Verde
	Color(0.4, 0.2, 0.1), # Castanho
	Color(0.1, 0.1, 0.1), # Preto
	Color(0.6, 0.4, 0.9), # Roxo
	Color(0.2, 0.8, 1.0)  # Azul Claro
]

# Estado Atual
var current_gender: String = "masculino"
var current_look = {
	"skin_color_idx": 0,
	"head_frame": 0, "hair_frame": 0, "hair_color_idx": 0,
	"eyes_frame": 0, "eyes_color_idx": 0,
	"mouth_frame": 0, "mouth_color_idx": 0, 
	"nose_frame": 0, "eyebrows_frame": 0
}

# ==========================================
# MAPEAMENTO DE SLOTS → NÓS _ARM
# Caminhos relativos à raiz do CharacterRig (Body).
# ==========================================
const SLOT_ARM_PATHS: Dictionary = {
	"CAPACETE": [
		"Quadril/Barriga/Torso/Pescoco/Cabeca/Head_F",
		"Quadril/Barriga/Torso/Pescoco/Cabeca/Head_F/Head_B",
	],
	"TORSO": [
		"Quadril/Quadril_Arm",
		"Quadril/Barriga/Barriga_Arm",
		"Quadril/Barriga/Torso/Torso_Arm",
		"Quadril/Barriga/Torso/Ombro_D/Ombro_D_Arm",
		"Quadril/Barriga/Torso/Ombro_D/Braco_D/Braco_D_Arm",
		"Quadril/Barriga/Torso/Ombro_E/Ombro_E_Arm",
		"Quadril/Barriga/Torso/Ombro_E/Braco_E/Braco_E_Arm",
	],
	"LUVAS": [
		"Quadril/Barriga/Torso/Ombro_D/Braco_D/Antebraco_D/Antebraco_D_Arm",
		"Quadril/Barriga/Torso/Ombro_D/Braco_D/Antebraco_D/Mao_D/Mao_D_Arm",
		"Quadril/Barriga/Torso/Ombro_E/Braco_E/Antebraco_E/Antebraco_E_Arm",
		"Quadril/Barriga/Torso/Ombro_E/Braco_E/Antebraco_E/Mao_E/Mao_E_Arm",
	],
	"BOTAS": [
		"Quadril/Perna_D/Perna_D_Arm",
		"Quadril/Perna_D/CanelaD/CanelaD_Arm",
		"Quadril/Perna_D/CanelaD/Pe_D/Pe_D_Arm",
		"Quadril/Perna_D/CanelaD/Pe_D/Dedos_D/Dedos_D_Arm",
		"Quadril/Perna_E/Perna_E_Arm",
		"Quadril/Perna_E/CanelaE/CanelaE_Arm",
		"Quadril/Perna_E/CanelaE/Pe_E/Pe_E_Arm",
		"Quadril/Perna_E/CanelaE/Pe_E/Dedos_E/Dedos_E_Arm",
	],
}

# ==========================================
# VISUAIS DE EQUIPAMENTO
# ==========================================
func aplicar_visual_slot(slot: String, item: Dictionary, gender: String) -> void:
	if not SLOT_ARM_PATHS.has(slot):
		return
	var visual: Dictionary = item.get("visual", {})
	var set_id: String     = visual.get("set", "")
	var reg_key: String    = "regioes_m" if gender == "masculino" else "regioes_f"
	var regioes: Dictionary = visual.get(reg_key, visual.get("regioes", {}))

	var tex: Texture2D = null
	if set_id != "":
		var suffix := "-M" if gender == "masculino" else "-F"
		var path   := "res://Sets/%s%s.png" % [set_id, suffix]
		if ResourceLoader.exists(path):
			tex = load(path)

	for node_path: String in SLOT_ARM_PATHS[slot]:
		var sp: Sprite2D = get_node_or_null(node_path)
		if sp == null:
			continue
		if tex != null:
			sp.texture = tex
			if regioes.has(sp.name):
				sp.region_enabled = true
				sp.region_rect    = regioes[sp.name]
		sp.visible = tex != null

func limpar_visual_slot(slot: String) -> void:
	if not SLOT_ARM_PATHS.has(slot):
		return
	for node_path: String in SLOT_ARM_PATHS[slot]:
		var sp: Sprite2D = get_node_or_null(node_path)
		if sp:
			sp.visible = false

func aplicar_todos_visuais(equipped: Dictionary, gender: String) -> void:
	for slot: String in SLOT_ARM_PATHS.keys():
		var item_id: String = equipped.get(slot, "")
		if item_id == "":
			limpar_visual_slot(slot)
		else:
			var item := ItemDatabase.get_item(item_id)
			if item.has("visual"):
				aplicar_visual_slot(slot, item, gender)
			else:
				limpar_visual_slot(slot)

# ==========================================
# LÓGICA DE GÊNERO E PELE
# ==========================================
func set_gender(gender: String) -> void:
	current_gender = gender
	update_body_for_gender(gender)

func update_body_for_gender(gender: String) -> void:
	var path = "res://Sprites/Body/M_Body.png" if gender == "masculino" \
			 else "res://Sprites/Body/F_Body.png"
	var tex := load(path) as Texture2D
	if tex == null:
		return
	torso_base.texture    = tex
	braco_l_base.texture  = tex
	braco_r_base.texture  = tex

func get_max_colors(part_name: String) -> int:
	match part_name:
		"skin": return CORES_PELE.size()
		"hair": return CORES_CABELO.size()
		"eyes": return CORES_OLHOS.size()
		"mouth": return CORES_BOCA.size()
	return 0

func get_max_frames(part_name: String) -> int:
	match part_name:
		"head": return head_sprite.hframes * head_sprite.vframes
		"hair": return hair_front_sprite.hframes * hair_front_sprite.vframes
		"eyes": return eyes_sprite.hframes * eyes_sprite.vframes
		"mouth": return mouth_sprite.hframes * mouth_sprite.vframes
		"nose": return nose_sprite.hframes * nose_sprite.vframes
		"eyebrows": return eyebrows_sprite.hframes * eyebrows_sprite.vframes
	return 1

# ==========================================
# ATUALIZAÇÃO VISUAL (CORPO E ROSTO)
# ==========================================
func update_part(part_name: String, frame_index: int):
	var key = part_name + "_frame"
	if part_name == "eyebrows": key = "eyebrows_frame"
	current_look[key] = frame_index
	
	match part_name:
		"head": head_sprite.frame = frame_index
		"hair":
			hair_front_sprite.frame = frame_index
			if hair_back_sprite: hair_back_sprite.frame = frame_index
		"eyes":
			eyes_sprite.frame = frame_index
			if eyes_back_sprite: eyes_back_sprite.frame = frame_index
			pupil_sprite.visible = not (frame_index in [11, 12, 13])
		"mouth": mouth_sprite.frame = frame_index
		"nose": nose_sprite.frame = frame_index
		"eyebrows": eyebrows_sprite.frame = frame_index

func update_color(part_name: String, color_index: int):
	var key = part_name + "_color_idx"
	current_look[key] = color_index
	
	match part_name:
		"skin":
			var cor = CORES_PELE[color_index]
			head_sprite.self_modulate = cor
			torso_base.self_modulate = cor
			ombro_l_base.self_modulate = cor
			braco_l_base.self_modulate = cor
			antebraco_l_base.self_modulate = cor
			mao_l_base.self_modulate = cor
			ombro_r_base.self_modulate = cor
			braco_r_base.self_modulate = cor
			antebraco_r_base.self_modulate = cor
			mao_r_base.self_modulate = cor
			leg_l_base.self_modulate = cor
			leg2_l_base.self_modulate = cor
			feet_l_base.self_modulate = cor
			toe_l_base.self_modulate = cor
			leg_r_base.self_modulate = cor
			leg2_r_base.self_modulate = cor
			feet_r_base.self_modulate = cor
			toe_r_base.self_modulate = cor
			pescoco_base.self_modulate = cor
			quadril_base.self_modulate = cor
			barriga_base.self_modulate = cor
		"hair":
			var cor = CORES_CABELO[color_index]
			hair_front_sprite.self_modulate = cor
			if hair_back_sprite: hair_back_sprite.self_modulate = cor
		"mouth":
			mouth_sprite.self_modulate = CORES_BOCA[color_index]
		"eyes":
			if pupil_sprite: pupil_sprite.self_modulate = CORES_OLHOS[color_index]

# ==========================================
# LÓGICA DE EQUIPAMENTOS E SHADERS
# ==========================================
func equipar_item(item: Equipamento):
	if item == null: return
	
	match item.tipo:
		Equipamento.TipoEquipamento.CAPACETE:
			if helmet_front_sprite: helmet_front_sprite.texture = item.textura_principal
			if helmet_back_sprite: helmet_back_sprite.texture = item.textura_costas
			_set_hair_mask(item.usa_recorte_cabelo, item.mascara_recorte)
		Equipamento.TipoEquipamento.TORSO:
			if torso_armor: torso_armor.texture = item.textura_principal
		Equipamento.TipoEquipamento.LUVAS:
			if glove_l: glove_l.texture = item.textura_principal
			if glove_r: glove_r.texture = item.textura_principal
		Equipamento.TipoEquipamento.BOTAS:
			if boot_l: boot_l.texture = item.textura_principal
			if boot_r: boot_r.texture = item.textura_principal
		Equipamento.TipoEquipamento.BRINCOS:
			if earring_sprite: earring_sprite.texture = item.textura_principal
		Equipamento.TipoEquipamento.ARMA_DIR:
			if weapon_r: weapon_r.texture = item.textura_principal
		Equipamento.TipoEquipamento.ARMA_ESQ:
			if weapon_l: weapon_l.texture = item.textura_principal
		Equipamento.TipoEquipamento.ANEL_DIR:
			if ring_r: ring_r.texture = item.textura_principal
		Equipamento.TipoEquipamento.ANEL_ESQ:
			if ring_l: ring_l.texture = item.textura_principal

func desequipar_slot(tipo: Equipamento.TipoEquipamento):
	match tipo:
		Equipamento.TipoEquipamento.CAPACETE:
			if helmet_front_sprite: helmet_front_sprite.texture = null
			if helmet_back_sprite: helmet_back_sprite.texture = null
			_set_hair_mask(false, null)
		Equipamento.TipoEquipamento.TORSO:
			if torso_armor: torso_armor.texture = null
		Equipamento.TipoEquipamento.LUVAS:
			if glove_l: glove_l.texture = null
			if glove_r: glove_r.texture = null
		Equipamento.TipoEquipamento.BOTAS:
			if boot_l: boot_l.texture = null
			if boot_r: boot_r.texture = null
		Equipamento.TipoEquipamento.BRINCOS:
			if earring_sprite: earring_sprite.texture = null
		Equipamento.TipoEquipamento.ARMA_DIR:
			if weapon_r: weapon_r.texture = null
		Equipamento.TipoEquipamento.ARMA_ESQ:
			if weapon_l: weapon_l.texture = null
		Equipamento.TipoEquipamento.ANEL_DIR:
			if ring_r: ring_r.texture = null
		Equipamento.TipoEquipamento.ANEL_ESQ:
			if ring_l: ring_l.texture = null

func _set_hair_mask(active: bool, mask_tex: Texture2D):
	var hairs = [hair_front_sprite, hair_back_sprite]
	for h in hairs:
		if h and h.material is ShaderMaterial:
			h.material.set_shader_parameter("use_mask", active)
			h.material.set_shader_parameter("mask_texture", mask_tex)
