extends Node2D

@onready var label_saldo:    Label         = $CanvasLayer/UI/LabelSaldo
@onready var label_aviso:    Label         = $CanvasLayer/UI/LabelAviso
@onready var lista_loja:     VBoxContainer = $CanvasLayer/UI/ScrollLoja/ListaLoja
@onready var lista_inv:      VBoxContainer = $CanvasLayer/UI/ScrollInv/ListaInv
@onready var btn_voltar:     Button        = $CanvasLayer/UI/BtnVoltar

const EQUIP_TIPOS := ["ARMA_DIR","ARMA_ESQ","CAPACETE","TORSO","LUVAS","BOTAS",
					  "COLAR","ANEL_DIR","ANEL_ESQ","BRINCOS"]

const SHOP_FILTERS := [
	{"id": "all",        "label": "Todos"},
	{"id": "consumivel", "label": "Consumíveis"},
	{"id": "equip",      "label": "Equipamentos"},
	{"id": "grimoire",   "label": "Grimórios"},
]

var _shop_filter: String  = "all"
var _inv_filter: String   = "all"
var _detail_panel: Control = null
var _shop_filter_btns: Array = []
var _inv_filter_btns: Array  = []

func _ready() -> void:
	btn_voltar.pressed.connect(_on_voltar)
	_build_filter_bar($CanvasLayer/UI/FilterBarLoja, _shop_filter_btns,
					  func(f): _set_shop_filter(f))
	_build_filter_bar($CanvasLayer/UI/FilterBarInv,  _inv_filter_btns,
					  func(f): _set_inv_filter(f))
	_atualizar()

func _build_filter_bar(container: Node, btn_array: Array, callback: Callable) -> void:
	for fdata in SHOP_FILTERS:
		var btn  = Button.new()
		btn.text = fdata["label"]
		btn.custom_minimum_size = Vector2(70, 28)
		var fid  = fdata["id"]
		btn.pressed.connect(func(): callback.call(fid))
		container.add_child(btn)
		btn_array.append(btn)

func _set_shop_filter(f: String) -> void:
	_shop_filter = f
	_update_filter_visuals(_shop_filter_btns, f)
	_build_loja()

func _set_inv_filter(f: String) -> void:
	_inv_filter = f
	_update_filter_visuals(_inv_filter_btns, f)
	_build_inventario()

func _update_filter_visuals(btns: Array, active: String) -> void:
	for i in range(btns.size()):
		btns[i].modulate = Color.WHITE if SHOP_FILTERS[i]["id"] == active \
						   else Color(0.6, 0.6, 0.6, 0.8)

func _atualizar() -> void:
	label_saldo.text = "Den: %d" % GameData.den
	label_aviso.text = ""
	_update_filter_visuals(_shop_filter_btns, _shop_filter)
	_update_filter_visuals(_inv_filter_btns,  _inv_filter)
	_build_loja()
	_build_inventario()

# ==========================================
# LOJA (COMPRAR)
# ==========================================
func _item_matches(item_id: String, item: Dictionary, filter: String) -> bool:
	match filter:
		"all":        return true
		"consumivel": return item.get("tipo","") == "consumivel"
		"equip":      return item.get("tipo","") in EQUIP_TIPOS
		"grimoire":   return SkillDatabase.is_grimoire(item_id)
	return true

func _build_loja() -> void:
	for child in lista_loja.get_children():
		child.queue_free()

	for item_id in ItemDatabase.ITEMS:
		var item = ItemDatabase.ITEMS[item_id]
		if not _item_matches(item_id, item, _shop_filter):
			continue

		var preco = item.get("preco", 0)
		var row   = HBoxContainer.new()

		var lbl = Label.new()
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lbl.text = item.get("nome", "?")
		_apply_rarity_color(lbl, item_id, item)
		row.add_child(lbl)

		var btn_info = Button.new()
		btn_info.text = "?"
		btn_info.custom_minimum_size = Vector2(28, 0)
		var iid = item_id
		btn_info.pressed.connect(func(): _show_detail(iid, false))
		row.add_child(btn_info)

		var btn_buy = Button.new()
		btn_buy.text     = "Comprar  %d Den" % preco
		btn_buy.disabled = GameData.den < preco
		btn_buy.pressed.connect(func(): _comprar(iid))
		row.add_child(btn_buy)

		lista_loja.add_child(row)

# ==========================================
# INVENTÁRIO (VENDER)
# ==========================================
func _build_inventario() -> void:
	for child in lista_inv.get_children():
		child.queue_free()

	if GameData.inventory.is_empty():
		var lbl = Label.new()
		lbl.text = "Inventário vazio."
		lista_inv.add_child(lbl)
		return

	var contagem: Dictionary = {}
	for item_id in GameData.inventory:
		contagem[item_id] = contagem.get(item_id, 0) + 1

	for item_id in contagem:
		var item  = ItemDatabase.get_item(item_id)
		if not _item_matches(item_id, item, _inv_filter):
			continue

		var preco       = item.get("preco", 0)
		var valor_venda = max(1, preco / 2)
		var qtd         = contagem[item_id]

		var row = HBoxContainer.new()

		var lbl = Label.new()
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lbl.text = "%s  ×%d" % [item.get("nome", item_id), qtd]
		_apply_rarity_color(lbl, item_id, item)
		row.add_child(lbl)

		var btn_info = Button.new()
		btn_info.text = "?"
		btn_info.custom_minimum_size = Vector2(28, 0)
		var iid = item_id
		btn_info.pressed.connect(func(): _show_detail(iid, true))
		row.add_child(btn_info)

		var btn_sell = Button.new()
		btn_sell.text = "Vender  %d Den" % valor_venda
		btn_sell.pressed.connect(func(): _vender(iid, valor_venda))
		row.add_child(btn_sell)

		lista_inv.add_child(row)

# ==========================================
# PAINEL DE DETALHE
# ==========================================
func _show_detail(item_id: String, show_sell: bool) -> void:
	_hide_detail()

	var item   = ItemDatabase.get_item(item_id)
	if item.is_empty():
		return

	var panel = PanelContainer.new()
	panel.name = "ShopDetail"

	var vbox = VBoxContainer.new()
	panel.add_child(vbox)

	var lbl = Label.new()
	var linhas: Array = []
	linhas.append("%s\n" % item.get("nome","?"))
	linhas.append("%s\n\n" % item.get("descricao",""))
	if item.get("ataque", 0) > 0: linhas.append("ATQ  +%d\n" % item["ataque"])
	if item.get("defesa", 0) > 0: linhas.append("DEF  +%d\n" % item["defesa"])
	if item.get("peso",   0) > 0: linhas.append("Peso  %d\n" % item["peso"])

	var efeito = item.get("efeito", {})
	if not efeito.is_empty():
		match efeito.get("tipo",""):
			"heal_hp":    linhas.append("Cura  %d HP\n" % efeito.get("valor",0))
			"heal_mp":    linhas.append("Restaura  %d MP\n" % efeito.get("valor",0))
			"apply_status":
				var sid = efeito.get("status_id","")
				var sdata = StatusDatabase.get_status(sid)
				linhas.append("Aplica: %s (%d turnos)\n" % [
					sdata.get("nome", sid), efeito.get("status_rounds", 0)])
			"cleanse":    linhas.append("Remove debuffs\n")

	linhas.append("\nPreço: %d Den" % item.get("preco", 0))
	if show_sell:
		linhas.append("  /  Venda: %d Den" % max(1, item.get("preco",0) / 2))

	lbl.text = "".join(linhas)
	lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl.custom_minimum_size = Vector2(240, 0)
	vbox.add_child(lbl)

	var btn_fechar = Button.new()
	btn_fechar.text = "Fechar"
	btn_fechar.pressed.connect(_hide_detail)
	vbox.add_child(btn_fechar)

	# Centraliza na tela
	var vp = get_viewport_rect().size
	panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	$CanvasLayer.add_child(panel)
	panel.reset_size()
	panel.position = (vp - panel.size) / 2.0

	_detail_panel = panel

func _hide_detail() -> void:
	if _detail_panel != null:
		_detail_panel.queue_free()
		_detail_panel = null

# ==========================================
# AÇÕES
# ==========================================
func _comprar(item_id: String) -> void:
	var item  = ItemDatabase.get_item(item_id)
	var preco = item.get("preco", 0)
	if GameData.den < preco:
		label_aviso.text = "Den insuficiente!"
		return
	GameData.den -= preco
	GameData.inventory.append(item_id)
	_hide_detail()
	_atualizar()

func _vender(item_id: String, valor: int) -> void:
	if not GameData.inventory.has(item_id):
		return
	GameData.inventory.erase(item_id)
	GameData.den += valor
	_hide_detail()
	_atualizar()

func _on_voltar() -> void:
	GameData.save()
	get_tree().change_scene_to_file("res://Scenes/CityMap.tscn")

# ==========================================
# VISUAL
# ==========================================
func _apply_rarity_color(lbl: Label, item_id: String, item: Dictionary) -> void:
	var tipo = item.get("tipo", "")
	if tipo == "consumivel":
		lbl.modulate = Color(0.55, 0.85, 1.0)
	elif SkillDatabase.is_grimoire(item_id):
		lbl.modulate = Color(0.9, 0.75, 0.2)
	elif tipo in EQUIP_TIPOS:
		match item.get("raridade","comum"):
			"comum":    lbl.modulate = Color(0.30, 0.80, 0.30)
			"raro":     lbl.modulate = Color(0.35, 0.55, 1.00)
			"epico":    lbl.modulate = Color(0.70, 0.30, 1.00)
			"lendario": lbl.modulate = Color(1.00, 0.82, 0.20)
			"reliquia": lbl.modulate = Color(0.90, 0.10, 0.22)
