extends Node2D

# ── Slot labels para exibição ──────────────────────────────────────────────
const SLOT_LABELS: Dictionary = {
	"ARMA_DIR": "Arma Dir.", "ARMA_ESQ": "Arma Esq./Escudo",
	"CAPACETE": "Capacete",  "TORSO":    "Peitoral",
	"LUVAS":    "Luvas",     "BOTAS":    "Botas",
	"COLAR":    "Colar",     "ANEL_DIR": "Anel Dir.",
	"ANEL_ESQ": "Anel Esq.", "BRINCOS":  "Brincos",
}

const BUY_FILTERS := [
	["armas",     "Armas"],
	["escudos",   "Escudos"],
	["armaduras", "Armaduras"],
	["acessorios","Acessórios"],
	["materiais", "Materiais"],
]

const EQUIP_TIPOS := {
	"armas":      ["ARMA_DIR"],
	"escudos":    ["ARMA_ESQ"],
	"armaduras":  ["CAPACETE","TORSO","LUVAS","BOTAS"],
	"acessorios": ["COLAR","ANEL_DIR","ANEL_ESQ","BRINCOS"],
}

# ── Referências UI ─────────────────────────────────────────────────────────
var _den_label:  Label   = null
var _aviso:      Label   = null
var _ui:         Control = null

# Tabs
var _panel_comprar:    Control = null
var _panel_fabricar:   Control = null
var _panel_fortificar: Control = null

# Comprar
var _buy_filter:     String       = "armas"
var _buy_list:       VBoxContainer = null
var _buy_filter_btns: Array        = []

# Fabricar
var _fab_cat:        String  = ""
var _fab_panel_cat:  Control = null
var _fab_panel_sub:  Control = null
var _fab_panel_itens: Control = null
var _fab_resultado:  Control = null

# Fortificar
var _fort_equip_vbox: VBoxContainer = null
var _fort_mat_vbox:   VBoxContainer = null
var _fort_preview:    Control        = null
var _fort_confirm:    Button         = null
var _fort_equip_slot: String         = ""
var _fort_mat_id:     String         = ""
var _fort_equip_btns: Dictionary     = {}
var _fort_mat_btns:   Dictionary     = {}

# ==========================================================================
func _ready() -> void:
	_ui = $CanvasLayer/UI

	# Header
	var header := HBoxContainer.new()
	header.position = Vector2(4, 4)
	_ui.add_child(header)

	var title := Label.new()
	title.text = "Forja"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_font_size_override("font_size", 20)
	header.add_child(title)

	_den_label = Label.new()
	_den_label.add_theme_font_size_override("font_size", 14)
	header.add_child(_den_label)

	# Tabs
	var tab_bar := HBoxContainer.new()
	tab_bar.position = Vector2(0, 36)
	tab_bar.custom_minimum_size = Vector2(480, 38)
	_ui.add_child(tab_bar)

	for tinfo: Array in [["comprar","Comprar"],["fabricar","Fabricar"],["fortificar","Fortificar"]]:
		var btn := Button.new()
		btn.text = tinfo[1]
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var tid: String = tinfo[0]
		btn.pressed.connect(func(): _switch_tab(tid))
		tab_bar.add_child(btn)

	# Aviso
	_aviso = Label.new()
	_aviso.position = Vector2(8, 76)
	_aviso.custom_minimum_size = Vector2(464, 26)
	_aviso.add_theme_color_override("font_color", Color.YELLOW)
	_aviso.add_theme_font_size_override("font_size", 12)
	_ui.add_child(_aviso)

	# Painéis de conteúdo
	_panel_comprar    = _build_comprar()
	_panel_fabricar   = _build_fabricar()
	_panel_fortificar = _build_fortificar()

	# Botão voltar
	var btn_voltar := Button.new()
	btn_voltar.text = "← Cidade"
	btn_voltar.position = Vector2(8, 810)
	btn_voltar.custom_minimum_size = Vector2(464, 36)
	btn_voltar.pressed.connect(_on_voltar)
	_ui.add_child(btn_voltar)

	_switch_tab("comprar")

# --------------------------------------------------------------------------
func _switch_tab(tab: String) -> void:
	_panel_comprar.visible    = (tab == "comprar")
	_panel_fabricar.visible   = (tab == "fabricar")
	_panel_fortificar.visible = (tab == "fortificar")
	_aviso.text = ""
	_den_label.text = "%d Den" % GameData.den
	match tab:
		"comprar":    _refresh_comprar()
		"fabricar":   _fab_go_cat()
		"fortificar": _refresh_fort()

# ==========================================================================
# ABA COMPRAR
# ==========================================================================
func _build_comprar() -> Control:
	var panel := VBoxContainer.new()
	panel.position = Vector2(0, 104)
	panel.custom_minimum_size = Vector2(480, 700)
	_ui.add_child(panel)

	var filter_row := HBoxContainer.new()
	panel.add_child(filter_row)
	for f: Array in BUY_FILTERS:
		var btn := Button.new()
		btn.text = f[1]
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.add_theme_font_size_override("font_size", 11)
		var fid: String = f[0]
		btn.pressed.connect(func(): _set_buy_filter(fid))
		filter_row.add_child(btn)
		_buy_filter_btns.append(btn)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	panel.add_child(scroll)

	_buy_list = VBoxContainer.new()
	_buy_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(_buy_list)

	return panel

func _set_buy_filter(f: String) -> void:
	_buy_filter = f
	_refresh_comprar()

func _refresh_comprar() -> void:
	_den_label.text = "%d Den" % GameData.den
	for i in range(_buy_filter_btns.size()):
		_buy_filter_btns[i].modulate = Color.WHITE if BUY_FILTERS[i][0] == _buy_filter else Color(0.55, 0.55, 0.55)
	for c in _buy_list.get_children():
		c.queue_free()

	for item_id in ItemDatabase.ITEMS:
		var item = ItemDatabase.ITEMS[item_id]
		if not _buy_matches(item):
			continue
		var preco = item.get("preco", 0)
		var row   := HBoxContainer.new()

		var lbl := Label.new()
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lbl.text = item.get("nome", "?")
		_color_item_label(lbl, item)
		row.add_child(lbl)

		var lbl_p := Label.new()
		lbl_p.text = "%d Den " % preco
		lbl_p.add_theme_font_size_override("font_size", 12)
		row.add_child(lbl_p)

		var btn := Button.new()
		btn.text     = "Comprar"
		btn.disabled = GameData.den < preco
		var iid: String = item_id
		btn.pressed.connect(func(): _comprar(iid))
		row.add_child(btn)

		_buy_list.add_child(row)

func _buy_matches(item: Dictionary) -> bool:
	var tipo = item.get("tipo", "")
	if _buy_filter == "materiais":
		return tipo in ["material", "material_fort"]
	var tipos_validos: Array = EQUIP_TIPOS.get(_buy_filter, [])
	return tipo in tipos_validos

func _comprar(item_id: String) -> void:
	var item  = ItemDatabase.get_item(item_id)
	var preco = item.get("preco", 0)
	if GameData.den < preco:
		_aviso.text = "Den insuficiente!"
		return
	GameData.den -= preco
	GameData.inventory.append(item_id)
	_aviso.text = "Comprado: %s" % item.get("nome", "?")
	_refresh_comprar()

# ==========================================================================
# ABA FABRICAR
# ==========================================================================
func _build_fabricar() -> Control:
	var panel := Control.new()
	panel.position = Vector2(0, 104)
	panel.custom_minimum_size = Vector2(480, 700)
	_ui.add_child(panel)

	_fab_panel_cat = VBoxContainer.new()
	_fab_panel_cat.custom_minimum_size = Vector2(480, 0)
	panel.add_child(_fab_panel_cat)

	_fab_panel_sub = VBoxContainer.new()
	_fab_panel_sub.custom_minimum_size = Vector2(480, 0)
	panel.add_child(_fab_panel_sub)

	_fab_panel_itens = VBoxContainer.new()
	_fab_panel_itens.custom_minimum_size = Vector2(480, 700)
	panel.add_child(_fab_panel_itens)

	_fab_resultado = VBoxContainer.new()
	_fab_resultado.custom_minimum_size = Vector2(480, 0)
	panel.add_child(_fab_resultado)

	return panel

func _fab_go_cat() -> void:
	_fab_cat = ""
	_fab_panel_cat.visible   = true
	_fab_panel_sub.visible   = false
	_fab_panel_itens.visible = false
	_fab_resultado.visible   = false

	for c in _fab_panel_cat.get_children(): c.queue_free()

	var lbl := Label.new()
	lbl.text = "Escolha a categoria:"
	lbl.add_theme_font_size_override("font_size", 15)
	_fab_panel_cat.add_child(lbl)

	for cat_id in CraftDatabase.CATEGORIAS:
		var cat = CraftDatabase.CATEGORIAS[cat_id]
		var btn := Button.new()
		btn.text = cat["label"]
		btn.custom_minimum_size = Vector2(464, 52)
		var cid: String = cat_id
		btn.pressed.connect(func(): _fab_go_sub(cid))
		_fab_panel_cat.add_child(btn)

func _fab_go_sub(cat_id: String) -> void:
	_fab_cat = cat_id
	_fab_panel_cat.visible   = false
	_fab_panel_sub.visible   = true
	_fab_panel_itens.visible = false
	_fab_resultado.visible   = false

	for c in _fab_panel_sub.get_children(): c.queue_free()

	var cat = CraftDatabase.CATEGORIAS[cat_id]
	var lbl := Label.new()
	lbl.text = cat["label"] + "  —  escolha o tipo:"
	lbl.add_theme_font_size_override("font_size", 15)
	_fab_panel_sub.add_child(lbl)

	for sub_id in cat["subtipos"]:
		var sub_label: String = cat["subtipos"][sub_id]
		var btn := Button.new()
		btn.text = sub_label
		btn.custom_minimum_size = Vector2(464, 48)
		var sid: String = sub_id
		btn.pressed.connect(func(): _fab_go_itens(sid))
		_fab_panel_sub.add_child(btn)

	var btn_back := Button.new()
	btn_back.text = "← Categorias"
	btn_back.pressed.connect(_fab_go_cat)
	_fab_panel_sub.add_child(btn_back)

func _fab_go_itens(sub_id: String) -> void:
	_fab_panel_cat.visible   = false
	_fab_panel_sub.visible   = false
	_fab_panel_itens.visible = true
	_fab_resultado.visible   = false

	for c in _fab_panel_itens.get_children(): c.queue_free()

	var cat       = CraftDatabase.CATEGORIAS[_fab_cat]
	var sub_label: String = cat["subtipos"][sub_id]

	var header_lbl := Label.new()
	header_lbl.text = sub_label
	header_lbl.add_theme_font_size_override("font_size", 15)
	_fab_panel_itens.add_child(header_lbl)

	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(480, 580)
	_fab_panel_itens.add_child(scroll)

	var vbox := VBoxContainer.new()
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(vbox)

	var recipes = CraftDatabase.get_recipes_for_subtype(_fab_cat, sub_id)
	if recipes.is_empty():
		var el := Label.new()
		el.text = "Nenhuma receita disponível."
		vbox.add_child(el)

	for item_id: String in recipes:
		var item     = ItemDatabase.get_item(item_id)
		var recipe   = CraftDatabase.get_recipe(item_id)
		var can_craft = CraftDatabase.has_materials(item_id)

		var card := PanelContainer.new()
		var cv   := VBoxContainer.new()
		card.add_child(cv)

		var nome_lbl := Label.new()
		nome_lbl.text = item.get("nome", "?")
		nome_lbl.add_theme_font_size_override("font_size", 14)
		cv.add_child(nome_lbl)

		var mat_row := HBoxContainer.new()
		for mat: Dictionary in recipe.get("materiais", []):
			var mat_item  = ItemDatabase.get_item(mat["item_id"])
			var qty_tem   = GameData.inventory.count(mat["item_id"])
			var ml := Label.new()
			ml.text     = "%s %d/%d  " % [mat_item.get("nome", mat["item_id"]), qty_tem, mat["qty"]]
			ml.modulate = Color.LIME_GREEN if qty_tem >= mat["qty"] else Color.TOMATO
			ml.add_theme_font_size_override("font_size", 11)
			mat_row.add_child(ml)
		cv.add_child(mat_row)

		var btn_fab := Button.new()
		btn_fab.text     = "Fabricar" if can_craft else "Materiais insuficientes"
		btn_fab.disabled = not can_craft
		var iid: String  = item_id
		btn_fab.pressed.connect(func(): _fabricar(iid, sub_id))
		cv.add_child(btn_fab)

		vbox.add_child(card)

	var btn_back := Button.new()
	btn_back.text = "← Tipos"
	btn_back.pressed.connect(func(): _fab_go_sub(_fab_cat))
	_fab_panel_itens.add_child(btn_back)

func _fabricar(item_id: String, sub_id: String) -> void:
	if not CraftDatabase.has_materials(item_id):
		_aviso.text = "Materiais insuficientes!"
		return

	CraftDatabase.consume_materials(item_id)
	GameData.inventory.append(item_id)

	var item = ItemDatabase.get_item(item_id)
	_fab_panel_itens.visible = false
	_fab_resultado.visible   = true

	for c in _fab_resultado.get_children(): c.queue_free()

	var lines: Array = ["✓  Fabricado com sucesso!\n"]
	lines.append("  %s\n" % item.get("nome", "?"))
	if item.get("ataque", 0) > 0: lines.append("  ATQ:  %d\n" % item["ataque"])
	if item.get("defesa", 0) > 0: lines.append("  DEF:  %d\n" % item["defesa"])
	if item.get("peso",   0) > 0: lines.append("  Peso: %d\n" % item["peso"])
	lines.append("\nItem adicionado ao inventário.")

	var res_lbl := Label.new()
	res_lbl.text = "".join(lines)
	res_lbl.add_theme_font_size_override("font_size", 14)
	_fab_resultado.add_child(res_lbl)

	var btn_mais := Button.new()
	btn_mais.text = "Fabricar mais"
	btn_mais.pressed.connect(func(): _fab_go_itens(sub_id))
	_fab_resultado.add_child(btn_mais)

	var btn_cat := Button.new()
	btn_cat.text = "← Categorias"
	btn_cat.pressed.connect(_fab_go_cat)
	_fab_resultado.add_child(btn_cat)

# ==========================================================================
# ABA FORTIFICAR
# ==========================================================================
func _build_fortificar() -> Control:
	var panel := VBoxContainer.new()
	panel.position = Vector2(0, 104)
	panel.custom_minimum_size = Vector2(480, 700)
	_ui.add_child(panel)

	var instr := Label.new()
	instr.text = "Selecione um item equipado (esq.) e um material (dir.)."
	instr.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	instr.add_theme_font_size_override("font_size", 11)
	instr.custom_minimum_size = Vector2(480, 0)
	panel.add_child(instr)

	var split := HSplitContainer.new()
	split.size_flags_vertical = Control.SIZE_EXPAND_FILL
	split.split_offset = 210
	panel.add_child(split)

	# Esquerda — equipados
	var lv := VBoxContainer.new()
	lv.custom_minimum_size = Vector2(210, 0)
	split.add_child(lv)

	var lbl_e := Label.new()
	lbl_e.text = "Item equipado:"
	lbl_e.add_theme_font_size_override("font_size", 12)
	lv.add_child(lbl_e)

	var scroll_e := ScrollContainer.new()
	scroll_e.size_flags_vertical = Control.SIZE_EXPAND_FILL
	lv.add_child(scroll_e)

	_fort_equip_vbox = VBoxContainer.new()
	scroll_e.add_child(_fort_equip_vbox)

	# Direita — materiais
	var rv := VBoxContainer.new()
	rv.custom_minimum_size = Vector2(262, 0)
	split.add_child(rv)

	var lbl_m := Label.new()
	lbl_m.text = "Material de fort.:"
	lbl_m.add_theme_font_size_override("font_size", 12)
	rv.add_child(lbl_m)

	var scroll_m := ScrollContainer.new()
	scroll_m.size_flags_vertical = Control.SIZE_EXPAND_FILL
	rv.add_child(scroll_m)

	_fort_mat_vbox = VBoxContainer.new()
	scroll_m.add_child(_fort_mat_vbox)

	# Preview / confirmar
	_fort_preview = VBoxContainer.new()
	_fort_preview.visible = false
	panel.add_child(_fort_preview)

	var lbl_prev := Label.new()
	lbl_prev.name = "LblPrev"
	lbl_prev.add_theme_font_size_override("font_size", 13)
	_fort_preview.add_child(lbl_prev)

	_fort_confirm = Button.new()
	_fort_confirm.text = "Fortificar"
	_fort_confirm.pressed.connect(_confirmar_fort)
	_fort_preview.add_child(_fort_confirm)

	return panel

func _refresh_fort() -> void:
	_fort_equip_slot = ""
	_fort_mat_id     = ""
	_fort_preview.visible = false
	_fort_equip_btns.clear()
	_fort_mat_btns.clear()
	_den_label.text = "%d Den" % GameData.den

	for c in _fort_equip_vbox.get_children(): c.queue_free()
	for c in _fort_mat_vbox.get_children():   c.queue_free()

	# Slots com item equipado
	var has_equip := false
	for slot in SLOT_LABELS:
		var item_id: String = GameData.equipped.get(slot, "")
		if item_id == "":
			continue
		has_equip = true
		var item  = ItemDatabase.get_item(item_id)
		var fb    = GameData.fort_bonuses.get(slot, {})
		var fname = ""
		if fb.get("ataque", 0) > 0: fname += " +%dATQ" % fb["ataque"]
		if fb.get("defesa", 0) > 0: fname += " +%dDEF" % fb["defesa"]

		var btn := Button.new()
		btn.text = "%s\n%s%s" % [SLOT_LABELS[slot], item.get("nome", "?"), fname]
		btn.custom_minimum_size = Vector2(200, 52)
		btn.add_theme_font_size_override("font_size", 11)
		var s: String = slot
		btn.pressed.connect(func(): _sel_fort_equip(s))
		_fort_equip_vbox.add_child(btn)
		_fort_equip_btns[slot] = btn

	if not has_equip:
		var lbl := Label.new()
		lbl.text = "Nenhum item\nequipado."
		_fort_equip_vbox.add_child(lbl)

	# Materiais de fort no inventário
	var seen: Dictionary = {}
	for item_id: String in GameData.inventory:
		if seen.has(item_id) or not CraftDatabase.is_fort_material(item_id):
			continue
		seen[item_id] = true
		var fdata = CraftDatabase.get_fort_material(item_id)
		var item  = ItemDatabase.get_item(item_id)
		var qty   = GameData.inventory.count(item_id)

		var btn := Button.new()
		btn.text = "%s ×%d\n%s" % [item.get("nome", "?"), qty, fdata.get("efeito", "")]
		btn.custom_minimum_size = Vector2(252, 52)
		btn.add_theme_font_size_override("font_size", 11)
		var iid: String = item_id
		btn.pressed.connect(func(): _sel_fort_mat(iid))
		_fort_mat_vbox.add_child(btn)
		_fort_mat_btns[item_id] = btn

	if seen.is_empty():
		var lbl := Label.new()
		lbl.text = "Sem runas ou cristais\nno inventário."
		_fort_mat_vbox.add_child(lbl)

func _sel_fort_equip(slot: String) -> void:
	_fort_equip_slot = slot
	for s in _fort_equip_btns:
		_fort_equip_btns[s].modulate = Color(0.5, 1.0, 0.5) if s == slot else Color.WHITE
	_update_fort_preview()

func _sel_fort_mat(item_id: String) -> void:
	_fort_mat_id = item_id
	for mid in _fort_mat_btns:
		_fort_mat_btns[mid].modulate = Color(0.5, 0.7, 1.0) if mid == item_id else Color.WHITE
	_update_fort_preview()

func _update_fort_preview() -> void:
	if _fort_equip_slot == "" or _fort_mat_id == "":
		_fort_preview.visible = false
		return

	var fmat       = CraftDatabase.get_fort_material(_fort_mat_id)
	var compativel = fmat.get("compativel", []) as Array
	var lbl        = _fort_preview.get_node_or_null("LblPrev") as Label

	if _fort_equip_slot not in compativel:
		if lbl: lbl.text = "⚠  Incompatível com este slot."
		_fort_confirm.disabled = true
		_fort_preview.visible  = true
		return

	var item = ItemDatabase.get_item(GameData.equipped.get(_fort_equip_slot, ""))
	var mat  = ItemDatabase.get_item(_fort_mat_id)
	if lbl:
		lbl.text = "%s  +  %s\n→  %s" % [
			item.get("nome","?"), mat.get("nome","?"), fmat.get("efeito","")]
	_fort_confirm.disabled = false
	_fort_preview.visible  = true

func _confirmar_fort() -> void:
	if _fort_equip_slot == "" or _fort_mat_id == "":
		return
	var fmat       = CraftDatabase.get_fort_material(_fort_mat_id)
	var compativel = fmat.get("compativel", []) as Array
	if _fort_equip_slot not in compativel:
		_aviso.text = "Incompatível!"
		return

	GameData.inventory.erase(_fort_mat_id)
	GameData.aplicar_fort_bonus(_fort_equip_slot, fmat["bonus_tipo"], fmat["bonus"])

	var item = ItemDatabase.get_item(GameData.equipped.get(_fort_equip_slot,""))
	_aviso.text = "%s foi fortificado!  %s" % [item.get("nome","?"), fmat.get("efeito","")]

	_fort_equip_slot = ""
	_fort_mat_id     = ""
	_refresh_fort()

# ==========================================================================
# HELPERS
# ==========================================================================
func _color_item_label(lbl: Label, item: Dictionary) -> void:
	var tipo = item.get("tipo", "")
	if tipo in ["material", "material_fort"]:
		lbl.modulate = Color(0.7, 0.9, 0.5)
		return
	match item.get("raridade", "comum"):
		"incomum": lbl.modulate = Color(0.35, 0.55, 1.00)
		"raro":    lbl.modulate = Color(0.70, 0.30, 1.00)
		"épico":   lbl.modulate = Color(1.00, 0.82, 0.20)
		_:         lbl.modulate = Color.WHITE

func _on_voltar() -> void:
	GameData.save()
	get_tree().change_scene_to_file("res://Scenes/CityMap.tscn")
