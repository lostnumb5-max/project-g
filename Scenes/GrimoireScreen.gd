extends Node2D

@onready var label_titulo:   Label          = $CanvasLayer/UI/LabelTitulo
@onready var scroll:         ScrollContainer = $CanvasLayer/UI/Scroll
@onready var list_box:       VBoxContainer  = $CanvasLayer/UI/Scroll/ListBox
@onready var panel_detalhe:  PanelContainer = $CanvasLayer/UI/PanelDetalhe
@onready var label_detalhe:  Label          = $CanvasLayer/UI/PanelDetalhe/VBox/LabelDetalhe
@onready var btn_usar:       Button         = $CanvasLayer/UI/PanelDetalhe/VBox/BtnUsar
@onready var btn_fechar_det: Button         = $CanvasLayer/UI/PanelDetalhe/VBox/BtnFecharDetalhe
@onready var btn_voltar:     Button         = $CanvasLayer/UI/BtnVoltar
@onready var label_arvores:  VBoxContainer  = $CanvasLayer/UI/LabelArvores

var _selected_grimoire: String = ""
var _aba_atual: String = "grimorios"

# Painel de perícias criado programaticamente
var _pericias_scroll: ScrollContainer = null
var _pericias_panel_detalhe: VBoxContainer = null  # para detalhe da árvore de classe

func _ready() -> void:
	label_titulo.text = "Skills"
	btn_voltar.pressed.connect(_on_voltar)
	btn_usar.pressed.connect(_on_usar)
	btn_fechar_det.pressed.connect(func(): panel_detalhe.hide())
	panel_detalhe.hide()

	_setup_tabs()
	_build_list()
	_atualizar_arvores()
	_build_pericias_ui()

func _setup_tabs() -> void:
	var ui: Control = $CanvasLayer/UI

	# Empurra os nós existentes para baixo
	label_arvores.offset_top    = 68.0
	label_arvores.offset_bottom = 146.0
	scroll.offset_top           = 150.0
	scroll.offset_bottom        = 710.0

	# Barra de abas
	var tab_row = HBoxContainer.new()
	tab_row.name = "TabRow"
	tab_row.position = Vector2(10, 40)

	var btn_grim = Button.new()
	btn_grim.name = "BtnTabGrimorios"
	btn_grim.text = "Grimórios"
	btn_grim.custom_minimum_size = Vector2(120, 26)
	btn_grim.pressed.connect(func(): _mudar_aba("grimorios"))
	tab_row.add_child(btn_grim)

	var btn_per = Button.new()
	btn_per.name = "BtnTabPericias"
	btn_per.text = "Perícias"
	btn_per.custom_minimum_size = Vector2(120, 26)
	btn_per.pressed.connect(func(): _mudar_aba("pericias"))
	tab_row.add_child(btn_per)

	ui.add_child(tab_row)

	# Scroll de perícias (mesma posição do scroll de grimórios)
	_pericias_scroll = ScrollContainer.new()
	_pericias_scroll.name = "PericiaScroll"
	_pericias_scroll.offset_left   = 10.0
	_pericias_scroll.offset_top    = 68.0
	_pericias_scroll.offset_right  = 460.0
	_pericias_scroll.offset_bottom = 720.0
	_pericias_scroll.visible = false

	var pericias_box = VBoxContainer.new()
	pericias_box.name = "PericiaBox"
	pericias_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_pericias_scroll.add_child(pericias_box)
	ui.add_child(_pericias_scroll)

	# Painel de detalhe da árvore de classe (sobre tudo o resto)
	_pericias_panel_detalhe = VBoxContainer.new()
	_pericias_panel_detalhe.name = "PericiaDetalhe"
	_pericias_panel_detalhe.position = Vector2(10, 68)
	_pericias_panel_detalhe.size = Vector2(450, 652)
	_pericias_panel_detalhe.visible = false
	ui.add_child(_pericias_panel_detalhe)

func _mudar_aba(aba: String) -> void:
	_aba_atual = aba
	var is_grim = aba == "grimorios"
	label_arvores.visible = is_grim
	scroll.visible        = is_grim
	panel_detalhe.visible = false

	if _pericias_scroll:
		_pericias_scroll.visible = not is_grim
	if _pericias_panel_detalhe:
		_pericias_panel_detalhe.visible = false

	if not is_grim:
		_atualizar_pericias()

# ==========================================
# ABA GRIMÓRIOS (lógica original)
# ==========================================
func _build_list() -> void:
	for child in list_box.get_children():
		child.queue_free()

	var grimoires_no_inventario: Array = GameData.inventory.filter(
		func(id): return SkillDatabase.is_grimoire(id)
	)

	if grimoires_no_inventario.is_empty():
		var lbl = Label.new()
		lbl.text = "Nenhum grimório no inventário."
		list_box.add_child(lbl)
		return

	for gid in grimoires_no_inventario:
		var gdata = SkillDatabase.get_grimoire(gid)
		var row   = HBoxContainer.new()

		var icon_lbl = Label.new()
		icon_lbl.custom_minimum_size = Vector2(30, 0)
		match gdata.get("tipo_grimorio", ""):
			"amarelo": icon_lbl.text = "🟡"
			"azul":    icon_lbl.text = "🔵"
			"verde":   icon_lbl.text = "🟢"
		row.add_child(icon_lbl)

		var nome_lbl = Label.new()
		nome_lbl.text = gdata.get("nome", gid)
		nome_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(nome_lbl)

		var btn = Button.new()
		btn.text = "Ver"
		btn.pressed.connect(func(): _on_ver_grimoire(gid))
		row.add_child(btn)

		list_box.add_child(row)

func _on_ver_grimoire(gid: String) -> void:
	_selected_grimoire = gid
	var gdata = SkillDatabase.get_grimoire(gid)
	var lines: Array = []

	lines.append(gdata.get("nome", gid) + "\n")
	match gdata.get("tipo_grimorio", ""):
		"amarelo":
			lines.append("Tipo: Grimório Amarelo\n")
			lines.append("Desbloqueia a árvore de habilidades.\n\n")
			var tree = SkillDatabase.get_tree_data(gdata.get("tree_id", ""))
			if not tree.is_empty():
				lines.append("Árvore: %s\n" % tree["nome"])
				lines.append("%s\n\n" % tree["descricao"])
				lines.append("Habilidades que serão desbloqueadas:\n")
				for sid in SkillDatabase.skills_in_tree(gdata["tree_id"]):
					var s       = SkillDatabase.get_skill(sid)
					var prereq  = s.get("prereq", "")
					var req_str = ""
					if prereq != "":
						var pname = SkillDatabase.get_skill(prereq).get("nome", prereq)
						req_str = " — req: %s lv%d" % [pname, s.get("prereq_level", 1)]
					lines.append("  • %s (MP %d)%s\n" % [s["nome"], s["mp_cost"], req_str])
			if GameData.player_skills["trees"].has(gdata.get("tree_id", "")):
				lines.append("\n⚠ Árvore já desbloqueada.")
				btn_usar.disabled = true
			else:
				btn_usar.disabled = false
		"verde":
			lines.append("Tipo: Grimório Verde\n")
			lines.append("Ensina uma habilidade avulsa.\n\n")
			var s = SkillDatabase.get_skill(gdata.get("skill_id", ""))
			if not s.is_empty():
				lines.append("Habilidade: %s\n" % s["nome"])
				lines.append("MP: %d\n" % s["mp_cost"])
				lines.append("%s\n" % s.get("descricao", ""))
			if GameData.player_skills["skill_levels"].get(gdata.get("skill_id", ""), 0) > 0:
				lines.append("\n⚠ Habilidade já aprendida.")
				btn_usar.disabled = true
			else:
				btn_usar.disabled = false
		"azul":
			lines.append("Tipo: Grimório Azul\n")
			lines.append("Expande uma árvore existente.\n")
			btn_usar.disabled = false

	label_detalhe.text = "".join(lines)
	panel_detalhe.show()

func _on_usar() -> void:
	if _selected_grimoire == "":
		return
	var erro = GameData.usar_grimorio_jogador(_selected_grimoire)
	if erro != "":
		label_detalhe.text += "\n\n❌ %s" % erro
		return

	GameData.inventory.erase(_selected_grimoire)
	GameData.save()
	panel_detalhe.hide()
	_selected_grimoire = ""
	_build_list()
	_atualizar_arvores()

func _atualizar_arvores() -> void:
	for child in label_arvores.get_children():
		child.queue_free()

	var trees = GameData.player_skills["trees"]
	if trees.is_empty():
		var lbl = Label.new()
		lbl.text = "Árvores ativas: nenhuma"
		label_arvores.add_child(lbl)
		return
	for tid in trees:
		var t     = SkillDatabase.get_tree_data(tid)
		var entry = trees[tid]
		var lvl   = SkillDatabase.tree_level_from_xp(tid, entry.get("xp", 0))
		var pts   = entry.get("points", 0)
		var row   = HBoxContainer.new()

		var lbl = Label.new()
		lbl.text = "  %s  Lv%d  Pts:%d" % [t.get("nome", tid), lvl, pts]
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(lbl)

		var btn = Button.new()
		btn.text = "Ver Árvore"
		btn.pressed.connect(func(): _open_tree(tid))
		row.add_child(btn)

		label_arvores.add_child(row)

func _open_tree(tid: String) -> void:
	var scene = load("res://Scenes/SkillTreeScreen.tscn").instantiate()
	scene.init(tid)
	get_tree().get_root().add_child(scene)
	get_tree().current_scene = scene
	queue_free()

# ==========================================
# ABA PERÍCIAS
# ==========================================
func _build_pericias_ui() -> void:
	pass  # built lazily on first show

func _atualizar_pericias() -> void:
	if _pericias_scroll == null:
		return
	var box = _pericias_scroll.get_node_or_null("PericiaBox") as VBoxContainer
	if box == null:
		return
	for child in box.get_children():
		child.queue_free()

	var has_any = false

	# ── MAGIAS ──────────────────────────────────────────────────
	var trees = GameData.player_skills["trees"]
	if not trees.is_empty():
		has_any = true
		_add_header(box, "MAGIAS")
		for tid in trees:
			var t     = SkillDatabase.get_tree_data(tid)
			var entry = trees[tid]
			var lvl   = SkillDatabase.tree_level_from_xp(tid, entry.get("xp", 0))
			var pts   = entry.get("points", 0)

			var row = HBoxContainer.new()

			var lbl_nome = Label.new()
			lbl_nome.text = t.get("nome", tid)
			lbl_nome.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			lbl_nome.modulate = Color(0.6, 0.8, 1.0)
			row.add_child(lbl_nome)

			var lbl_lv = Label.new()
			lbl_lv.text = "Lv %d" % lvl
			lbl_lv.custom_minimum_size = Vector2(60, 0)
			row.add_child(lbl_lv)

			if pts > 0:
				var lbl_pts = Label.new()
				lbl_pts.text = " ✦%d pts" % pts
				lbl_pts.modulate = Color(1.0, 0.9, 0.3)
				row.add_child(lbl_pts)

			var btn = Button.new()
			btn.text = "Ver Árvore"
			btn.pressed.connect(func(): _open_tree(tid))
			row.add_child(btn)

			box.add_child(row)
		box.add_child(HSeparator.new())

	# ── PERÍCIAS COM ARMAS ──────────────────────────────────────
	var weapon_profs = GameData.weapon_proficiency
	if not weapon_profs.is_empty():
		has_any = true
		_add_header(box, "PERÍCIAS COM ARMAS")
		for wclass in weapon_profs:
			var data  = weapon_profs[wclass]
			var level = data.get("level", 0)
			if level == 0:
				continue

			var nome  = ProficiencyDatabase.get_display_name(wclass, data)
			var tier  = data.get("tier", 0)
			var bonus = data.get("bonus", 0)
			var pts   = data.get("points", 0)
			var promo = data.get("promo_ready", false)

			var card = VBoxContainer.new()
			card.add_theme_constant_override("separation", 2)

			# Linha principal
			var row = HBoxContainer.new()
			var lbl_nome = Label.new()
			lbl_nome.text = nome
			lbl_nome.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			var nome_color = Color(0.9, 0.8, 0.4) if tier == 0 else (Color(0.5, 1.0, 0.5) if tier == 1 else Color(1.0, 0.5, 0.2))
			lbl_nome.modulate = nome_color
			row.add_child(lbl_nome)

			var lbl_lv = Label.new()
			lbl_lv.text = "Lv %d" % level
			lbl_lv.custom_minimum_size = Vector2(55, 0)
			row.add_child(lbl_lv)

			var lbl_bonus = Label.new()
			lbl_bonus.text = "+%d ATQ" % bonus
			lbl_bonus.modulate = Color(1.0, 0.6, 0.3)
			lbl_bonus.custom_minimum_size = Vector2(65, 0)
			row.add_child(lbl_bonus)

			if pts > 0:
				var lbl_pts = Label.new()
				lbl_pts.text = " ✦%d" % pts
				lbl_pts.modulate = Color(1.0, 0.9, 0.3)
				row.add_child(lbl_pts)

			if tier >= 1:
				var btn = Button.new()
				btn.text = "Ver Skills"
				btn.pressed.connect(func(): _abrir_detalhe_classe(wclass))
				row.add_child(btn)
			card.add_child(row)

			# XP bar
			var xp_needed = ProficiencyDatabase.xp_to_level_up(tier)
			var xp_bar = ProgressBar.new()
			xp_bar.custom_minimum_size = Vector2(0, 10)
			xp_bar.max_value = xp_needed
			xp_bar.value     = data.get("xp", 0)
			xp_bar.show_percentage = false
			card.add_child(xp_bar)

			# Promoção disponível
			if promo:
				var lbl_promo = Label.new()
				lbl_promo.text = "⚔ MISSÃO DE PROMOÇÃO DISPONÍVEL! (veja o Quadro de Missões)"
				lbl_promo.modulate = Color(1.0, 0.8, 0.2)
				lbl_promo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				card.add_child(lbl_promo)

			box.add_child(card)
			box.add_child(HSeparator.new())

	if not has_any:
		var lbl = Label.new()
		lbl.text = "Nenhuma perícia desbloqueada ainda.\n\nUse grimórios para desbloquear magias.\nLute com armas para ganhar proficiência."
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lbl.modulate = Color(0.6, 0.6, 0.6)
		box.add_child(lbl)

func _abrir_detalhe_classe(weapon_class: String) -> void:
	if _pericias_panel_detalhe == null:
		return

	for child in _pericias_panel_detalhe.get_children():
		child.queue_free()
	_pericias_panel_detalhe.show()
	_pericias_scroll.hide()

	var data  = GameData.weapon_proficiency.get(weapon_class, {})
	var nome  = ProficiencyDatabase.get_display_name(weapon_class, data)
	var tier  = data.get("tier", 0)
	var available_tiers = ProficiencyDatabase.get_available_skill_tier_count(data)

	# Botão voltar
	var btn_back = Button.new()
	btn_back.text = "← Voltar"
	btn_back.pressed.connect(func():
		_pericias_panel_detalhe.hide()
		_pericias_scroll.show()
	)
	_pericias_panel_detalhe.add_child(btn_back)

	var lbl_nome = Label.new()
	lbl_nome.text = "Árvore: %s" % nome
	lbl_nome.add_theme_font_size_override("font_size", 16)
	_pericias_panel_detalhe.add_child(lbl_nome)

	var lbl_info = Label.new()
	lbl_info.text = "Pontos disponíveis: %d  |  Tiers disponíveis: %d/5" % [
		data.get("points", 0), available_tiers
	]
	lbl_info.modulate = Color(0.75, 0.9, 0.75)
	_pericias_panel_detalhe.add_child(lbl_info)

	_pericias_panel_detalhe.add_child(HSeparator.new())

	var scroll = ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var inner = VBoxContainer.new()
	inner.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	for t_idx in range(5):
		var skills = ProficiencyDatabase.get_skill_tier(weapon_class, t_idx)
		var unlocked = t_idx < available_tiers

		var tier_lbl = Label.new()
		tier_lbl.text = "── Tier %d %s ──" % [t_idx + 1, "(desbloqueado)" if unlocked else "(Lv %d necessário)" % ((t_idx + 1) * 5)]
		tier_lbl.modulate = Color(0.9, 0.8, 0.4) if unlocked else Color(0.4, 0.4, 0.4)
		inner.add_child(tier_lbl)

		for skill_name in skills:
			var skill_row = HBoxContainer.new()
			var lbl = Label.new()
			lbl.text = "  • %s" % skill_name
			lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			lbl.modulate = Color.WHITE if unlocked else Color(0.35, 0.35, 0.35)
			skill_row.add_child(lbl)

			if unlocked:
				var btn = Button.new()
				btn.text = "Aprender"
				btn.disabled = data.get("points", 0) <= 0 or data.get("skills", {}).has(skill_name)
				if data.get("skills", {}).has(skill_name):
					btn.text = "Aprendida ✓"
				var sn = skill_name
				btn.pressed.connect(func(): _aprender_skill_classe(weapon_class, sn))
				skill_row.add_child(btn)
			inner.add_child(skill_row)

		inner.add_child(HSeparator.new())

	scroll.add_child(inner)
	_pericias_panel_detalhe.add_child(scroll)

func _aprender_skill_classe(weapon_class: String, skill_name: String) -> void:
	var data = GameData.weapon_proficiency.get(weapon_class, {})
	if data.get("points", 0) <= 0:
		return
	if data.get("skills", {}).has(skill_name):
		return
	data["points"] -= 1
	data["skills"][skill_name] = 1
	GameData.save()
	_abrir_detalhe_classe(weapon_class)  # recarrega

func _add_header(parent: VBoxContainer, title: String) -> void:
	var lbl = Label.new()
	lbl.text = "━━ %s ━━" % title
	lbl.modulate = Color(0.9, 0.8, 0.4)
	parent.add_child(lbl)

func _on_voltar() -> void:
	get_tree().change_scene_to_file("res://Scenes/CityMap.tscn")
