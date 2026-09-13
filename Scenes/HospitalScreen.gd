extends Node2D

var _scroll: ScrollContainer = null
var _lista:  VBoxContainer   = null
var _timer:  float           = 0.0

func _ready() -> void:
	GameData.check_injuries()
	_build_ui()

func _build_ui() -> void:
	var ui: Control = $CanvasLayer/UI

	# Fundo semitransparente
	var bg = ColorRect.new()
	bg.color = Color(0.05, 0.05, 0.10, 0.95)
	bg.anchors_preset = Control.PRESET_FULL_RECT
	ui.add_child(bg)

	var vbox = VBoxContainer.new()
	vbox.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vbox.add_theme_constant_override("separation", 8)
	ui.add_child(vbox)

	# Cabeçalho
	var header = HBoxContainer.new()
	var lbl_titulo = Label.new()
	lbl_titulo.text = "Hospital"
	lbl_titulo.add_theme_font_size_override("font_size", 20)
	lbl_titulo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(lbl_titulo)
	var btn_voltar = Button.new()
	btn_voltar.text = "← Cidade"
	btn_voltar.pressed.connect(_on_voltar)
	header.add_child(btn_voltar)
	vbox.add_child(header)

	vbox.add_child(HSeparator.new())

	# Legenda
	var lbl_info = Label.new()
	lbl_info.text = "Membros que caíram em batalha precisam de tempo para se recuperar.\nCurar agora custa 2 Den por minuto restante (mínimo 10 Den)."
	lbl_info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl_info.add_theme_font_size_override("font_size", 12)
	lbl_info.modulate = Color(0.75, 0.75, 0.75)
	vbox.add_child(lbl_info)

	vbox.add_child(HSeparator.new())

	# Scroll com lista de membros
	_scroll = ScrollContainer.new()
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_lista = VBoxContainer.new()
	_lista.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_lista.add_theme_constant_override("separation", 6)
	_scroll.add_child(_lista)
	vbox.add_child(_scroll)

	# Den
	var lbl_den = Label.new()
	lbl_den.name = "LblDen"
	lbl_den.text = "Den disponível: %d" % GameData.den
	lbl_den.modulate = Color(1.0, 0.85, 0.3)
	vbox.add_child(lbl_den)

	_atualizar_lista()

func _process(delta: float) -> void:
	# Atualiza os temporizadores a cada segundo
	_timer += delta
	if _timer >= 1.0:
		_timer = 0.0
		GameData.check_injuries()
		_atualizar_lista()

func _atualizar_lista() -> void:
	if _lista == null:
		return
	for child in _lista.get_children():
		child.queue_free()

	# Atualiza label de Den
	var lbl_den = get_node_or_null("CanvasLayer/UI/VBoxContainer/LblDen")
	if lbl_den:
		lbl_den.text = "Den disponível: %d" % GameData.den

	if GameData.members.is_empty():
		var lbl = Label.new()
		lbl.text = "Nenhum membro na guilda."
		lbl.modulate = Color(0.6, 0.6, 0.6)
		_lista.add_child(lbl)
		return

	for mdata in GameData.members:
		var mid     = mdata.get("id", "")
		var nome    = mdata.get("nome", "?")
		var injured = GameData.is_injured(mid)

		var card = PanelContainer.new()
		var row  = HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)

		# Nome + status
		var lbl_nome = Label.new()
		lbl_nome.custom_minimum_size = Vector2(130, 0)

		if injured:
			var secs     = GameData.get_recovery_remaining(mid)
			var hours    = int(secs / 3600.0)
			var minutes  = int(fmod(secs, 3600.0) / 60.0)
			var seconds  = int(fmod(secs, 60.0))
			lbl_nome.text = "%s\n⚕ %dh %02dm %02ds" % [nome, hours, minutes, seconds]
			lbl_nome.modulate = Color(1.0, 0.5, 0.5)

			# Custo de rush
			var custo = max(10, ceili(secs / 60.0) * 2)
			var btn_curar = Button.new()
			btn_curar.text     = "Curar Agora\n(%d Den)" % custo
			btn_curar.disabled = GameData.den < custo
			var m = mid
			btn_curar.pressed.connect(func(): _curar_agora(m))
			row.add_child(lbl_nome)
			row.add_child(btn_curar)
		else:
			var max_hp  = GameData._calc_member_max_hp(mdata)
			var hp_a    = mdata.get("hp_atual", -1)
			var hp_show = max_hp if hp_a <= 0 else hp_a

			lbl_nome.text    = "%s — %d/%d HP" % [nome, hp_show, max_hp]
			lbl_nome.modulate = Color(0.6, 1.0, 0.6)

			var lbl_ok = Label.new()
			lbl_ok.text     = "Saudável ✓"
			lbl_ok.modulate = Color(0.5, 0.9, 0.5)
			row.add_child(lbl_nome)
			row.add_child(lbl_ok)

		card.add_child(row)
		_lista.add_child(card)

func _curar_agora(member_id: String) -> void:
	var result = GameData.rush_recovery(member_id)
	if result == -1:
		return  # Den insuficiente
	GameData.save()
	_atualizar_lista()

func _on_voltar() -> void:
	GameData.save()
	get_tree().change_scene_to_file("res://Scenes/CityMap.tscn")
