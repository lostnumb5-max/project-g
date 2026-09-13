extends Node2D

@onready var label_saldo:  Label         = $CanvasLayer/UI/LabelSaldo
@onready var label_aviso:  Label         = $CanvasLayer/UI/LabelAviso
@onready var lista:        VBoxContainer = $CanvasLayer/UI/Scroll/Lista
@onready var btn_curar_td: Button        = $CanvasLayer/UI/BtnCurarTodos
@onready var btn_voltar:   Button        = $CanvasLayer/UI/BtnVoltar

func _ready() -> void:
	btn_curar_td.pressed.connect(_curar_todos)
	btn_voltar.pressed.connect(_on_voltar)
	_atualizar()

func _atualizar() -> void:
	label_saldo.text = "Den: %d" % GameData.den
	label_aviso.text = ""

	for child in lista.get_children():
		child.queue_free()

	var custo_total  = 0
	var algum_ferido = false

	# ── Jogador ───────────────────────────────────────────
	var max_hp_j  = GameData.calc_player_max_hp()
	var max_mp_j  = GameData.calc_player_max_mp()
	var hp_j      = max_hp_j if GameData.hp_atual_jogador <= 0 else GameData.hp_atual_jogador
	var faltando_j = max_hp_j - hp_j
	var custo_j    = max(1, ceili(faltando_j / 10.0)) if faltando_j > 0 else 0

	var row_j := HBoxContainer.new()
	var lbl_j  := Label.new()
	lbl_j.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if faltando_j <= 0:
		lbl_j.text    = "%s  HP: %d/%d  MP: %d/%d  ✓" % [
			GameData.char_name, max_hp_j, max_hp_j, max_mp_j, max_mp_j]
		lbl_j.modulate = Color.LIME_GREEN
	else:
		lbl_j.text    = "%s  HP: %d/%d  MP: %d/%d" % [
			GameData.char_name, hp_j, max_hp_j,
			max_mp_j if GameData.mp_atual_jogador <= 0 else GameData.mp_atual_jogador,
			max_mp_j]
		lbl_j.modulate = Color.YELLOW if float(hp_j) / max_hp_j > 0.4 else Color.TOMATO
		algum_ferido    = true
		custo_total    += custo_j
	row_j.add_child(lbl_j)

	if faltando_j > 0:
		var btn := Button.new()
		btn.text     = "Curar (%d Den)" % custo_j
		btn.disabled = GameData.den < custo_j
		btn.pressed.connect(_curar_jogador)
		row_j.add_child(btn)
	lista.add_child(row_j)

	# ── Membros ───────────────────────────────────────────
	for mdata in GameData.members:
		var mid      = mdata.get("id", "")
		var nome     = mdata.get("nome", "?")
		var max_hp   = GameData._calc_member_max_hp(mdata)
		var hp_a     = mdata.get("hp_atual", -1)
		var hp_show  = max_hp if hp_a <= 0 else hp_a
		var faltando = max_hp - hp_show
		var custo    = max(1, ceili(faltando / 10.0)) if faltando > 0 else 0

		var row := HBoxContainer.new()
		var lbl  := Label.new()
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		if faltando <= 0:
			lbl.text    = "%s  HP: %d/%d  ✓" % [nome, max_hp, max_hp]
			lbl.modulate = Color.LIME_GREEN
		else:
			lbl.text    = "%s  HP: %d/%d  (falta %d)" % [nome, hp_show, max_hp, faltando]
			var ratio   = float(hp_show) / float(max_hp)
			lbl.modulate = Color.YELLOW if ratio > 0.4 else Color.TOMATO
			algum_ferido = true
			custo_total += custo
		row.add_child(lbl)

		if faltando > 0:
			var btn := Button.new()
			btn.text     = "Curar (%d Den)" % custo
			btn.disabled = GameData.den < custo
			btn.pressed.connect(func(): _curar_um(mid))
			row.add_child(btn)
		lista.add_child(row)

	btn_curar_td.text     = "Curar Todos (%d Den)" % custo_total
	btn_curar_td.disabled = not algum_ferido or GameData.den < custo_total

	if not algum_ferido:
		var lbl := Label.new()
		lbl.text     = "Todos estão com HP cheio."
		lbl.modulate = Color.LIME_GREEN
		lista.add_child(lbl)

func _curar_jogador() -> void:
	var resultado = GameData.curar_jogador()
	if resultado == -1:
		label_aviso.text = "Den insuficiente!"
	else:
		label_aviso.text = "%s curado! -%d Den" % [GameData.char_name, resultado]
	_atualizar()

func _curar_um(member_id: String) -> void:
	var resultado = GameData.curar_membro(member_id)
	if resultado == -1:
		label_aviso.text = "Den insuficiente!"
	else:
		label_aviso.text = "Curado! -%d Den" % resultado
	_atualizar()

func _curar_todos() -> void:
	var custo_total = 0

	var max_hp_j  = GameData.calc_player_max_hp()
	var hp_j      = max_hp_j if GameData.hp_atual_jogador <= 0 else GameData.hp_atual_jogador
	if hp_j < max_hp_j:
		custo_total += max(1, ceili((max_hp_j - hp_j) / 10.0))

	for mdata in GameData.members:
		var max_hp  = GameData._calc_member_max_hp(mdata)
		var hp_a    = mdata.get("hp_atual", -1)
		var hp_show = max_hp if hp_a <= 0 else hp_a
		if hp_show < max_hp:
			custo_total += max(1, ceili((max_hp - hp_show) / 10.0))

	if GameData.den < custo_total:
		label_aviso.text = "Den insuficiente para curar todos!"
		return

	GameData.curar_jogador()
	for mdata in GameData.members:
		GameData.curar_membro(mdata.get("id", ""))

	label_aviso.text = "Todos curados! -%d Den" % custo_total
	_atualizar()

func _on_voltar() -> void:
	GameData.save()
	get_tree().change_scene_to_file("res://Scenes/CityMap.tscn")
