extends Node2D

const NODE_W    = 120
const NODE_H    = 56
const GAP_X     = 60
const GAP_Y     = 90
const ORIGIN_X  = 60
const ORIGIN_Y  = 80

var tree_id: String = ""

@onready var label_titulo:  Label          = $CanvasLayer/UI/LabelTitulo
@onready var label_pontos:  Label          = $CanvasLayer/UI/LabelPontos
@onready var panel_info:    PanelContainer = $CanvasLayer/UI/PanelInfo
@onready var label_info:    Label          = $CanvasLayer/UI/PanelInfo/VBox/LabelInfo
@onready var btn_upar:      Button         = $CanvasLayer/UI/PanelInfo/VBox/BtnUpar
@onready var btn_fechar_inf:Button         = $CanvasLayer/UI/PanelInfo/VBox/BtnFecharInfo
@onready var btn_voltar:    Button         = $CanvasLayer/UI/BtnVoltar
@onready var tree_canvas:   Control        = $CanvasLayer/UI/TreeCanvas

var _skill_buttons: Dictionary = {}   # skill_id -> Button
var _selected_skill: String    = ""

func init(tid: String) -> void:
	tree_id = tid

func _ready() -> void:
	btn_voltar.pressed.connect(_on_voltar)
	btn_upar.pressed.connect(_on_upar)
	btn_fechar_inf.pressed.connect(func(): panel_info.hide())
	panel_info.hide()

	if tree_id == "":
		label_titulo.text = "Árvore"
		return

	var tdata = SkillDatabase.get_tree_data(tree_id)
	label_titulo.text = "Árvore: %s" % tdata.get("nome", tree_id)
	tree_canvas.draw.connect(_draw_tree)
	_build_nodes()
	_refresh()

func _node_pos(skill_id: String) -> Vector2:
	var pos = SkillDatabase.get_skill(skill_id).get("tree_pos", [0, 0])
	return Vector2(
		ORIGIN_X + pos[0] * (NODE_W + GAP_X),
		ORIGIN_Y + pos[1] * (NODE_H + GAP_Y)
	)

func _build_nodes() -> void:
	for child in tree_canvas.get_children():
		child.queue_free()
	_skill_buttons.clear()

	for sid in SkillDatabase.skills_in_tree(tree_id):
		var pos = _node_pos(sid)
		var btn = Button.new()
		btn.custom_minimum_size = Vector2(NODE_W, NODE_H)
		btn.position = pos
		btn.pressed.connect(func(): _on_skill_selected(sid))
		tree_canvas.add_child(btn)
		_skill_buttons[sid] = btn

func _refresh() -> void:
	var trees: Dictionary  = GameData.player_skills.get("trees", {})
	var entry              = trees.get(tree_id, {})
	var xp                 = entry.get("xp", 0)
	var lvl                = SkillDatabase.tree_level_from_xp(tree_id, xp)
	var pts                = entry.get("points", 0)
	var xp_per             = SkillDatabase.get_tree_data(tree_id).get("xp_per_level", 5)
	var xp_next            = (lvl + 1) * xp_per if lvl < 10 else -1
	var levels: Dictionary = GameData.player_skills.get("skill_levels", {})

	if xp_next >= 0:
		label_pontos.text = "Nível %d  •  XP %d/%d  •  Pontos: %d" % [lvl, xp, xp_next, pts]
	else:
		label_pontos.text = "Nível MAX  •  Pontos: %d" % pts

	for sid in _skill_buttons:
		var btn   = _skill_buttons[sid]
		var sdata = SkillDatabase.get_skill(sid)
		var slvl  = levels.get(sid, 0)
		btn.text  = "%s\nLv %d/%d" % [sdata["nome"], slvl, sdata["max_level"]]

		var can = SkillDatabase.can_upgrade(sid, GameData.player_skills)
		if slvl <= 0:
			btn.modulate = Color(0.5, 0.5, 0.5) if not can else Color(0.8, 0.8, 0.8)
		elif slvl >= sdata["max_level"]:
			btn.modulate = Color(1.0, 0.85, 0.2)  # dourado = máximo
		else:
			btn.modulate = Color.WHITE

	tree_canvas.queue_redraw()

func _draw_tree() -> void:
	var levels: Dictionary = GameData.player_skills.get("skill_levels", {})
	for sid in SkillDatabase.skills_in_tree(tree_id):
		var sdata  = SkillDatabase.get_skill(sid)
		var prereq = sdata.get("prereq", "")
		if prereq == "":
			continue
		var from = _node_pos(prereq)  + Vector2(NODE_W / 2.0, NODE_H)
		var to   = _node_pos(sid)     + Vector2(NODE_W / 2.0, 0)
		var req_lv = sdata.get("prereq_level", 1)
		var met    = levels.get(prereq, 0) >= req_lv
		var color  = Color(0.4, 0.9, 0.4) if met else Color(0.5, 0.5, 0.5)
		tree_canvas.draw_line(from, to, color, 2.0)

		# Label do requisito na linha
		var mid = (from + to) / 2.0
		tree_canvas.draw_string(
			ThemeDB.fallback_font,
			mid + Vector2(4, 0),
			"lv%d" % req_lv,
			HORIZONTAL_ALIGNMENT_LEFT, -1, 11, color
		)

func _on_skill_selected(sid: String) -> void:
	_selected_skill = sid
	var sdata  = SkillDatabase.get_skill(sid)
	var levels = GameData.player_skills.get("skill_levels", {})
	var slvl   = levels.get(sid, 0)
	var can    = SkillDatabase.can_upgrade(sid, GameData.player_skills)
	var pts    = GameData.player_skills.get("trees", {}).get(tree_id, {}).get("points", 0)

	var lines: Array = []
	lines.append("%s\n" % sdata["nome"])
	lines.append("%s\n\n" % sdata.get("descricao", ""))
	lines.append("Nível: %d / %d\n" % [slvl, sdata["max_level"]])
	lines.append("Custo MP: %d\n" % sdata["mp_cost"])

	var prereq = sdata.get("prereq", "")
	if prereq != "":
		var pdata = SkillDatabase.get_skill(prereq)
		lines.append("Pré-req: %s lv%d\n" % [pdata.get("nome", prereq), sdata["prereq_level"]])

	if slvl >= sdata["max_level"]:
		lines.append("\n✓ Nível máximo atingido.")
		btn_upar.disabled = true
	elif not can:
		lines.append("\n🔒 Pré-requisito não satisfeito.")
		btn_upar.disabled = true
	elif pts <= 0:
		lines.append("\nSem pontos disponíveis.")
		btn_upar.disabled = true
	else:
		lines.append("\n[%d ponto(s) disponível(is)]" % pts)
		btn_upar.disabled = false

	label_info.text = "".join(lines)
	panel_info.show()

func _on_upar() -> void:
	if _selected_skill == "":
		return
	var msg = GameData.spend_skill_point(tree_id, _selected_skill)
	if msg != "":
		label_info.text += "\n❌ %s" % msg
		return
	GameData.save()
	_refresh()
	_on_skill_selected(_selected_skill)

func _on_voltar() -> void:
	get_tree().change_scene_to_file("res://Scenes/GrimoireScreen.tscn")
