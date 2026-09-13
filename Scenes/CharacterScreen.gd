extends Node2D

# ==========================================
# REFERÊNCIAS — Header
# ==========================================
@onready var label_nome:     Label  = $CanvasLayer/UI/LabelNome
@onready var label_nivel:    Label  = $CanvasLayer/UI/LabelNivel
@onready var btn_voltar:     Button = $CanvasLayer/UI/BtnVoltar
@onready var btn_aba_equip:  Button = $CanvasLayer/UI/BtnAbaEquip
@onready var btn_aba_status: Button = $CanvasLayer/UI/BtnAbaStatus

# ==========================================
# REFERÊNCIAS — Painéis
# ==========================================
@onready var panel_equip:  Control = $CanvasLayer/UI/PanelEquip
@onready var panel_status: Control = $CanvasLayer/UI/PanelStatus

# ==========================================
# REFERÊNCIAS — Slots de equipamento
# ==========================================
@onready var slot_capacete: Button = $CanvasLayer/UI/PanelEquip/SlotCapacete
@onready var slot_torso:    Button = $CanvasLayer/UI/PanelEquip/SlotTorso
@onready var slot_luvas:    Button = $CanvasLayer/UI/PanelEquip/SlotLuvas
@onready var slot_botas:    Button = $CanvasLayer/UI/PanelEquip/SlotBotas
@onready var slot_brincos:  Button = $CanvasLayer/UI/PanelEquip/SlotBrincos
@onready var slot_colar:    Button = $CanvasLayer/UI/PanelEquip/SlotColar
@onready var slot_arma_dir: Button = $CanvasLayer/UI/PanelEquip/SlotArmaDir
@onready var slot_arma_esq: Button = $CanvasLayer/UI/PanelEquip/SlotArmaEsq
@onready var slot_anel_dir: Button = $CanvasLayer/UI/PanelEquip/SlotAnelDir
@onready var slot_anel_esq: Button = $CanvasLayer/UI/PanelEquip/SlotAnelEsq

# ==========================================
# REFERÊNCIAS — Inventário
# ==========================================
@onready var grid_inventario: GridContainer = $CanvasLayer/UI/PanelEquip/GridInventario

# ==========================================
# REFERÊNCIAS — Mini painel de upgrade (aba Equip)
# ==========================================
@onready var ep_label_pontos: Label  = $CanvasLayer/UI/PanelEquip/StatusPanel/LabelPontos
@onready var ep_label_for:    Label  = $CanvasLayer/UI/PanelEquip/StatusPanel/RowFOR/LabelFOR
@onready var ep_btn_for:      Button = $CanvasLayer/UI/PanelEquip/StatusPanel/RowFOR/BtnFOR
@onready var ep_label_des:    Label  = $CanvasLayer/UI/PanelEquip/StatusPanel/RowDES/LabelDES
@onready var ep_btn_des:      Button = $CanvasLayer/UI/PanelEquip/StatusPanel/RowDES/BtnDES
@onready var ep_label_int:    Label  = $CanvasLayer/UI/PanelEquip/StatusPanel/RowINT/LabelINT
@onready var ep_btn_int:      Button = $CanvasLayer/UI/PanelEquip/StatusPanel/RowINT/BtnINT
@onready var ep_label_agi:    Label  = $CanvasLayer/UI/PanelEquip/StatusPanel/RowAGI/LabelAGI
@onready var ep_btn_agi:      Button = $CanvasLayer/UI/PanelEquip/StatusPanel/RowAGI/BtnAGI
@onready var ep_label_con:    Label  = $CanvasLayer/UI/PanelEquip/StatusPanel/RowCON/LabelCON
@onready var ep_btn_con:      Button = $CanvasLayer/UI/PanelEquip/StatusPanel/RowCON/BtnCON

# ==========================================
# REFERÊNCIAS — Aba Status (somente leitura)
# ==========================================
@onready var label_pontos:      Label  = $CanvasLayer/UI/PanelStatus/LabelPontos
@onready var label_for:         Label  = $CanvasLayer/UI/PanelStatus/RowFOR/LabelFOR
@onready var label_des:         Label  = $CanvasLayer/UI/PanelStatus/RowDES/LabelDES
@onready var label_int:         Label  = $CanvasLayer/UI/PanelStatus/RowINT/LabelINT
@onready var label_agi:         Label  = $CanvasLayer/UI/PanelStatus/RowAGI/LabelAGI
@onready var label_con:         Label  = $CanvasLayer/UI/PanelStatus/RowCON/LabelCON
@onready var label_secundarios: Label  = $CanvasLayer/UI/PanelStatus/LabelSecundarios

# ==========================================
# DADOS INTERNOS
# ==========================================
const SLOT_LABELS: Dictionary = {
	"CAPACETE": "Capacete", "TORSO":    "Torso",
	"LUVAS":    "Luvas",    "BOTAS":    "Botas",
	"BRINCOS":  "Brincos",  "COLAR":    "Colar",
	"ARMA_DIR": "Arma D.",  "ARMA_ESQ": "Arma E.",
	"ANEL_DIR": "Anel D.",  "ANEL_ESQ": "Anel E.",
}

# Região única do ícone de item no atlas Inventory.png
const ITEM_ICON_REGION := Rect2(332, 7, 29, 30)

# Tipos que são slots de equipamento
const EQUIP_TIPOS := ["ARMA_DIR","ARMA_ESQ","CAPACETE","TORSO","LUVAS","BOTAS",
					  "COLAR","ANEL_DIR","ANEL_ESQ","BRINCOS"]

func _item_color(item: Dictionary) -> Color:
	var tipo = item.get("tipo", "")
	if tipo == "consumivel":
		return Color(0.55, 0.85, 1.0)       # azul claro
	if tipo in EQUIP_TIPOS:
		match item.get("raridade", "comum"):
			"comum":    return Color(0.30, 0.80, 0.30)   # verde grama
			"raro":     return Color(0.35, 0.55, 1.00)   # azul
			"epico":    return Color(0.70, 0.30, 1.00)   # roxo
			"lendario": return Color(1.00, 0.82, 0.20)   # dourado
			"reliquia": return Color(0.90, 0.10, 0.22)   # vermelho ruby
	return Color(0.82, 0.82, 0.82)          # cinza (drop / material)

var slot_nodes: Dictionary = {}
var _detail_panel: Control = null
var _inventory_atlas: Texture2D = null

var _preview_char: Node2D = null
var _preview_rig: CharacterRig = null

var _inventory_filter: String = "all"
var _filter_buttons: Array = []   # botões criados dinamicamente

# ==========================================
# INICIALIZAÇÃO
# ==========================================
func _ready() -> void:
	slot_nodes = {
		"CAPACETE": slot_capacete, "TORSO":    slot_torso,
		"LUVAS":    slot_luvas,    "BOTAS":    slot_botas,
		"BRINCOS":  slot_brincos,  "COLAR":    slot_colar,
		"ARMA_DIR": slot_arma_dir, "ARMA_ESQ": slot_arma_esq,
		"ANEL_DIR": slot_anel_dir, "ANEL_ESQ": slot_anel_esq,
	}

	# Conecta abas
	btn_aba_equip.pressed.connect(func(): _mudar_aba(true))
	btn_aba_status.pressed.connect(func(): _mudar_aba(false))
	btn_voltar.pressed.connect(_on_voltar)

	# Conecta slots de equipamento
	for slot in slot_nodes:
		var s = slot
		slot_nodes[slot].pressed.connect(func(): _on_slot_pressed(s))

	# Conecta botões de upgrade (mini painel na aba Equip)
	ep_btn_for.text = "+"
	ep_btn_des.text = "+"
	ep_btn_int.text = "+"
	ep_btn_agi.text = "+"
	ep_btn_con.text = "+"
	ep_btn_for.pressed.connect(func(): _gastar_ponto("forca"))
	ep_btn_des.pressed.connect(func(): _gastar_ponto("destreza"))
	ep_btn_int.pressed.connect(func(): _gastar_ponto("inteligencia"))
	ep_btn_agi.pressed.connect(func(): _gastar_ponto("agilidade"))
	ep_btn_con.pressed.connect(func(): _gastar_ponto("constituicao"))

	# Botões "+" da aba Status — gastar pontos diretamente pelo painel de status
	var s_btn_for: Button = $CanvasLayer/UI/PanelStatus/RowFOR/BtnFOR
	var s_btn_des: Button = $CanvasLayer/UI/PanelStatus/RowDES/BtnDES
	var s_btn_int: Button = $CanvasLayer/UI/PanelStatus/RowINT/BtnINT
	var s_btn_agi: Button = $CanvasLayer/UI/PanelStatus/RowAGI/BtnAGI
	var s_btn_con: Button = $CanvasLayer/UI/PanelStatus/RowCON/BtnCON
	for btn in [s_btn_for, s_btn_des, s_btn_int, s_btn_agi, s_btn_con]:
		btn.text = "+"
	s_btn_for.pressed.connect(func(): _gastar_ponto_status("forca"))
	s_btn_des.pressed.connect(func(): _gastar_ponto_status("destreza"))
	s_btn_int.pressed.connect(func(): _gastar_ponto_status("inteligencia"))
	s_btn_agi.pressed.connect(func(): _gastar_ponto_status("agilidade"))
	s_btn_con.pressed.connect(func(): _gastar_ponto_status("constituicao"))

	_inventory_atlas = load("res://Sprites/Inventory/Inventory.png")

	_setup_filter_buttons()

	# Itens de teste — remover quando houver drop de inimigos
	if GameData.inventory.is_empty() and GameData.equipped.values().all(func(v): return v == ""):
		GameData.inventory = [
			"espada_ferro", "escudo_madeira", "elmo_couro",
			"armadura_couro", "luvas_couro", "botas_couro",
			"anel_forca", "brincos_prata", "colar_protetor", "adaga_osso",
			"grimorio_amarelo_fogo",
			"pocao_menor", "pocao_menor", "elixir_de_mp",
			"bomba_de_fogo", "erva_curativa", "frasco_de_veneno",
		]

	_spawn_preview()
	_mudar_aba(true)

# ==========================================
# FILTROS DO INVENTÁRIO
# ==========================================
const FILTER_DEFS := [
	{"id": "all",        "label": "Todos"},
	{"id": "equip",      "label": "Equip"},
	{"id": "consumivel", "label": "Uso"},
	{"id": "grimoire",   "label": "Grimório"},
	{"id": "material",   "label": "Mat."},
]

func _setup_filter_buttons() -> void:
	var btn_all = $CanvasLayer/UI/PanelEquip/BtnAll
	btn_all.text = "Todos"

	# Posição e tamanho base vêm do BtnAll existente
	var base_pos  = btn_all.position
	var btn_w     = btn_all.size.x
	var btn_h     = btn_all.size.y

	# Conecta BtnAll como primeiro filtro
	btn_all.pressed.connect(func(): _set_filter("all"))
	_filter_buttons.append(btn_all)

	# Cria os demais dinamicamente, posicionados à direita do anterior
	for i in range(1, FILTER_DEFS.size()):
		var fdata = FILTER_DEFS[i]
		var btn   = Button.new()
		btn.text  = fdata["label"]
		btn.size  = Vector2(btn_w, btn_h)
		btn.position = Vector2(base_pos.x + btn_w * i + 4 * i, base_pos.y)
		btn.top_level = true
		btn.flat      = btn_all.flat
		var fid = fdata["id"]
		btn.pressed.connect(func(): _set_filter(fid))
		$CanvasLayer/UI/PanelEquip.add_child(btn)
		_filter_buttons.append(btn)

	_update_filter_buttons()

func _set_filter(filter_id: String) -> void:
	_inventory_filter = filter_id
	_update_filter_buttons()
	_rebuild_inventario()

func _update_filter_buttons() -> void:
	for i in range(_filter_buttons.size()):
		var fid = FILTER_DEFS[i]["id"]
		_filter_buttons[i].modulate = Color.WHITE if fid == _inventory_filter \
									  else Color(0.6, 0.6, 0.6, 0.8)

func _item_matches_filter(item_id: String, item: Dictionary) -> bool:
	match _inventory_filter:
		"all":
			return true
		"equip":
			return item.get("tipo", "") in EQUIP_TIPOS
		"consumivel":
			return item.get("tipo", "") == "consumivel"
		"grimoire":
			return SkillDatabase.is_grimoire(item_id)
		"material":
			var tipo = item.get("tipo", "")
			return tipo != "consumivel" and tipo not in EQUIP_TIPOS and \
				   not SkillDatabase.is_grimoire(item_id)
	return true

# ==========================================
# PREVIEW DO PERSONAGEM
# ==========================================
func _spawn_preview() -> void:
	if _preview_char != null:
		_preview_char.queue_free()

	var scene = load("res://Scenes/Player_Character.tscn") as PackedScene
	_preview_char = scene.instantiate()
	_preview_rig  = _preview_char.get_node("Body") as CharacterRig

	# Posiciona no centro da área CharPreview
	var preview_rect = $CanvasLayer/UI/PanelEquip/CharPreview.get_global_rect()
	_preview_char.position = preview_rect.get_center()
	_preview_char.scale    = Vector2(2.1, 2.1)

	$CanvasLayer.add_child(_preview_char)
	_preview_char.z_index = 10

	# apply_look só pode ser chamado após add_child (@onready dos sprites resolve na árvore)
	GameData.apply_look_to_rig(_preview_rig)

	var anim = _preview_char.get_node_or_null("AnimPlayer") as AnimationPlayer
	if anim:
		anim.play("Idle_01")

# ==========================================
# NAVEGAÇÃO DE ABAS
# ==========================================
func _mudar_aba(equip: bool) -> void:
	panel_equip.visible  = equip
	panel_status.visible = not equip
	if equip:
		_atualizar_equip()
	else:
		_atualizar_status()

# ==========================================
# ABA DE EQUIPAMENTOS
# ==========================================
func _atualizar_equip() -> void:
	label_nome.text  = GameData.char_name
	label_nivel.text = "Nível %d" % GameData.nivel_jogador
	_atualizar_slots()
	_rebuild_inventario()
	_atualizar_mini_status()

func _atualizar_mini_status() -> void:
	var tem_pontos = GameData.pontos_disponiveis > 0
	ep_label_pontos.text = "Pontos: %d" % GameData.pontos_disponiveis
	ep_label_for.text = "FOR  %d" % GameData.forca_jogador
	ep_label_des.text = "DES  %d" % GameData.destreza_jogador
	ep_label_int.text = "INT  %d" % GameData.inteligencia_jogador
	ep_label_agi.text = "AGI  %d" % GameData.agilidade_jogador
	ep_label_con.text = "CON  %d" % GameData.constituicao_jogador
	ep_btn_for.disabled = not tem_pontos
	ep_btn_des.disabled = not tem_pontos
	ep_btn_int.disabled = not tem_pontos
	ep_btn_agi.disabled = not tem_pontos
	ep_btn_con.disabled = not tem_pontos

func _atualizar_slots() -> void:
	for slot in slot_nodes:
		var btn      = slot_nodes[slot]
		var item_id  = GameData.equipped.get(slot, "")
		var prefixo  = SLOT_LABELS.get(slot, slot)
		# Remove overlay anterior
		var old_overlay = btn.get_node_or_null("ItemOverlay")
		if old_overlay:
			old_overlay.queue_free()

		if item_id == "":
			btn.text = "[%s]" % prefixo
		else:
			btn.text = ""
			if _inventory_atlas != null:
				var tr       = TextureRect.new()
				tr.name      = "ItemOverlay"
				var atlas    = AtlasTexture.new()
				atlas.atlas  = _inventory_atlas
				atlas.region = ITEM_ICON_REGION
				tr.texture      = atlas
				tr.expand_mode  = TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
				tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
				tr.set_anchors_preset(Control.PRESET_FULL_RECT)
				tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
				btn.add_child(tr)

func _rebuild_inventario() -> void:
	for child in grid_inventario.get_children():
		child.queue_free()

	for item_id in GameData.inventory:
		var item = ItemDatabase.get_item(item_id)
		if not _item_matches_filter(item_id, item):
			continue
		var btn  = Button.new()
		btn.custom_minimum_size = Vector2(54, 54)
		btn.expand_icon         = true
		btn.icon_alignment      = HORIZONTAL_ALIGNMENT_CENTER
		btn.text                = ""

		if _inventory_atlas != null:
			var atlas    = AtlasTexture.new()
			atlas.atlas  = _inventory_atlas
			atlas.region = ITEM_ICON_REGION
			btn.icon     = atlas

		btn.modulate = _item_color(item)

		var id = item_id
		btn.pressed.connect(func(): _show_item_detail(id))
		grid_inventario.add_child(btn)

func _show_item_detail(item_id: String) -> void:
	_hide_item_detail()

	var item     = ItemDatabase.get_item(item_id)
	var tipo     = item.get("tipo", "")
	var equipped = GameData.equipped.values().has(item_id)
	var slot_key = GameData.equipped.find_key(item_id) if equipped else ""

	# Monta texto de stats
	var linhas: Array = []
	linhas.append("%s\n" % item.get("nome", "?"))
	linhas.append("%s\n\n" % item.get("descricao", ""))
	if item.get("ataque",  0) > 0: linhas.append("ATQ  +%d\n" % item["ataque"])
	if item.get("defesa",  0) > 0: linhas.append("DEF  +%d\n" % item["defesa"])
	if item.get("peso",    0) > 0: linhas.append("Peso  %d\n" % item["peso"])
	if item.get("preco",   0) > 0: linhas.append("Valor  %d Den\n" % item["preco"])
	if equipped:
		linhas.append("\n✓ Equipado em: %s" % SLOT_LABELS.get(slot_key, slot_key))

	# Constrói o painel
	var panel  = PanelContainer.new()
	panel.name = "ItemDetailPanel"
	var vbox   = VBoxContainer.new()

	var lbl = Label.new()
	lbl.text          = "".join(linhas)
	lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl.custom_minimum_size = Vector2(220, 0)
	vbox.add_child(lbl)

	if not equipped and tipo in SLOT_LABELS:
		var btn_equip = Button.new()
		btn_equip.text = "Equipar"
		btn_equip.pressed.connect(func():
			GameData.equipar(item_id)
			if _preview_rig:
				_preview_rig.aplicar_todos_visuais(GameData.equipped, GameData.gender)
			_hide_item_detail()
			_atualizar_equip()
		)
		vbox.add_child(btn_equip)

	var btn_fechar = Button.new()
	btn_fechar.text = "Fechar"
	btn_fechar.pressed.connect(_hide_item_detail)
	vbox.add_child(btn_fechar)

	panel.add_child(vbox)

	# Posiciona no centro da tela sobre o grid
	var vp_size   = get_viewport().get_visible_rect().size
	panel.position = Vector2(vp_size.x / 2.0 - 130, vp_size.y / 2.0 - 100)

	$CanvasLayer.add_child(panel)
	panel.z_index = 20
	_detail_panel = panel

func _hide_item_detail() -> void:
	if _detail_panel != null:
		_detail_panel.queue_free()
		_detail_panel = null

func _on_slot_pressed(slot: String) -> void:
	_hide_item_detail()
	GameData.desequipar(slot)
	if _preview_rig:
		_preview_rig.aplicar_todos_visuais(GameData.equipped, GameData.gender)
	_atualizar_equip()

# ==========================================
# ABA DE STATUS
# ==========================================
func _atualizar_status() -> void:
	var xp_prox    = GameData.xp_proximo_nivel()
	var tem_pontos = GameData.pontos_disponiveis > 0

	label_pontos.text = (
		"Nível %d   XP: %d/%d   Pontos livres: %d" % [
			GameData.nivel_jogador, GameData.xp_jogador, xp_prox,
			GameData.pontos_disponiveis
		]
	)

	label_for.text = "FOR  %d" % GameData.forca_jogador
	label_des.text = "DES  %d" % GameData.destreza_jogador
	label_int.text = "INT  %d" % GameData.inteligencia_jogador
	label_agi.text = "AGI  %d" % GameData.agilidade_jogador
	label_con.text = "CON  %d" % GameData.constituicao_jogador

	# Habilita / desabilita os botões "+" do painel de status
	for row_name in ["RowFOR","RowDES","RowINT","RowAGI","RowCON"]:
		var btn_name = "Btn" + row_name.substr(3)
		var btn = get_node_or_null("CanvasLayer/UI/PanelStatus/" + row_name + "/" + btn_name)
		if btn:
			btn.disabled = not tem_pontos

	var prev = _calcular_secundarios()
	label_secundarios.text = (
		"HP: %d   MP: %d\nATQ: %d   DEF: %d   EBLOQ: %d\nVEL: %.2f   CRIT: %.0f%%   REAC: %.1f\nPESO: %d/%d" % [
			prev.max_hp, prev.max_mp,
			prev.attack, prev.def_fis, prev.ebloq,
			prev.action_speed, prev.crit_chance * 100.0, prev.reac,
			prev.peso_atual, prev.peso_max,
		]
	)

func _gastar_ponto(stat: String) -> void:
	if GameData.pontos_disponiveis <= 0:
		return
	GameData.pontos_disponiveis -= 1
	match stat:
		"forca":         GameData.forca_jogador        += 1
		"destreza":      GameData.destreza_jogador      += 1
		"inteligencia":  GameData.inteligencia_jogador  += 1
		"agilidade":     GameData.agilidade_jogador     += 1
		"constituicao":  GameData.constituicao_jogador  += 1
	_atualizar_mini_status()

# Mesma lógica, mas chamada pelo painel de status completo
func _gastar_ponto_status(stat: String) -> void:
	if GameData.pontos_disponiveis <= 0:
		return
	GameData.pontos_disponiveis -= 1
	match stat:
		"forca":         GameData.forca_jogador        += 1
		"destreza":      GameData.destreza_jogador      += 1
		"inteligencia":  GameData.inteligencia_jogador  += 1
		"agilidade":     GameData.agilidade_jogador     += 1
		"constituicao":  GameData.constituicao_jogador  += 1
	_atualizar_status()
	_atualizar_mini_status()

func _calcular_secundarios() -> Dictionary:
	var b             = Battler.new()
	b.forca           = GameData.forca_jogador
	b.destreza        = GameData.destreza_jogador
	b.inteligencia    = GameData.inteligencia_jogador
	b.agilidade       = GameData.agilidade_jogador
	b.constituicao    = GameData.constituicao_jogador
	b.hp_base         = 50
	b.mp_base         = 10
	b.vel_base        = 0.15
	b.weapon_damage   = _weapon_damage_equipado()
	b.recalculate_stats()

	var equip      = GameData.stats_equipamento()
	var hand_def   = equip["defesa_mao"]

	return {
		"max_hp":       b.max_hp,
		"max_mp":       b.max_mp,
		"attack":       b.attack + equip["ataque"],
		"def_fis":      b.def_fis + equip["defesa"],
		"ebloq":        int(hand_def * (1.0 + GameData.forca_jogador / 100.0)),
		"action_speed": b.action_speed,
		"crit_chance":  b.crit_chance,
		"reac":         b.reac,
		"peso_atual":   equip["peso"],
		"peso_max":     b.peso_max,
	}

func _weapon_damage_equipado() -> int:
	var weapon_id = GameData.equipped.get("ARMA_DIR", "")
	if weapon_id == "":
		return 5  # desarmado
	return ItemDatabase.get_item(weapon_id).get("ataque", 5)

# ==========================================
# VOLTAR
# ==========================================
func _on_voltar() -> void:
	GameData.save()
	get_tree().change_scene_to_file("res://Scenes/CityMap.tscn")
