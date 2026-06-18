extends Node2D

@onready var label_boas_vindas: Label  = $CanvasLayer/UI/LabelBoasVindas
@onready var btn_torre: Button         = $CanvasLayer/UI/BtnTorre
@onready var btn_guild: Button         = $CanvasLayer/UI/BtnGuild
@onready var btn_treino: Button        = $CanvasLayer/UI/BtnTreino

func _ready():
	label_boas_vindas.text = "Bem-vindo, %s!" % GameData.char_name

	btn_torre.pressed.connect(_on_torre_pressed)

	# Áreas ainda não implementadas ficam bloqueadas
	btn_guild.disabled  = true
	btn_treino.disabled = true

func _on_torre_pressed():
	get_tree().change_scene_to_file("res://Scenes/TowerMap.tscn")
