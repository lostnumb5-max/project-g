extends Node2D

@onready var label_titulo:      Label  = $CanvasLayer/UI/LabelTitulo
@onready var label_nivel:       Label  = $CanvasLayer/UI/LabelNivel
@onready var label_pontos:      Label  = $CanvasLayer/UI/LabelPontos

@onready var label_for:         Label  = $CanvasLayer/UI/RowFOR/LabelFOR
@onready var btn_for:           Button = $CanvasLayer/UI/RowFOR/BtnFOR
@onready var label_des:         Label  = $CanvasLayer/UI/RowDES/LabelDES
@onready var btn_des:           Button = $CanvasLayer/UI/RowDES/BtnDES
@onready var label_int:         Label  = $CanvasLayer/UI/RowINT/LabelINT
@onready var btn_int:           Button = $CanvasLayer/UI/RowINT/BtnINT
@onready var label_agi:         Label  = $CanvasLayer/UI/RowAGI/LabelAGI
@onready var btn_agi:           Button = $CanvasLayer/UI/RowAGI/BtnAGI
@onready var label_con:         Label  = $CanvasLayer/UI/RowCON/LabelCON
@onready var btn_con:           Button = $CanvasLayer/UI/RowCON/BtnCON

@onready var label_secundarios: Label  = $CanvasLayer/UI/LabelSecundarios
@onready var btn_voltar:        Button = $CanvasLayer/UI/BtnVoltar

func _ready():
	label_titulo.text = "Status de %s" % GameData.char_name

	btn_for.text = "+"
	btn_des.text = "+"
	btn_int.text = "+"
	btn_agi.text = "+"
	btn_con.text = "+"

	btn_for.pressed.connect(func(): _gastar_ponto("forca"))
	btn_des.pressed.connect(func(): _gastar_ponto("destreza"))
	btn_int.pressed.connect(func(): _gastar_ponto("inteligencia"))
	btn_agi.pressed.connect(func(): _gastar_ponto("agilidade"))
	btn_con.pressed.connect(func(): _gastar_ponto("constituicao"))
	btn_voltar.pressed.connect(_on_voltar)

	_atualizar_ui()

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
	_atualizar_ui()

func _atualizar_ui() -> void:
	var tem_pontos = GameData.pontos_disponiveis > 0
	var xp_prox   = GameData.xp_proximo_nivel()

	label_nivel.text  = "Nível %d   |   XP: %d / %d" % [
		GameData.nivel_jogador, GameData.xp_jogador, xp_prox
	]
	label_pontos.text = "Pontos livres: %d" % GameData.pontos_disponiveis

	label_for.text = "FOR  %d" % GameData.forca_jogador
	label_des.text = "DES  %d" % GameData.destreza_jogador
	label_int.text = "INT  %d" % GameData.inteligencia_jogador
	label_agi.text = "AGI  %d" % GameData.agilidade_jogador
	label_con.text = "CON  %d" % GameData.constituicao_jogador

	btn_for.disabled = not tem_pontos
	btn_des.disabled = not tem_pontos
	btn_int.disabled = not tem_pontos
	btn_agi.disabled = not tem_pontos
	btn_con.disabled = not tem_pontos

	# Preview dos secundários com os stats atuais
	var prev         = _calcular_secundarios()
	label_secundarios.text = (
		"HP: %d   MP: %d\nATQ: %d   DEF: %d   VEL: %.2f" % [
			prev.max_hp, prev.max_mp, prev.attack, prev.def_fis, prev.action_speed
		]
	)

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
	b.weapon_damage   = 20
	b.recalculate_stats()
	return {
		"max_hp":       b.max_hp,
		"max_mp":       b.max_mp,
		"attack":       b.attack,
		"def_fis":      b.def_fis,
		"action_speed": b.action_speed,
	}

func _on_voltar() -> void:
	GameData.save()
	get_tree().change_scene_to_file("res://Scenes/CityMap.tscn")
