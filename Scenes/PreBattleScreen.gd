extends Node2D

const ZONE_LABELS: Dictionary = {
	"ALLY_FRONT": "Frente",
	"ALLY_LEFT":  "Esquerda",
	"ALLY_RIGHT": "Direita",
	"ALLY_BACK":  "Fundo",
}

@onready var label_titulo:    Label         = $CanvasLayer/UI/LabelTitulo
@onready var label_aviso:     Label         = $CanvasLayer/UI/LabelAviso
@onready var scroll:          ScrollContainer = $CanvasLayer/UI/Scroll
@onready var formation_box:   VBoxContainer = $CanvasLayer/UI/Scroll/FormationBox
@onready var btn_confirmar:   Button        = $CanvasLayer/UI/BtnConfirmar
@onready var btn_voltar:      Button        = $CanvasLayer/UI/BtnVoltar

func _ready() -> void:
	label_titulo.text = "Andar %d — Confirmação de Formação" % GameData.current_floor
	btn_confirmar.pressed.connect(_on_confirmar)
	btn_voltar.pressed.connect(_on_voltar)
	_build_formation()

func _build_formation() -> void:
	for child in formation_box.get_children():
		child.queue_free()

	var formation: Dictionary = GameData.squad.get("formation", {})
	var leader_id: String     = GameData.squad.get("leader_id", "")
	var player_joins: bool    = GameData.squad.get("player_joins", true)

	# ── Aviso se formação vazia ──────────────────────────────
	var total_combatants = formation.size() + (1 if leader_id != "" else 0) + (1 if player_joins else 0)
	if total_combatants == 0:
		label_aviso.text = "⚠ Formação vazia! Defina membros na guilda antes de entrar."
		btn_confirmar.disabled = true
	else:
		label_aviso.text = ""
		btn_confirmar.disabled = false

	# ── Jogador ──────────────────────────────────────────────
	var row_player = _make_row(
		GameData.char_name,
		"Fundo (posição inicial)",
		-1, -1,
		player_joins,
		"[Você][%s]  %s" % [GameData.rank_jogador, "Participando" if player_joins else "IDLE — não participa"]
	)
	formation_box.add_child(row_player)

	formation_box.add_child(HSeparator.new())

	# ── Líder ────────────────────────────────────────────────
	if leader_id != "":
		var mdata = GameData.get_member(leader_id)
		if not mdata.is_empty():
			var hp_a   = mdata.get("hp_atual", -1)
			var max_hp = _calc_max_hp(mdata)
			var hp_show = max_hp if hp_a <= 0 else hp_a
			formation_box.add_child(_make_row(
				mdata.get("nome", "?"),
				"Fundo (Líder)",
				hp_show, max_hp,
				true, "[Líder]"
			))
	else:
		var lbl = Label.new()
		lbl.text = "  Sem líder definido"
		formation_box.add_child(lbl)

	formation_box.add_child(HSeparator.new())

	# ── Membros por zona ─────────────────────────────────────
	var by_zone: Dictionary = {}
	for mid in formation:
		var z = formation[mid]
		if not by_zone.has(z):
			by_zone[z] = []
		by_zone[z].append(mid)

	if by_zone.is_empty():
		var lbl = Label.new()
		lbl.text = "  Nenhum membro na formação"
		formation_box.add_child(lbl)
	else:
		for zone_str in ["ALLY_FRONT", "ALLY_LEFT", "ALLY_RIGHT", "ALLY_BACK"]:
			if not by_zone.has(zone_str):
				continue
			var zone_lbl = Label.new()
			zone_lbl.text = "— %s —" % ZONE_LABELS.get(zone_str, zone_str)
			formation_box.add_child(zone_lbl)
			for mid in by_zone[zone_str]:
				var mdata = GameData.get_member(mid)
				if mdata.is_empty():
					continue
				var hp_a   = mdata.get("hp_atual", -1)
				var max_hp = _calc_max_hp(mdata)
				var hp_show = max_hp if hp_a <= 0 else hp_a
				formation_box.add_child(_make_row(
					mdata.get("nome", "?"),
					ZONE_LABELS.get(zone_str, zone_str),
					hp_show, max_hp,
					true, ""
				))

func _make_row(nome: String, zona: String, hp: int, max_hp: int, ativo: bool, tag: String) -> HBoxContainer:
	var row = HBoxContainer.new()

	var lbl_nome = Label.new()
	lbl_nome.custom_minimum_size = Vector2(120, 0)
	lbl_nome.text = nome
	lbl_nome.modulate = Color.WHITE if ativo else Color(0.6, 0.6, 0.6)
	row.add_child(lbl_nome)

	if hp > 0 and max_hp > 0:
		var lbl_hp = Label.new()
		lbl_hp.custom_minimum_size = Vector2(90, 0)
		lbl_hp.text = "HP %d/%d" % [hp, max_hp]
		var ratio = float(hp) / float(max_hp)
		if ratio > 0.6:
			lbl_hp.modulate = Color.LIME_GREEN
		elif ratio > 0.25:
			lbl_hp.modulate = Color.YELLOW
		else:
			lbl_hp.modulate = Color.TOMATO
		row.add_child(lbl_hp)
	else:
		var spacer = Control.new()
		spacer.custom_minimum_size = Vector2(90, 0)
		row.add_child(spacer)

	var lbl_zona = Label.new()
	lbl_zona.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl_zona.text = tag if tag != "" else zona
	lbl_zona.modulate = Color(0.8, 0.8, 0.8)
	row.add_child(lbl_zona)

	return row

func _calc_max_hp(mdata: Dictionary) -> int:
	# HP = hp_base + CON × 10  (mesma fórmula do Battler)
	return mdata.get("hp_base", 30) + mdata.get("constituicao", 5) * 10

func _on_confirmar() -> void:
	GameData.current_sublevel     = 1
	GameData.battles_won_on_floor = 0
	get_tree().change_scene_to_file("res://Scenes/Battle.tscn")

func _on_voltar() -> void:
	get_tree().change_scene_to_file("res://Scenes/TowerMap.tscn")
