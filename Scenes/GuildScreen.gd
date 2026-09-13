extends Node2D

# ==========================================
# NOMES ALEATÓRIOS PARA CANDIDATOS
# ==========================================
const NOMES_MASC = ["Aldric","Bran","Cael","Dorn","Edric","Fenn","Galen","Holt",
					"Ivan","Joren","Kiran","Lyam","Mors","Noel","Owen","Pike",
					"Quinn","Ren","Soren","Thorn","Uther","Vance","Wren","Zane"]
const NOMES_FEM  = ["Aela","Bryn","Cora","Dara","Elara","Faye","Gwen","Hana",
					"Iris","Jana","Kira","Luna","Mira","Nara","Pell","Ryn",
					"Sera","Thea","Uma","Vex","Wyla","Xara","Yela","Zora"]

const CUSTO_RECRUTAMENTO = 30  # Den por membro rank F

const ZONE_LABELS: Dictionary = {
	"ALLY_FRONT": "Frente",
	"ALLY_LEFT":  "Esquerda",
	"ALLY_RIGHT": "Direita",
	"ALLY_BACK":  "Fundo",
}

# ==========================================
# REFERÊNCIAS
# ==========================================
@onready var label_guild_info: Label         = $CanvasLayer/UI/LabelGuildInfo
@onready var btn_voltar:       Button        = $CanvasLayer/UI/Voltar/BtnVoltar

@onready var panel_squad:      Control       = $CanvasLayer/UI/PanelSquad
@onready var label_slot_info:  Label         = $CanvasLayer/UI/PanelSquad/LabelSlotInfo
@onready var slot_lider:       Button        = $CanvasLayer/UI/PanelSquad/SlotLider

@onready var panel_membros:    Control       = $CanvasLayer/UI/PanelMembros
@onready var lista_membros:    VBoxContainer = $CanvasLayer/UI/PanelMembros/ScrollMembros/ListaMembros

@onready var panel_recrutar:   Control       = $CanvasLayer/UI/PanelRecrutar
@onready var lista_candidatos: VBoxContainer = $CanvasLayer/UI/PanelRecrutar/VBoxRecrutar/ScrollCandidatos/ListaCandidatos
@onready var btn_buscar:       Button        = $CanvasLayer/UI/PanelRecrutar/VBoxRecrutar/BtnBuscarCandidatos

@onready var panel_status_guild: Control    = $CanvasLayer/UI/PanelStatus
@onready var panel_missoes:      Control    = $CanvasLayer/UI/PanelMissoes

# ==========================================
# ESTADO
# ==========================================
var candidatos: Array        = []
var selected_member: String  = ""  # member_id selecionado para posicionar numa zona
var zone_buttons: Dictionary = {}  # zone_string -> Button
var pool_container: HBoxContainer = null
var btn_lider_ref: Button    = null
var btn_player_toggle: Button = null

# ── Botões retráteis de aba (mesmo sistema do CityMap) ────────────────────────
const GUILD_SIDE_INFOS: Array = [
	# Direita
	{"node": "Back_01", "action": "squad",   "right": true},
	{"node": "Back_02", "action": "membros", "right": true},
	{"node": "Back_03", "action": "recrutar","right": true},
	# Esquerda (flip_h)
	{"node": "Back_04", "action": "missoes", "right": false},
	{"node": "Back_05", "action": "status",  "right": false},
]
const _SIDE_W: float = 188.0 * 2.05
const _SIDE_H: float = 24.0  * 2.05
const _RIGHT_HIDDEN_X:   float = 399.0
const _RIGHT_REVEALED_X: float = 95.0
const _LEFT_HIDDEN_X:    float = -306.0
const _LEFT_REVEALED_X:  float = 0.0

var _side_nodes:    Array = []
var _side_tweens:   Array = []
var _side_expanded: Array = []
var _side_mats:     Array = []  # ShaderMaterial or null
var _aba_atual:     String = "" # tab ativa para manter glow
var _voltar_mat:    ShaderMaterial = null  # shader do Den2 (Voltar)

# Sprites interativos dentro do salão
const GUILD_SPRITE_ACTIONS: Dictionary = {"04": "missoes"}
const GUILD_SPRITE_LABELS:  Dictionary = {"04": "Quadro de Missões"}

var _guild_shader_mats: Dictionary = {}
var _guild_images:      Dictionary = {}
var _guild_hovered:     String     = ""
var _guild_tooltip:     Label      = null

# Missões
var _missoes_rank_filtro: String = "F"   # rank selecionado no filtro
var _missao_detalhe_id:   String = ""    # missão com detalhe aberto
var _missoes_scroll: ScrollContainer = null
var _missoes_lista:  VBoxContainer   = null
var _detalhe_panel:  VBoxContainer   = null

# Sprites de filtro de missões (nodes 08–18 do PanelMissoes)
const FILTRO_SPRITE_MAP: Dictionary = {
	"08": "F",  "09": "E",  "10": "D",   "11": "C",
	"12": "B",  "13": "A",  "14": "S",
	"15": "Ativas", "16": "Urgentes", "17": "Especiais", "18": "Classe"
}
var _filtro_sprites: Dictionary = {}  # nome_node → Sprite2D

# Equipamento de membros
var equip_member_id: String      = ""   # membro sendo gerenciado
var panel_equip: VBoxContainer   = null # painel de equipamento (criado dinamicamente)
var equip_slots_box: VBoxContainer = null
var equip_inv_box:   VBoxContainer = null

# ==========================================
# INICIALIZAÇÃO
# ==========================================
func _ready() -> void:
	btn_voltar.pressed.connect(_on_voltar)
	btn_buscar.pressed.connect(_gerar_candidatos)

	_setup_side_buttons()
	_build_equip_ui()
	_build_status_guild_ui()
	_build_missoes_ui()
	_setup_guild_sprites()
	_setup_filtro_sprites()

	# Esconde os antigos botões de slot (substituídos pelo grid de zonas)
	slot_lider.hide()
	for i in range(1, 6):
		var node = get_node_or_null("CanvasLayer/UI/PanelSquad/SlotMembro%d" % i)
		if node:
			node.hide()

	_build_formation_ui()
	_gerar_candidatos()
	_mudar_aba("squad")

# ==========================================
# CONSTRUÇÃO DA UI DE FORMAÇÃO (feita uma vez no _ready)
# ==========================================
func _build_formation_ui() -> void:
	var vbox = VBoxContainer.new()
	vbox.name = "FormacaoVBox"
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox.size_flags_vertical   = Control.SIZE_EXPAND_FILL
	panel_squad.add_child(vbox)

	# ── Líder ──────────────────────────────────
	var lider_row = HBoxContainer.new()
	var lbl_lider = Label.new()
	lbl_lider.text = "Líder:"
	lbl_lider.custom_minimum_size = Vector2(55, 0)
	lider_row.add_child(lbl_lider)
	btn_lider_ref = Button.new()
	btn_lider_ref.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_lider_ref.pressed.connect(_on_lider_pressed)
	lider_row.add_child(btn_lider_ref)
	vbox.add_child(lider_row)

	# ── Toggle jogador ──────────────────────────
	btn_player_toggle = Button.new()
	btn_player_toggle.toggle_mode = true
	btn_player_toggle.pressed.connect(_on_player_toggle)
	vbox.add_child(btn_player_toggle)

	vbox.add_child(HSeparator.new())

	# ── Label instrução ─────────────────────────
	var lbl_instr = Label.new()
	lbl_instr.text = "— Posições Iniciais —"
	lbl_instr.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(lbl_instr)

	# ── Grid de zonas (layout diamante) ─────────
	#   [FRENTE]
	# [ESQ]  [DIR]
	#   [FUNDO]
	var row_frente = HBoxContainer.new()
	row_frente.alignment = BoxContainer.ALIGNMENT_CENTER
	row_frente.add_child(_make_zone_btn("ALLY_FRONT"))
	vbox.add_child(row_frente)

	var row_lados = HBoxContainer.new()
	row_lados.alignment = BoxContainer.ALIGNMENT_CENTER
	row_lados.add_child(_make_zone_btn("ALLY_LEFT"))
	var sp = Control.new(); sp.custom_minimum_size = Vector2(20, 0)
	row_lados.add_child(sp)
	row_lados.add_child(_make_zone_btn("ALLY_RIGHT"))
	vbox.add_child(row_lados)

	var row_fundo = HBoxContainer.new()
	row_fundo.alignment = BoxContainer.ALIGNMENT_CENTER
	row_fundo.add_child(_make_zone_btn("ALLY_BACK"))
	vbox.add_child(row_fundo)

	vbox.add_child(HSeparator.new())

	# ── Pool de membros ──────────────────────────
	var lbl_pool = Label.new()
	lbl_pool.text = "Membros da guilda:"
	vbox.add_child(lbl_pool)

	var scroll = ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(0, 80)
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pool_container = HBoxContainer.new()
	pool_container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(pool_container)
	vbox.add_child(scroll)

func _make_zone_btn(zone_str: String) -> Button:
	var btn = Button.new()
	btn.custom_minimum_size = Vector2(110, 70)
	btn.pressed.connect(func(): _on_zone_pressed(zone_str))
	zone_buttons[zone_str] = btn
	return btn

# ==========================================
# NAVEGAÇÃO DE ABAS
# ==========================================
func _mudar_aba(aba: String) -> void:
	_aba_atual = aba
	var is_submenu := aba != "squad"
	_set_side_tabs_hidden(is_submenu)
	_update_side_active_visuals()
	btn_voltar.text = "Guilda" if is_submenu else "Voltar"

	if equip_member_id != "" and aba != "membros":
		equip_member_id = ""
		if panel_equip:
			panel_equip.hide()
		lista_membros.show()

	panel_squad.visible         = aba == "squad"
	panel_membros.visible       = aba == "membros"
	panel_recrutar.visible      = aba == "recrutar"
	panel_status_guild.visible  = aba == "status"
	panel_missoes.visible       = aba == "missoes"
	match aba:
		"squad":    _atualizar_squad()
		"membros":  _atualizar_membros()
		"recrutar": _atualizar_candidatos()
		"status":   _atualizar_status_guild()
		"missoes":  _atualizar_missoes()

# ==========================================
# ABA ESQUADRÃO — FORMAÇÃO
# ==========================================
func _atualizar_squad() -> void:
	var max_m = GameData.guild_max_members()
	label_guild_info.text = "Guilda Nv.%d  |  Fama: %d  |  Ranking: #%d  |  Membros: %d/%d  |  %d Den" % [
		GameData.guild_level, GameData.guild_fame,
		GameData.guild_ranking, GameData.members.size(), max_m, GameData.den
	]

	if selected_member != "":
		label_slot_info.text = "Toque uma zona para posicionar '%s'" % _nome_membro(selected_member)
	else:
		label_slot_info.text = "Toque um membro e depois uma zona"

	# Líder
	var lid = GameData.squad.get("leader_id", "")
	btn_lider_ref.text = "Líder: %s" % (_nome_membro(lid) if lid != "" else "[Sem líder]")

	# Toggle jogador
	var joins = GameData.squad.get("player_joins", true)
	btn_player_toggle.button_pressed = joins
	btn_player_toggle.text = "Jogador: VAI À BATALHA" if joins else "Jogador: MODO IDLE"

	# Zonas
	var formation: Dictionary = GameData.squad.get("formation", {})
	for zone_str in zone_buttons:
		var nomes = []
		for mid in formation:
			if formation[mid] == zone_str:
				nomes.append(_nome_membro(mid))
		var zone_lbl = ZONE_LABELS.get(zone_str, zone_str)
		var btn: Button = zone_buttons[zone_str]
		if nomes.is_empty():
			btn.text = "[%s]\n—" % zone_lbl
		else:
			btn.text = "[%s]\n%s" % [zone_lbl, "\n".join(nomes)]
		# Destaque quando membro selecionado aguarda zona
		btn.modulate = Color(1.2, 1.2, 0.6) if selected_member != "" else Color.WHITE

	# Pool de membros
	for child in pool_container.get_children():
		child.queue_free()

	if GameData.members.is_empty():
		var lbl = Label.new()
		lbl.text = "Recrute membros primeiro."
		pool_container.add_child(lbl)
		return

	for mdata in GameData.members:
		var mid  = mdata.get("id", "")
		var nome = mdata.get("nome", "?")
		var zone = formation.get(mid, "")
		var is_leader = (mid == lid)

		var btn = Button.new()
		btn.custom_minimum_size = Vector2(80, 50)

		var injured = GameData.is_injured(mid)
		var status = ""
		if injured:
			var secs = GameData.get_recovery_remaining(mid)
			var h = int(secs / 3600.0)
			var m = int(fmod(secs, 3600.0) / 60.0)
			status = "\n[%dh%02dm]" % [h, m]
		elif is_leader:
			status = " [L]"
		elif zone != "":
			status = "\n%s" % ZONE_LABELS.get(zone, "")

		btn.text     = nome + status
		btn.disabled = injured

		if injured:
			btn.modulate = Color(1.0, 0.4, 0.4)
		elif mid == selected_member:
			btn.modulate = Color.YELLOW
		elif zone != "" or is_leader:
			btn.modulate = Color(0.7, 1.0, 0.7)
		else:
			btn.modulate = Color.WHITE

		btn.pressed.connect(func(): _on_pool_member_pressed(mid))
		pool_container.add_child(btn)

# Toque no membro do pool: seleciona para posicionar, ou remove da formação se já está lá
func _on_pool_member_pressed(member_id: String) -> void:
	if member_id == selected_member:
		selected_member = ""
		_atualizar_squad()
		return

	var formation: Dictionary = GameData.squad.get("formation", {})
	var zone = formation.get(member_id, "")
	if zone != "" and selected_member == "":
		# Já está posicionado → remove
		formation.erase(member_id)
		GameData.squad["formation"] = formation
		_atualizar_squad()
		return

	# Seleciona para posicionar
	selected_member = member_id
	_atualizar_squad()

# Toque numa zona: posiciona o membro selecionado ali
func _on_zone_pressed(zone_str: String) -> void:
	if selected_member == "":
		return
	var formation: Dictionary = GameData.squad.get("formation", {})
	# Limite: máx 5 membros no total (excluindo líder)
	var current_in_zone = formation.values().count(zone_str)
	var total = formation.size()
	var already_placed = formation.has(selected_member)
	if not already_placed and total >= GameData.MAX_FORMATION_MEMBERS:
		label_slot_info.text = "Formação cheia! (máx %d membros)" % GameData.MAX_FORMATION_MEMBERS
		selected_member = ""
		_atualizar_squad()
		return
	formation[selected_member] = zone_str
	GameData.squad["formation"] = formation
	selected_member = ""
	_atualizar_squad()

# Toque no botão Líder: próximo membro da lista se torna líder (rotação simples)
func _on_lider_pressed() -> void:
	if GameData.members.is_empty():
		return
	var lid = GameData.squad.get("leader_id", "")
	var ids = GameData.members.map(func(m): return m.get("id", ""))
	var idx = ids.find(lid)
	# Avança para o próximo (ou limpa se já está no último)
	if idx == -1 or idx >= ids.size() - 1:
		GameData.squad["leader_id"] = ids[0] if idx == -1 else ""
	else:
		GameData.squad["leader_id"] = ids[idx + 1]
	_atualizar_squad()

func _on_player_toggle() -> void:
	GameData.squad["player_joins"] = btn_player_toggle.button_pressed
	_atualizar_squad()

# ==========================================
# ABA MEMBROS
# ==========================================
func _build_equip_ui() -> void:
	# Cria o painel de equipamento dentro de panel_membros (oculto por padrão)
	panel_equip = VBoxContainer.new()
	panel_equip.name = "PanelEquipMembro"
	panel_equip.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel_equip.size_flags_vertical   = Control.SIZE_EXPAND_FILL
	panel_equip.hide()
	panel_membros.add_child(panel_equip)

	# Cabeçalho
	var header_row = HBoxContainer.new()
	var lbl_titulo = Label.new()
	lbl_titulo.name = "LblEquipTitulo"
	lbl_titulo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header_row.add_child(lbl_titulo)
	var btn_fechar = Button.new()
	btn_fechar.text = "← Voltar"
	btn_fechar.pressed.connect(_close_equip_panel)
	header_row.add_child(btn_fechar)
	panel_equip.add_child(header_row)

	panel_equip.add_child(HSeparator.new())

	# Slots equipados
	var lbl_slots = Label.new()
	lbl_slots.text = "Equipado:"
	panel_equip.add_child(lbl_slots)

	var scroll_slots = ScrollContainer.new()
	scroll_slots.custom_minimum_size = Vector2(0, 160)
	equip_slots_box = VBoxContainer.new()
	equip_slots_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll_slots.add_child(equip_slots_box)
	panel_equip.add_child(scroll_slots)

	panel_equip.add_child(HSeparator.new())

	# Inventário disponível
	var lbl_inv = Label.new()
	lbl_inv.text = "Inventário (toque para equipar):"
	panel_equip.add_child(lbl_inv)

	var scroll_inv = ScrollContainer.new()
	scroll_inv.custom_minimum_size = Vector2(0, 140)
	equip_inv_box = VBoxContainer.new()
	equip_inv_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll_inv.add_child(equip_inv_box)
	panel_equip.add_child(scroll_inv)

func _open_equip_panel(member_id: String) -> void:
	equip_member_id = member_id
	lista_membros.hide()
	panel_equip.show()
	_atualizar_equip_panel()

func _close_equip_panel() -> void:
	equip_member_id = ""
	panel_equip.hide()
	lista_membros.show()
	_atualizar_membros()

func _atualizar_equip_panel() -> void:
	var mdata = GameData.get_member(equip_member_id)
	if mdata.is_empty():
		_close_equip_panel()
		return

	# Título
	var titulo = panel_equip.find_child("LblEquipTitulo", true, false) as Label
	if titulo:
		titulo.text = "%s — Equipamento" % mdata.get("nome", "?")

	# ── Slots equipados ──────────────────────────────────────
	for child in equip_slots_box.get_children():
		child.queue_free()

	const SLOT_ORDER = ["ARMA_DIR","ARMA_ESQ","CAPACETE","TORSO","LUVAS","BOTAS","BRINCOS","COLAR","ANEL_DIR","ANEL_ESQ"]
	const SLOT_NOMES = {
		"ARMA_DIR":"Arma D.", "ARMA_ESQ":"Mão Esq.", "CAPACETE":"Capacete",
		"TORSO":"Torso", "LUVAS":"Luvas", "BOTAS":"Botas",
		"BRINCOS":"Brincos", "COLAR":"Colar", "ANEL_DIR":"Anel D.", "ANEL_ESQ":"Anel E.",
	}

	var equipped: Dictionary = mdata.get("equipped", {})
	for slot in SLOT_ORDER:
		var item_id = equipped.get(slot, "")
		var row = HBoxContainer.new()

		var lbl_slot = Label.new()
		lbl_slot.text = SLOT_NOMES.get(slot, slot)
		lbl_slot.custom_minimum_size = Vector2(80, 0)
		row.add_child(lbl_slot)

		if item_id != "":
			var item = ItemDatabase.get_item(item_id)
			var lbl_item = Label.new()
			lbl_item.text = item.get("nome", item_id)
			lbl_item.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			row.add_child(lbl_item)

			var btn_deseq = Button.new()
			btn_deseq.text = "Tirar"
			var s = slot
			btn_deseq.pressed.connect(func(): _desequipar_membro_slot(s))
			row.add_child(btn_deseq)
		else:
			var lbl_vazio = Label.new()
			lbl_vazio.text = "—"
			lbl_vazio.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			lbl_vazio.modulate = Color(0.5, 0.5, 0.5)
			row.add_child(lbl_vazio)

		equip_slots_box.add_child(row)

	# ── Inventário ───────────────────────────────────────────
	for child in equip_inv_box.get_children():
		child.queue_free()

	if GameData.inventory.is_empty():
		var lbl = Label.new()
		lbl.text = "Inventário vazio."
		equip_inv_box.add_child(lbl)
	else:
		for item_id in GameData.inventory:
			var item = ItemDatabase.get_item(item_id)
			if item.is_empty():
				continue
			var row = HBoxContainer.new()

			var lbl_item = Label.new()
			lbl_item.text = "%s  [%s]" % [item.get("nome", item_id), item.get("tipo", "")]
			lbl_item.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			row.add_child(lbl_item)

			var btn_eq = Button.new()
			btn_eq.text = "Equipar"
			var iid = item_id
			btn_eq.pressed.connect(func(): _equipar_membro_item(iid))
			row.add_child(btn_eq)

			equip_inv_box.add_child(row)

func _equipar_membro_item(item_id: String) -> void:
	GameData.equipar_membro(equip_member_id, item_id)
	_atualizar_equip_panel()

func _desequipar_membro_slot(slot: String) -> void:
	GameData.desequipar_membro(equip_member_id, slot)
	_atualizar_equip_panel()

func _atualizar_membros() -> void:
	for child in lista_membros.get_children():
		child.queue_free()

	if GameData.members.is_empty():
		var lbl = Label.new()
		lbl.text = "Nenhum membro na guilda ainda.\nRecrute na aba 'Recrutar'."
		lista_membros.add_child(lbl)
		return

	for mdata in GameData.members:
		var mid  = mdata.get("id", "")
		var row = HBoxContainer.new()
		var injured = GameData.is_injured(mid)

		var lbl = Label.new()
		var info_str = "%s  [%s] Nv.%d  FOR:%d DES:%d INT:%d AGI:%d CON:%d" % [
			mdata.get("nome", "?"), mdata.get("rank", "F"), mdata.get("nivel", 1),
			mdata.get("forca", 5), mdata.get("destreza", 5),
			mdata.get("inteligencia", 5), mdata.get("agilidade", 5),
			mdata.get("constituicao", 5),
		]
		if injured:
			var secs = GameData.get_recovery_remaining(mid)
			var h    = int(secs / 3600.0)
			var m    = int(fmod(secs, 3600.0) / 60.0)
			info_str += "  ⚕ %dh%02dm" % [h, m]
		lbl.text = info_str
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		if injured:
			lbl.modulate = Color(1.0, 0.5, 0.5)
		row.add_child(lbl)

		var btn_equipar = Button.new()
		btn_equipar.text = "Equip"
		btn_equipar.pressed.connect(func(): _open_equip_panel(mid))
		row.add_child(btn_equipar)

		var btn_expulsar = Button.new()
		btn_expulsar.text = "X"
		btn_expulsar.pressed.connect(func(): _expulsar_membro(mid))
		row.add_child(btn_expulsar)

		lista_membros.add_child(row)

func _expulsar_membro(member_id: String) -> void:
	# Devolve equipamento para o inventário antes de expulsar
	var mdata = GameData.get_member(member_id)
	if not mdata.is_empty():
		var equipped: Dictionary = mdata.get("equipped", {})
		for slot in equipped:
			if equipped[slot] != "":
				GameData.inventory.append(equipped[slot])
	# Remove da formação
	var formation: Dictionary = GameData.squad.get("formation", {})
	formation.erase(member_id)
	GameData.squad["formation"] = formation
	if GameData.squad.get("leader_id", "") == member_id:
		GameData.squad["leader_id"] = ""
	GameData.remove_member(member_id)
	_atualizar_membros()

# ==========================================
# ABA RECRUTAR
# ==========================================
func _gerar_candidatos() -> void:
	candidatos = []
	for i in range(3):
		candidatos.append(_criar_candidato_aleatorio())
	if panel_recrutar != null and panel_recrutar.visible:
		_atualizar_candidatos()

func _atualizar_candidatos() -> void:
	for child in lista_candidatos.get_children():
		child.queue_free()

	var cheio = GameData.members.size() >= GameData.guild_max_members()

	for cdata in candidatos:
		var row = HBoxContainer.new()

		var lbl = Label.new()
		lbl.text = "%s  FOR:%d DES:%d INT:%d AGI:%d CON:%d" % [
			cdata.get("nome", "?"),
			cdata.get("forca", 5), cdata.get("destreza", 5),
			cdata.get("inteligencia", 5), cdata.get("agilidade", 5),
			cdata.get("constituicao", 5),
		]
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(lbl)

		var btn_contratar = Button.new()
		btn_contratar.text     = "Contratar (%d Den)" % CUSTO_RECRUTAMENTO
		btn_contratar.disabled = cheio or GameData.den < CUSTO_RECRUTAMENTO
		var cd = cdata
		btn_contratar.pressed.connect(func(): _contratar(cd))
		row.add_child(btn_contratar)

		lista_candidatos.add_child(row)

	if cheio:
		var aviso = Label.new()
		aviso.text = "Guilda cheia! Expulse um membro ou suba o nível da guilda."
		lista_candidatos.add_child(aviso)

func _contratar(cdata: Dictionary) -> void:
	if GameData.den < CUSTO_RECRUTAMENTO:
		return
	if GameData.add_member(cdata):
		GameData.den -= CUSTO_RECRUTAMENTO
		candidatos.erase(cdata)
		_atualizar_candidatos()
		print("Contratado: %s  -%d Den  (restam %d Den)" % [cdata.get("nome", "?"), CUSTO_RECRUTAMENTO, GameData.den])

# ==========================================
# GERADOR DE CANDIDATOS
# ==========================================
func _criar_candidato_aleatorio() -> Dictionary:
	var genero = "masculino" if randi() % 2 == 0 else "feminino"
	var nomes  = NOMES_MASC if genero == "masculino" else NOMES_FEM
	var nome   = nomes[randi() % nomes.size()]

	# Distribui 35 pontos: mínimo 3 em cada stat
	var stats  = {"forca": 3, "destreza": 3, "inteligencia": 3, "agilidade": 3, "constituicao": 3}
	var keys   = stats.keys()
	for _i in range(20):
		stats[keys[randi() % keys.size()]] += 1

	# Personalidade aleatória
	var pers = {}
	for attr in ["arraigo", "postura", "mira", "coesao", "tatica"]:
		pers[attr] = randi_range(-100, 100)

	var weapon_range = "long" if stats["destreza"] > stats["forca"] else "short"

	# Arma inicial baseada no perfil (DES > FOR = adaga, senão espada)
	var arma_inicial = "adaga_osso" if stats["destreza"] > stats["forca"] else "espada_ferro"

	return {
		"id":            "%d_%d" % [Time.get_ticks_msec(), randi()],
		"nome":          nome,
		"genero":        genero,
		"nivel":         1,
		"xp":            0,
		"forca":         stats["forca"],
		"destreza":      stats["destreza"],
		"inteligencia":  stats["inteligencia"],
		"agilidade":     stats["agilidade"],
		"constituicao":  stats["constituicao"],
		"personalidade": pers,
		"equipped":      {
			"CAPACETE": "", "TORSO": "", "LUVAS": "", "BOTAS": "",
			"BRINCOS": "", "COLAR": "",
			"ARMA_DIR": arma_inicial, "ARMA_ESQ": "", "ANEL_DIR": "", "ANEL_ESQ": "",
		},
		"hp_atual":      -1,
		"rank":          "F",
		"weapon_range":  weapon_range,
		"hp_base":       30,
		"mp_base":       10,
		"vel_base":      0.15,
	}

# ==========================================
# ABA STATUS DA GUILDA
# ==========================================
var _status_scroll: ScrollContainer = null

func _build_status_guild_ui() -> void:
	var vbox = VBoxContainer.new()
	vbox.name = "StatusVBox"
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox.size_flags_vertical   = Control.SIZE_EXPAND_FILL
	panel_status_guild.add_child(vbox)

	var scroll = ScrollContainer.new()
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical   = Control.SIZE_EXPAND_FILL
	_status_scroll = scroll

	var inner = VBoxContainer.new()
	inner.name = "StatusInner"
	inner.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(inner)
	vbox.add_child(scroll)

func _atualizar_status_guild() -> void:
	var inner = _status_scroll.get_node_or_null("StatusInner") as VBoxContainer
	if inner == null:
		return
	for child in inner.get_children():
		child.queue_free()

	# ── Cabeçalho da guilda ──────────────────────────────────
	_add_section(inner, "━━ GUILDA ━━")

	_add_row(inner, "Nível",   str(GameData.guild_level))
	_add_row(inner, "Fama",    str(GameData.guild_fame))
	_add_row(inner, "Ranking", "#%d" % GameData.guild_ranking)
	_add_row(inner, "Membros", "%d / %d" % [GameData.members.size(), GameData.guild_max_members()])
	_add_row(inner, "Den",     "%d Den" % GameData.den)

	inner.add_child(HSeparator.new())

	# ── Esquadrão ativo ──────────────────────────────────────
	_add_section(inner, "━━ ESQUADRÃO ━━")

	var power      = GameData.get_squad_power()
	var next_floor = GameData.highest_floor_unlocked
	var next_rank  = GameData.get_floor_rank(next_floor)
	var need_power = GameData.get_floor_min_power(next_floor)

	_add_row(inner, "Poder total",    str(power))
	_add_row(inner, "Próximo andar",  "Andar %d [%s]" % [next_floor, next_rank])
	_add_row(inner, "Poder necessário", str(need_power))

	var joins = GameData.squad.get("player_joins", true)
	_add_row(inner, "Jogador",  "Participando" if joins else "Modo Idle")
	_add_row(inner, "Rank",     "%s  [%s]" % [GameData.char_name, GameData.rank_jogador])

	inner.add_child(HSeparator.new())

	# ── Membros ──────────────────────────────────────────────
	_add_section(inner, "━━ MEMBROS ━━")

	var formation  = GameData.squad.get("formation", {})
	var leader_id  = GameData.squad.get("leader_id", "")

	if GameData.members.is_empty():
		var lbl = Label.new()
		lbl.text = "  Nenhum membro recrutado."
		lbl.modulate = Color(0.6, 0.6, 0.6)
		inner.add_child(lbl)
	else:
		for mdata in GameData.members:
			var mid    = mdata.get("id", "")
			var nome   = mdata.get("nome", "?")
			var rank   = mdata.get("rank", "F")
			var nivel  = mdata.get("nivel", 1)
			var max_hp = GameData._calc_member_max_hp(mdata)
			var hp_a   = mdata.get("hp_atual", -1)
			var hp_show = max_hp if hp_a <= 0 else hp_a

			var zona   = ""
			if mid == leader_id:
				zona = "Líder"
			elif formation.has(mid):
				zona = ZONE_LABELS.get(formation[mid], formation[mid])
			else:
				zona = "Fora do esquadrão"

			var row = HBoxContainer.new()

			# Rank badge colorido
			var lbl_rank = Label.new()
			lbl_rank.text = "[%s]" % rank
			lbl_rank.custom_minimum_size = Vector2(32, 0)
			lbl_rank.modulate = _rank_color(rank)
			row.add_child(lbl_rank)

			# Nome + nível
			var lbl_nome = Label.new()
			lbl_nome.text = "%s Nv.%d" % [nome, nivel]
			lbl_nome.custom_minimum_size = Vector2(120, 0)
			row.add_child(lbl_nome)

			# Barra de HP
			var hp_bar = ProgressBar.new()
			hp_bar.custom_minimum_size = Vector2(80, 18)
			hp_bar.max_value = max_hp
			hp_bar.value     = hp_show
			hp_bar.show_percentage = false
			var ratio = float(hp_show) / float(max_hp)
			if ratio > 0.6:
				hp_bar.modulate = Color.LIME_GREEN
			elif ratio > 0.25:
				hp_bar.modulate = Color.YELLOW
			else:
				hp_bar.modulate = Color.TOMATO
			row.add_child(hp_bar)

			# HP texto
			var lbl_hp = Label.new()
			lbl_hp.text = " %d/%d" % [hp_show, max_hp]
			lbl_hp.custom_minimum_size = Vector2(70, 0)
			row.add_child(lbl_hp)

			# Zona no esquadrão
			var lbl_zona = Label.new()
			lbl_zona.text = zona
			lbl_zona.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			lbl_zona.modulate = Color(0.7, 0.9, 0.7) if zona != "Fora do esquadrão" else Color(0.5, 0.5, 0.5)
			row.add_child(lbl_zona)

			inner.add_child(row)

	inner.add_child(HSeparator.new())

	# ── Torre ────────────────────────────────────────────────
	_add_section(inner, "━━ TORRE ━━")

	var cleared_count = GameData.floors_cleared.size()
	_add_row(inner, "Andares completos", "%d / 10" % cleared_count)
	_add_row(inner, "Andar mais alto",   "Andar %d" % (GameData.highest_floor_unlocked - 1 if GameData.highest_floor_unlocked > 1 else 1))

	var floor_row = HBoxContainer.new()
	for i in range(1, 11):
		var lbl = Label.new()
		lbl.text = "%d" % i
		lbl.custom_minimum_size = Vector2(36, 0)
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		if GameData.floors_cleared.get(str(i), false):
			lbl.modulate = Color.GOLD
			lbl.text = "★%d" % i
		elif i <= GameData.highest_floor_unlocked:
			lbl.modulate = Color.WHITE
		else:
			lbl.modulate = Color(0.3, 0.3, 0.3)
		floor_row.add_child(lbl)
	inner.add_child(floor_row)

func _add_section(parent: VBoxContainer, title: String) -> void:
	var lbl = Label.new()
	lbl.text = title
	lbl.modulate = Color(0.9, 0.8, 0.4)
	parent.add_child(lbl)

func _add_row(parent: VBoxContainer, label: String, value: String) -> void:
	var row = HBoxContainer.new()
	var lbl_k = Label.new()
	lbl_k.text = "  %s:" % label
	lbl_k.custom_minimum_size = Vector2(160, 0)
	lbl_k.modulate = Color(0.75, 0.75, 0.75)
	row.add_child(lbl_k)
	var lbl_v = Label.new()
	lbl_v.text = value
	row.add_child(lbl_v)
	parent.add_child(row)

func _rank_color(rank: String) -> Color:
	match rank:
		"F": return Color(0.7, 0.7, 0.7)
		"E": return Color(0.5, 0.8, 0.5)
		"D": return Color(0.4, 0.7, 1.0)
		"C": return Color(0.8, 0.5, 1.0)
		"B": return Color(1.0, 0.8, 0.2)
		"A": return Color(1.0, 0.5, 0.2)
		"S": return Color(1.0, 0.2, 0.2)
	return Color.WHITE

# ==========================================
# UTILITÁRIOS
# ==========================================
func _nome_membro(member_id: String) -> String:
	var m = GameData.get_member(member_id)
	return m.get("nome", "?") if not m.is_empty() else "?"

# ==========================================
# ABA MISSÕES
# ==========================================
func _build_missoes_ui() -> void:
	# O scroll da lista começa abaixo dos sprites de filtro do .tscn (rank ≈y99, categorias ≈y137)
	var vbox = VBoxContainer.new()
	vbox.name = "MissoesVBox"
	vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	vbox.offset_top = 162
	panel_missoes.add_child(vbox)

	# Lista de missões (scroll)
	_missoes_scroll = ScrollContainer.new()
	_missoes_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_missoes_scroll.size_flags_vertical   = Control.SIZE_EXPAND_FILL
	_missoes_lista = VBoxContainer.new()
	_missoes_lista.size_flags_horizontal  = Control.SIZE_EXPAND_FILL
	_missoes_scroll.add_child(_missoes_lista)
	vbox.add_child(_missoes_scroll)

	# Painel de detalhe (oculto por padrão)
	_detalhe_panel = VBoxContainer.new()
	_detalhe_panel.name = "DetalhePanel"
	_detalhe_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	_detalhe_panel.offset_top = 162
	_detalhe_panel.visible = false
	panel_missoes.add_child(_detalhe_panel)

func _setup_filtro_sprites() -> void:
	for node_name in FILTRO_SPRITE_MAP:
		var sp: Sprite2D = get_node_or_null("CanvasLayer/UI/PanelMissoes/" + node_name)
		if sp:
			_filtro_sprites[node_name] = sp
	_update_filtro_visuals()

func _filtro_color(filtro: String) -> Color:
	match filtro:
		"Ativas":    return Color(1.3, 1.1, 0.4)
		"Urgentes":  return Color(1.4, 0.35, 0.35)
		"Especiais": return Color(0.4, 1.1, 1.1)
		"Classe":    return Color(1.0, 0.5, 1.5)
	# ranks: usa _rank_color amplificado
	return _rank_color(filtro) * Color(1.4, 1.4, 1.4, 1.0)

func _update_filtro_visuals() -> void:
	for node_name in _filtro_sprites:
		var sp: Sprite2D = _filtro_sprites[node_name]
		var filter_val: String = FILTRO_SPRITE_MAP[node_name]
		var selected: bool = filter_val == _missoes_rank_filtro
		if selected:
			sp.modulate = _filtro_color(filter_val)
			sp.scale    = Vector2(2.25, 2.25)
		else:
			sp.modulate = Color(0.5, 0.5, 0.5, 1.0)
			sp.scale    = Vector2(2.0, 2.0)

func _atualizar_missoes() -> void:
	if _detalhe_panel and _detalhe_panel.visible:
		_detalhe_panel.hide()
		if _missoes_lista:
			_missoes_lista.get_parent().show()

	if _missoes_lista == null:
		return

	for child in _missoes_lista.get_children():
		child.queue_free()

	GameData.check_injuries()

	_update_filtro_visuals()

	var lista: Array
	match _missoes_rank_filtro:
		"Ativas":
			lista = []
			for entry in GameData.active_missions:
				var m = MissionDatabase.get_mission(entry.get("id", ""))
				if not m.is_empty():
					lista.append(m)
		"Urgentes":
			lista = []
			for rank in ["F","E","D","C","B","A","S"]:
				for m in MissionDatabase.get_missions_by_rank(rank):
					if m.get("urgente", false) or m.get("tipo", "") == "urgente":
						lista.append(m)
		"Especiais":
			lista = []
			for rank in ["F","E","D","C","B","A","S"]:
				for m in MissionDatabase.get_missions_by_rank(rank):
					if m.get("especial", false) or m.get("tipo", "") == "especial":
						lista.append(m)
		"Classe":
			lista = _get_promotion_missions_available()
		_:
			lista = MissionDatabase.get_missions_by_rank(_missoes_rank_filtro)

	if lista.is_empty():
		var lbl = Label.new()
		var label_filtro = _missoes_rank_filtro if _missoes_rank_filtro in ["Ativas","Urgentes","Especiais","Classe"] \
						   else "rank " + _missoes_rank_filtro
		lbl.text = "Nenhuma missão disponível (%s)." % label_filtro
		lbl.modulate = Color(0.6, 0.6, 0.6)
		_missoes_lista.add_child(lbl)
		return

	for mission in lista:
		var mid = mission.get("id", "")
		var is_active    = GameData.is_mission_active(mid)
		var is_completed = GameData.is_mission_completed(mid)
		var bs = GameData.battles_since_accept(mid) if is_active else 0
		var is_done = is_active and MissionDatabase.is_objective_met(mission, bs)

		var row = HBoxContainer.new()

		# Rank badge
		var lbl_rank = Label.new()
		lbl_rank.text = "[%s]" % mission.get("rank", "?")
		lbl_rank.custom_minimum_size = Vector2(32, 0)
		lbl_rank.modulate = _rank_color(mission.get("rank", "F"))
		row.add_child(lbl_rank)

		# Título
		var lbl_titulo = Label.new()
		lbl_titulo.text = mission.get("titulo", "?")
		lbl_titulo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		if is_completed:
			lbl_titulo.modulate = Color(0.5, 0.5, 0.5)
		elif is_done:
			lbl_titulo.modulate = Color(0.4, 1.0, 0.4)
		elif is_active:
			lbl_titulo.modulate = Color(1.0, 0.9, 0.4)
		row.add_child(lbl_titulo)

		# Status badge
		var status_lbl = Label.new()
		if is_completed:
			status_lbl.text = "✓ Concluída"
			status_lbl.modulate = Color(0.5, 0.5, 0.5)
		elif is_done:
			status_lbl.text = "★ Entregar"
			status_lbl.modulate = Color(0.4, 1.0, 0.4)
		elif is_active:
			status_lbl.text = "Em curso"
			status_lbl.modulate = Color(1.0, 0.9, 0.4)
		else:
			status_lbl.text = "Disponível"
		row.add_child(status_lbl)

		# Botão de detalhe
		var btn_ver = Button.new()
		btn_ver.text = "Ver"
		btn_ver.custom_minimum_size = Vector2(44, 0)
		var mv = mission
		btn_ver.pressed.connect(func(): _abrir_detalhe(mv))
		row.add_child(btn_ver)

		_missoes_lista.add_child(row)
		_missoes_lista.add_child(HSeparator.new())

func _abrir_detalhe(mission: Dictionary) -> void:
	_missao_detalhe_id = mission.get("id", "")
	_missoes_scroll.hide()

	for child in _detalhe_panel.get_children():
		child.queue_free()
	_detalhe_panel.show()

	var mid = mission.get("id", "")
	var is_active    = GameData.is_mission_active(mid)
	var is_completed = GameData.is_mission_completed(mid)
	var bs           = GameData.battles_since_accept(mid) if is_active else 0
	var is_done      = is_active and MissionDatabase.is_objective_met(mission, bs)

	# Botão voltar
	var btn_back = Button.new()
	btn_back.text = "← Voltar"
	btn_back.pressed.connect(func():
		_detalhe_panel.hide()
		_missoes_scroll.show()
	)
	_detalhe_panel.add_child(btn_back)

	# Cabeçalho
	var hdr = HBoxContainer.new()
	var lbl_rank = Label.new()
	lbl_rank.text = "[Rank %s]  " % mission.get("rank", "?")
	lbl_rank.modulate = _rank_color(mission.get("rank", "F"))
	hdr.add_child(lbl_rank)
	var lbl_titulo = Label.new()
	lbl_titulo.text = mission.get("titulo", "?")
	lbl_titulo.add_theme_font_size_override("font_size", 16)
	hdr.add_child(lbl_titulo)
	_detalhe_panel.add_child(hdr)

	_detalhe_panel.add_child(HSeparator.new())

	# História
	var scroll_hist = ScrollContainer.new()
	scroll_hist.custom_minimum_size = Vector2(0, 180)
	var lbl_hist = Label.new()
	lbl_hist.text = mission.get("historia", "")
	lbl_hist.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl_hist.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl_hist.add_theme_font_size_override("font_size", 13)
	lbl_hist.modulate = Color(0.9, 0.85, 0.75)
	scroll_hist.add_child(lbl_hist)
	_detalhe_panel.add_child(scroll_hist)

	_detalhe_panel.add_child(HSeparator.new())

	# Objetivo + Progresso
	var obj = mission.get("objetivo", {})
	var lbl_obj = Label.new()
	lbl_obj.text = "Objetivo: %s" % obj.get("desc", "?")
	lbl_obj.modulate = Color(0.8, 0.9, 1.0)
	_detalhe_panel.add_child(lbl_obj)

	if is_active:
		var prog_lbl = Label.new()
		match obj.get("tipo", ""):
			"win_battles":
				var qty = obj.get("qty", 1)
				prog_lbl.text = "Progresso: %d / %d batalhas" % [mini(bs, qty), qty]
			"collect":
				var qty  = obj.get("qty", 1)
				var have = GameData.inventory.count(obj.get("item_id", ""))
				prog_lbl.text = "Progresso: %d / %d itens no inventário" % [mini(have, qty), qty]
			"clear_floor":
				var done = GameData.floors_cleared.get(str(obj.get("floor", 0)), false)
				prog_lbl.text = "Progresso: %s" % ("Andar limpo! ✓" if done else "Não concluído")
		prog_lbl.modulate = Color.LIME_GREEN if is_done else Color.YELLOW
		_detalhe_panel.add_child(prog_lbl)

	# Recompensa
	var r = mission.get("recompensa", {})
	var recomp_parts = []
	if r.get("den", 0) > 0:
		recomp_parts.append("%d Den" % r["den"])
	if r.get("xp", 0) > 0:
		recomp_parts.append("%d XP" % r["xp"])
	for item_id in r.get("items", []):
		var item = ItemDatabase.get_item(item_id)
		recomp_parts.append(item.get("nome", item_id) if not item.is_empty() else item_id)
	var lbl_recomp = Label.new()
	lbl_recomp.text = "Recompensa: %s" % (", ".join(recomp_parts) if not recomp_parts.is_empty() else "—")
	lbl_recomp.modulate = Color(1.0, 0.85, 0.3)
	_detalhe_panel.add_child(lbl_recomp)

	_detalhe_panel.add_child(HSeparator.new())

	# Botões de ação
	if is_completed:
		var lbl_done = Label.new()
		lbl_done.text = "Missão concluída."
		lbl_done.modulate = Color(0.5, 0.5, 0.5)
		_detalhe_panel.add_child(lbl_done)
	elif is_done:
		var btn_entregar = Button.new()
		btn_entregar.text = "Entregar Missão"
		btn_entregar.modulate = Color(0.4, 1.0, 0.4)
		btn_entregar.pressed.connect(func(): _entregar_missao(mission))
		_detalhe_panel.add_child(btn_entregar)
	elif is_active:
		var lbl_em_curso = Label.new()
		lbl_em_curso.text = "Missão em andamento..."
		lbl_em_curso.modulate = Color(1.0, 0.9, 0.4)
		_detalhe_panel.add_child(lbl_em_curso)
	else:
		var btn_row = HBoxContainer.new()
		var btn_aceitar = Button.new()
		btn_aceitar.text = "Aceitar"
		btn_aceitar.pressed.connect(func(): _aceitar_missao(mission))
		btn_row.add_child(btn_aceitar)
		var btn_recusar = Button.new()
		btn_recusar.text = "Recusar"
		btn_recusar.pressed.connect(func():
			_detalhe_panel.hide()
			_missoes_scroll.show()
		)
		btn_row.add_child(btn_recusar)
		_detalhe_panel.add_child(btn_row)

func _aceitar_missao(mission: Dictionary) -> void:
	var mid = mission.get("id", "")
	if mission.get("tipo", "") == "promocao":
		GameData.accept_mission(mid)
	else:
		GameData.accept_mission(mid)
	_abrir_detalhe(mission)

func _entregar_missao(mission: Dictionary) -> void:
	var mid = mission.get("id", "")
	var bs  = GameData.battles_since_accept(mid)

	# Verifica objetivo (including weapon_required check)
	var obj = mission.get("objetivo", {})
	var met = MissionDatabase.is_objective_met(mission, bs)
	if obj.get("weapon_required", "") != "":
		# Also check player currently has that weapon class equipped
		var weapon_id = GameData.equipped.get("ARMA_DIR", "")
		var weapon_class = ItemDatabase.get_weapon_class(weapon_id)
		if weapon_class != obj.get("weapon_required", ""):
			met = false
	if not met:
		return

	MissionDatabase.consume_collect_items(mission)

	if mission.get("tipo", "") == "promocao":
		var wclass = mission.get("weapon_class", "")
		if wclass != "":
			GameData.promote_weapon_class(wclass)
			# Clear promo_ready flag
			var pdata = GameData.weapon_proficiency.get(wclass, {})
			pdata.erase("promo_ready")
	else:
		MissionDatabase.apply_reward(mission)

	# Also apply reward for promotion missions
	if mission.get("tipo", "") == "promocao":
		MissionDatabase.apply_reward(mission)

	GameData.complete_mission(mid)
	GameData.save()
	_detalhe_panel.hide()
	_missoes_scroll.show()
	_atualizar_missoes()

func _get_promotion_missions_available() -> Array:
	var result: Array = []
	for wclass in GameData.weapon_proficiency:
		var data = GameData.weapon_proficiency[wclass]
		if data.get("promo_ready", false) or data.get("tier", 0) == 0 and data.get("level", 0) >= 9:
			var cdata = ProficiencyDatabase.WEAPON_CLASSES.get(wclass, {})
			var tier  = data.get("tier", 0)
			var tiers = cdata.get("tiers", [])
			if tier < tiers.size():
				var mission_id = tiers[tier].get("promo_mission", "")
				if mission_id != "":
					var m = ProficiencyDatabase.PROMOTION_MISSIONS.get(mission_id, {})
					if not m.is_empty():
						result.append(m)
	return result

# ==========================================
# BOTÕES RETRÁTEIS DE ABA
# ==========================================
func _set_side_tabs_hidden(hidden: bool) -> void:
	for i in _side_nodes.size():
		var sp: Sprite2D = _side_nodes[i]
		if sp == null:
			continue
		if hidden:
			if _side_tweens[i]:
				_side_tweens[i].kill()
				_side_tweens[i] = null
			sp.position.x      = _RIGHT_HIDDEN_X if GUILD_SIDE_INFOS[i].right else _LEFT_HIDDEN_X
			sp.visible         = false
			_side_expanded[i]  = false
		else:
			sp.visible = true
			# visual ativo é refeito por _update_side_active_visuals logo em seguida

func _setup_side_buttons() -> void:
	var hover_shader: Shader = load("res://Sprites/Shaders/sprite_outline_hover.gdshader")
	var glow_shader:  Shader = load("res://Sprites/Shaders/panel_glow.gdshader")

	# Shader no Den2 / Voltar
	var den2: Sprite2D = get_node_or_null("CanvasLayer/UI/Voltar")
	if den2 == null:
		den2 = get_node_or_null("CanvasLayer/UI/Den2")
	if den2:
		var mat := ShaderMaterial.new()
		mat.shader = hover_shader
		den2.material = mat
		_voltar_mat = mat
		# Glow no Icon2 do Den2 também
		var v_icon2: Sprite2D = den2.get_node_or_null("Icon2")
		if v_icon2:
			var gmat := ShaderMaterial.new()
			gmat.shader = glow_shader
			v_icon2.material = gmat

	for i in GUILD_SIDE_INFOS.size():
		var info = GUILD_SIDE_INFOS[i]
		var sp: Sprite2D = get_node_or_null("CanvasLayer/UI/" + info.node)
		_side_nodes.append(sp)
		_side_tweens.append(null)
		_side_expanded.append(false)

		if sp == null:
			_side_mats.append(null)
			continue

		sp.position.x = _RIGHT_HIDDEN_X if info.right else _LEFT_HIDDEN_X

		# Outline hover shader no Back_N
		var mat := ShaderMaterial.new()
		mat.shader = hover_shader
		sp.material = mat
		_side_mats.append(mat)

		# Glow suave no Icon2 (painel de fundo)
		var icon2: Sprite2D = sp.get_node_or_null("Icon2")
		if icon2:
			var gmat := ShaderMaterial.new()
			gmat.shader = glow_shader
			icon2.material = gmat

func _side_rect(sp: Sprite2D) -> Rect2:
	return Rect2(sp.position.x, sp.position.y, _SIDE_W, _SIDE_H)

func _check_side_hover(mpos: Vector2) -> void:
	for i in _side_nodes.size():
		var sp = _side_nodes[i]
		if sp == null or not sp.visible:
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
	var target_x: float = _RIGHT_REVEALED_X if GUILD_SIDE_INFOS[i].right else _LEFT_REVEALED_X
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(sp, "position:x",    target_x,             0.25)\
		.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tw.tween_property(sp, "self_modulate", Color(1.3, 1.3, 1.3), 0.15)
	_side_tweens[i] = tw
	if _side_mats[i]:
		_side_mats[i].set_shader_parameter("hover", 1.0)

func _collapse_side(i: int) -> void:
	_side_expanded[i] = false
	var sp: Sprite2D = _side_nodes[i]
	if _side_tweens[i]:
		_side_tweens[i].kill()
	var hidden_x: float = _RIGHT_HIDDEN_X if GUILD_SIDE_INFOS[i].right else _LEFT_HIDDEN_X
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(sp, "position:x",    hidden_x,   0.2)\
		.set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_CUBIC)
	# Se este botão é o tab ativo, mantém brilho suave ao recolher; senão apaga
	var idle_modulate = Color(1.1, 1.05, 0.7) if GUILD_SIDE_INFOS[i].action == _aba_atual \
						else Color.WHITE
	tw.tween_property(sp, "self_modulate", idle_modulate, 0.2)
	_side_tweens[i] = tw
	# Shader: mantém glow baixo se for o tab ativo
	if _side_mats[i]:
		_side_mats[i].set_shader_parameter("hover", 0.4 if GUILD_SIDE_INFOS[i].action == _aba_atual else 0.0)

# Atualiza o visual de todos os botões de aba para refletir qual está ativo
func _update_side_active_visuals() -> void:
	for i in _side_nodes.size():
		var sp = _side_nodes[i]
		if sp == null or _side_expanded[i]:
			continue
		var is_active = GUILD_SIDE_INFOS[i].action == _aba_atual
		sp.self_modulate = Color(1.1, 1.05, 0.7) if is_active else Color.WHITE
		if _side_mats[i]:
			_side_mats[i].set_shader_parameter("hover", 0.4 if is_active else 0.0)

func _check_voltar_hover(mpos: Vector2) -> void:
	var den2: Sprite2D = get_node_or_null("CanvasLayer/UI/Voltar")
	if den2 == null:
		den2 = get_node_or_null("CanvasLayer/UI/Den2")
	if den2 == null:
		return
	var rect := Rect2(den2.position.x, den2.position.y,
					  94.0 * den2.scale.x, 22.0 * den2.scale.y)
	var hovered := rect.has_point(mpos)
	if _voltar_mat:
		_voltar_mat.set_shader_parameter("hover", 1.0 if hovered else 0.0)
	den2.self_modulate = Color(1.35, 1.3, 1.0) if hovered else Color.WHITE

# ==========================================
# SPRITES INTERATIVOS DO SALÃO
# (mesmo sistema de hit-detection do CityMap)
# ==========================================
func _setup_guild_sprites() -> void:
	var shader: Shader = load("res://Sprites/Shaders/sprite_outline_hover.gdshader")
	for sname in GUILD_SPRITE_ACTIONS:
		var sp: Sprite2D = get_node_or_null("CanvasLayer/Guild/" + sname)
		if sp == null:
			continue
		var mat := ShaderMaterial.new()
		mat.shader = shader
		sp.material = mat
		_guild_shader_mats[sname] = mat

		var img: Image = Image.load_from_file("res://Sprites/Map/GuildHall/" + sname + ".png")
		if img == null and sp.texture:
			img = sp.texture.get_image()
		if img:
			_guild_images[sname] = img

	_guild_tooltip = Label.new()
	_guild_tooltip.add_theme_font_size_override("font_size", 13)
	_guild_tooltip.visible = false
	$CanvasLayer/UI.add_child(_guild_tooltip)

func _input(event: InputEvent) -> void:
	if event is InputEventMouse:
		var mpos: Vector2 = event.position

		# Botões retráteis de aba
		_check_side_hover(mpos)

		# Hover no Den2 (Voltar)
		_check_voltar_hover(mpos)

		if event is InputEventMouseButton \
				and event.pressed \
				and event.button_index == MOUSE_BUTTON_LEFT:
			for i in _side_nodes.size():
				if not _side_expanded[i]:
					continue
				var sp = _side_nodes[i]
				if sp == null or not sp.visible:
					continue
				if _side_rect(sp).has_point(mpos):
					_mudar_aba(GUILD_SIDE_INFOS[i].action)
					return

		# Sprites interativos do salão
		var hit: String = _guild_sprite_at(mpos)

		if hit != _guild_hovered:
			_set_guild_hover(_guild_hovered, false)
			_set_guild_hover(hit, true)
			_guild_hovered = hit

		if _guild_tooltip:
			if hit != "":
				_guild_tooltip.text     = GUILD_SPRITE_LABELS.get(hit, "")
				_guild_tooltip.position = mpos + Vector2(14, -22)
				_guild_tooltip.visible  = true
			else:
				_guild_tooltip.visible = false

		if event is InputEventMouseButton \
				and event.pressed \
				and event.button_index == MOUSE_BUTTON_LEFT:
			# Filtros de missões (sprites 08–18 no PanelMissoes)
			if panel_missoes.visible:
				for node_name in _filtro_sprites:
					var fsp: Sprite2D = _filtro_sprites[node_name]
					var local = fsp.get_global_transform().affine_inverse() * mpos
					if fsp.get_rect().has_point(local):
						_missoes_rank_filtro = FILTRO_SPRITE_MAP[node_name]
						_missao_detalhe_id   = ""
						_atualizar_missoes()
						return

			if hit != "":
				var action = GUILD_SPRITE_ACTIONS.get(hit, "")
				if action != "":
					_mudar_aba(action)

	elif event is InputEventScreenTouch and event.pressed:
		var tpos: Vector2 = event.position

		# Botões retráteis — um toque navega diretamente
		for i in _side_nodes.size():
			var sp = _side_nodes[i]
			if sp == null:
				continue
			if _side_rect(sp).has_point(tpos):
				_mudar_aba(GUILD_SIDE_INFOS[i].action)
				return

		# Filtros de missões (sprites 08–18 no PanelMissoes)
		if panel_missoes.visible:
			for node_name in _filtro_sprites:
				var fsp: Sprite2D = _filtro_sprites[node_name]
				var local = fsp.get_global_transform().affine_inverse() * tpos
				if fsp.get_rect().has_point(local):
					_missoes_rank_filtro = FILTRO_SPRITE_MAP[node_name]
					_missao_detalhe_id   = ""
					_atualizar_missoes()
					return

		# Sprites interativos do salão
		var hit = _guild_sprite_at(tpos)
		if hit != "":
			var action = GUILD_SPRITE_ACTIONS.get(hit, "")
			if action != "":
				_mudar_aba(action)

func _set_guild_hover(sname: String, on: bool) -> void:
	if sname == "":
		return
	var sp: Sprite2D = get_node_or_null("CanvasLayer/Guild/" + sname)
	if sp:
		sp.self_modulate = Color(1.35, 1.35, 1.35) if on else Color.WHITE
	if _guild_shader_mats.has(sname):
		_guild_shader_mats[sname].set_shader_parameter("hover", 1.0 if on else 0.0)

func _guild_sprite_at(screen_pos: Vector2) -> String:
	for sname in GUILD_SPRITE_ACTIONS:
		var sp: Sprite2D = get_node_or_null("CanvasLayer/Guild/" + sname)
		if sp == null or not sp.visible:
			continue

		var local: Vector2 = sp.get_global_transform().affine_inverse() * screen_pos
		var rect:  Rect2   = sp.get_rect()
		if not rect.has_point(local):
			continue

		if _guild_images.has(sname):
			var img: Image = _guild_images[sname]
			var uv:  Vector2 = (local - rect.position) / rect.size
			var px:  Vector2i = Vector2i(
				int(uv.x * img.get_width()),
				int(uv.y * img.get_height())
			)
			px = px.clamp(Vector2i.ZERO, Vector2i(img.get_width() - 1, img.get_height() - 1))
			if img.get_pixelv(px).a < 0.01:
				continue

		return sname
	return ""

func _on_voltar() -> void:
	if _aba_atual != "squad":
		_mudar_aba("squad")
	else:
		GameData.save()
		get_tree().change_scene_to_file("res://Scenes/CityMap.tscn")
