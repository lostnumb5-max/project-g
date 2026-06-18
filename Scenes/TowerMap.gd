extends Node2D

const TOTAL_FLOORS = 10

@onready var label_titulo: Label         = $CanvasLayer/UI/LabelTitulo
@onready var floor_list: VBoxContainer   = $CanvasLayer/UI/FloorList
@onready var btn_voltar: Button          = $CanvasLayer/UI/BtnVoltar

func _ready():
	label_titulo.text = "Torre — Escolha o Andar"
	btn_voltar.pressed.connect(_on_voltar_pressed)
	_build_floor_list()

func _build_floor_list():
	# Remove botões antigos (caso a cena seja recarregada)
	for child in floor_list.get_children():
		child.queue_free()

	for i in range(1, TOTAL_FLOORS + 1):
		var btn = Button.new()
		btn.text = "Andar %d" % i

		if i <= GameData.highest_floor_unlocked:
			btn.disabled = false
			var floor_number = i
			btn.pressed.connect(func(): _enter_floor(floor_number))
		else:
			btn.disabled = true

		floor_list.add_child(btn)

func _enter_floor(floor_number: int):
	GameData.current_floor = floor_number
	get_tree().change_scene_to_file("res://Scenes/Battle.tscn")

func _on_voltar_pressed():
	get_tree().change_scene_to_file("res://Scenes/CityMap.tscn")
