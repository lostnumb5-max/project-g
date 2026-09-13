extends Node2D

const TOTAL_FLOORS = 10

@onready var label_titulo:  Label         = $CanvasLayer/UI/LabelTitulo
@onready var floor_list:    VBoxContainer = $CanvasLayer/UI/ScrollContainer/FloorList
@onready var btn_voltar:    Button        = $CanvasLayer/UI/BtnVoltar
@onready var label_poder:   Label         = $CanvasLayer/UI/LabelPoder

func _ready():
	label_titulo.text = "Torre dos Caçadores"
	btn_voltar.pressed.connect(_on_voltar_pressed)
	_build_floor_list()

func _build_floor_list():
	for child in floor_list.get_children():
		child.queue_free()

	var squad_power   = GameData.get_squad_power()
	label_poder.text  = "Poder do esquadrão: %d" % squad_power

	for i in range(1, TOTAL_FLOORS + 1):
		var floor_rank    = GameData.get_floor_rank(i)
		var min_power     = GameData.get_floor_min_power(i)
		var is_unlocked   = i <= GameData.highest_floor_unlocked
		var is_cleared    = GameData.floors_cleared.get(str(i), false)
		var in_progress   = GameData.floor_progress.has(str(i)) and not is_cleared
		var battles_done  = GameData.floor_progress.get(str(i), 0)
		var battles_total = EnemyDatabase.get_battles_per_floor(i)

		# ── Card do andar ────────────────────────────────────────
		var card = PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL

		var row = HBoxContainer.new()
		row.custom_minimum_size = Vector2(0, 52)
		card.add_child(row)

		# Ícone de status
		var lbl_icon = Label.new()
		lbl_icon.custom_minimum_size = Vector2(36, 0)
		lbl_icon.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		if not is_unlocked:
			lbl_icon.text = "🔒"
		elif is_cleared:
			lbl_icon.text = "★"
			lbl_icon.modulate = Color.GOLD
		elif in_progress:
			lbl_icon.text = "▶"
			lbl_icon.modulate = Color.DODGER_BLUE
		else:
			lbl_icon.text = "□"
		row.add_child(lbl_icon)

		# Nome do andar
		var lbl_nome = Label.new()
		lbl_nome.text = "Andar %d" % i
		lbl_nome.custom_minimum_size = Vector2(72, 0)
		lbl_nome.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		if not is_unlocked:
			lbl_nome.modulate = Color(0.5, 0.5, 0.5)
		row.add_child(lbl_nome)

		# Rank badge
		var lbl_rank = Label.new()
		lbl_rank.text = "[%s]" % floor_rank
		lbl_rank.custom_minimum_size = Vector2(36, 0)
		lbl_rank.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl_rank.vertical_alignment   = VERTICAL_ALIGNMENT_CENTER
		lbl_rank.modulate = _rank_color(floor_rank)
		row.add_child(lbl_rank)

		# Progresso de batalhas
		var lbl_prog = Label.new()
		lbl_prog.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lbl_prog.vertical_alignment    = VERTICAL_ALIGNMENT_CENTER
		if is_cleared:
			lbl_prog.text = "✓ %d/%d" % [battles_total, battles_total]
			lbl_prog.modulate = Color.LIME_GREEN
		elif in_progress:
			lbl_prog.text = "%d/%d" % [battles_done, battles_total]
			lbl_prog.modulate = Color.DODGER_BLUE
		elif is_unlocked:
			lbl_prog.text = "0/%d" % battles_total
		else:
			lbl_prog.text = "—"
			lbl_prog.modulate = Color(0.5, 0.5, 0.5)
		row.add_child(lbl_prog)

		# Botão de entrada
		if is_unlocked:
			var btn = Button.new()
			btn.custom_minimum_size = Vector2(90, 0)

			if in_progress:
				btn.text = "Continuar"
				btn.modulate = Color(0.7, 0.9, 1.0)
			elif is_cleared:
				btn.text = "Repetir"
			else:
				btn.text = "Entrar"

			var floor_number = i
			btn.pressed.connect(func(): _enter_floor(floor_number))
			row.add_child(btn)
		else:
			var lbl_lock = Label.new()
			lbl_lock.text = "Bloqueado"
			lbl_lock.custom_minimum_size = Vector2(90, 0)
			lbl_lock.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			lbl_lock.vertical_alignment   = VERTICAL_ALIGNMENT_CENTER
			lbl_lock.modulate = Color(0.4, 0.4, 0.4)
			row.add_child(lbl_lock)

		floor_list.add_child(card)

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

func _enter_floor(floor_number: int):
	GameData.current_floor = floor_number
	get_tree().change_scene_to_file("res://Scenes/PreBattleScreen.tscn")

func _on_voltar_pressed():
	get_tree().change_scene_to_file("res://Scenes/CityMap.tscn")
