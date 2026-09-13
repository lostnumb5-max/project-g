extends Node

# ==========================================
# BANCO DE CLASSES E PROFICIÊNCIAS
# tier 0 = Caminho (path), levels 1-9 → promoção automática ao level 10
# tier 1 = Classe    (class), levels 1-39 → missão de promoção ao lv 40
# tier 2 = Avançada  (advanced), levels indefinidos
# ==========================================

const WEAPON_CLASSES: Dictionary = {
	"espada": {
		"path_name": "Caminho da Espada",
		"tiers": [
			{"name": "Espadachim", "promote_at": 10, "promo_mission": "promo_espadachim"},
			{"name": "Cruzado",    "promote_at": 40, "promo_mission": "promo_cruzado"},
		],
		"skill_tiers": [
			["Corte Diagonal", "Postura Defensiva", "Investida"],
			["Golpe Duplo", "Endurecer", "Raio de Aço"],
			["Lâmina Giratória", "Resiliência", "Contraataque"],
			["Fúria do Espadachim", "Barreira de Fé", "Impulso"],
			["Rompimento", "Guardião de Aço", "Fúria Final"],
		],
	},
	"adaga": {
		"path_name": "Caminho da Adaga",
		"tiers": [
			{"name": "Assassino", "promote_at": 10, "promo_mission": "promo_assassino"},
			{"name": "Sicário",   "promote_at": 40, "promo_mission": "promo_sicario"},
		],
		"skill_tiers": [
			["Ataque Furtivo", "Velocidade", "Veneno Leve"],
			["Sombra Rápida", "Silêncio", "Golpe nas Costas"],
			["Dissimulação", "Veneno Forte", "Trilha Morta"],
			["Execução", "Névoa", "Instinto de Sombra"],
			["Dança da Morte", "Veneno Letal", "Predador das Sombras"],
		],
	},
	"arco": {
		"path_name": "Caminho do Arco",
		"tiers": [
			{"name": "Arqueiro", "promote_at": 10, "promo_mission": "promo_arqueiro"},
			{"name": "Caçador",  "promote_at": 40, "promo_mission": "promo_cacador"},
		],
		"skill_tiers": [
			["Tiro Preciso", "Olho de Águia", "Disparo Rápido"],
			["Flecha Dupla", "Tiro Penetrante", "Chuva de Flechas"],
			["Rastreio", "Armadilha", "Flecha Envenenada"],
			["Snipe", "Emboscada", "Ímpeto do Caçador"],
			["Flecha da Morte", "Instinto Animal", "Rajada Final"],
		],
	},
	"lanca": {
		"path_name": "Caminho da Lança",
		"tiers": [
			{"name": "Lanceiro",  "promote_at": 10, "promo_mission": "promo_lanceiro"},
			{"name": "Cavaleiro", "promote_at": 40, "promo_mission": "promo_cavaleiro"},
		],
		"skill_tiers": [
			["Estocada", "Barreira de Lança", "Alcance Estendido"],
			["Lança Giratória", "Cobertura", "Golpe de Tiro"],
			["Perfurar Armadura", "Formação", "Pressão Contínua"],
			["Tempestade de Lanças", "Resolução", "Carga de Cavaleiro"],
			["Lança Sagrada", "Honra Inabalável", "Estouro Final"],
		],
	},
	"maca": {
		"path_name": "Caminho da Maça",
		"tiers": [
			{"name": "Guerreiro", "promote_at": 10, "promo_mission": "promo_guerreiro"},
			{"name": "Campeão",   "promote_at": 40, "promo_mission": "promo_campeao"},
		],
		"skill_tiers": [
			["Golpe Pesado", "Casca Grossa", "Intimidação"],
			["Golpe em Área", "Muralha de Carne", "Berserker"],
			["Esmagamento", "Defesa Total", "Grito de Guerra"],
			["Golpe da Terra", "Espírito Inquebrável", "Aura do Guerreiro"],
			["Fúria Implacável", "Inquebrável", "Golpe do Destino"],
		],
	},
}

# Missões de promoção de classe
# Aparecem automaticamente ao atingir o nível de promoção
const PROMOTION_MISSIONS: Dictionary = {
	"promo_espadachim": {
		"id": "promo_espadachim",
		"titulo": "A Prova do Espadachim",
		"historia": (
			"Você dominou os fundamentos do uso da espada.\n\n"
			+ "Mas um título não se ganha com treino — se ganha com sangue.\n\n"
			+ "O mestre dos espadachins te desafia: vá ao quinto andar da torre "
			+ "portando sua espada e retorne vivo. Só então você será digno do nome."
		),
		"objetivo": {"tipo": "clear_floor", "floor": 5, "weapon_required": "espada",
					 "desc": "Limpar o Andar 5 com espada equipada"},
		"recompensa": {"den": 300, "xp": 800, "items": []},
		"weapon_class": "espada", "from_tier": 0,
	},
	"promo_cruzado": {
		"id": "promo_cruzado",
		"titulo": "O Chamado do Cruzado",
		"historia": (
			"Você alcançou o auge como Espadachim. Ninguém na cidade é mais habilidoso.\n\n"
			+ "Mas um velho mensageiro em armadura enferrujada te entrega um pergaminho "
			+ "com um único selo: o de uma ordem antiga que não existe há séculos.\n\n"
			+ "\"O oitavo andar guarda um guardião que só reconhece a lâmina de um verdadeiro Cruzado.\""
		),
		"objetivo": {"tipo": "clear_floor", "floor": 8, "weapon_required": "espada",
					 "desc": "Limpar o Andar 8 com espada equipada"},
		"recompensa": {"den": 1000, "xp": 3000, "items": ["espada_sombria"]},
		"weapon_class": "espada", "from_tier": 1,
	},
	"promo_assassino": {
		"id": "promo_assassino",
		"titulo": "Primeira Sombra",
		"historia": (
			"Você se move com a agilidade de um predador. Mas uma adaga não mata sozinha — "
			+ "mata quem a empunha com intenção absoluta.\n\n"
			+ "Uma figura mascarada aparece na sua cela durante a noite. "
			+ "\"Limpe o quarto andar. Sem aliados. Só você e sua lâmina.\""
		),
		"objetivo": {"tipo": "clear_floor", "floor": 4, "weapon_required": "adaga",
					 "desc": "Limpar o Andar 4 com adaga equipada"},
		"recompensa": {"den": 300, "xp": 800, "items": []},
		"weapon_class": "adaga", "from_tier": 0,
	},
	"promo_arqueiro": {
		"id": "promo_arqueiro",
		"titulo": "O Olho que Não Falha",
		"historia": (
			"Sua mira está calibrada e seus pulmões controlados.\n\n"
			+ "Um velho arqueiro de cabelos brancos aparece no portão da guilda. "
			+ "Sem palavras, aponta para a torre. Então coloca três flechas no chão.\n\n"
			+ "\"Quinto andar. Três flechas. Não volte com mais.\""
		),
		"objetivo": {"tipo": "clear_floor", "floor": 5, "weapon_required": "arco",
					 "desc": "Limpar o Andar 5 com arco equipado"},
		"recompensa": {"den": 300, "xp": 800, "items": []},
		"weapon_class": "arco", "from_tier": 0,
	},
	"promo_lanceiro": {
		"id": "promo_lanceiro",
		"titulo": "A Dança da Lança",
		"historia": (
			"Uma lança é extensão do corpo, não da mão.\n\n"
			+ "Um ex-soldado imperial — agora aposentado e bêbado — te desafia "
			+ "a ir ao quinto andar e voltar sem uma cicatriz nova.\n\n"
			+ "\"Faça isso e eu te ensino o que nenhum livro ensina.\""
		),
		"objetivo": {"tipo": "clear_floor", "floor": 5, "weapon_required": "lanca",
					 "desc": "Limpar o Andar 5 com lança equipada"},
		"recompensa": {"den": 300, "xp": 800, "items": []},
		"weapon_class": "lanca", "from_tier": 0,
	},
	"promo_guerreiro": {
		"id": "promo_guerreiro",
		"titulo": "Sangue e Ferro",
		"historia": (
			"A maça não é uma arma elegante. É uma ferramenta de destruição pura.\n\n"
			+ "Um gigante de dois metros aparece na porta da guilda com uma marca de batalha "
			+ "gravada no peito e uma maça do tamanho de um homem no ombro.\n\n"
			+ "\"Quarto andar. Sozinho. Se vier de volta, posso chamar de guerreiro.\""
		),
		"objetivo": {"tipo": "clear_floor", "floor": 4, "weapon_required": "maca",
					 "desc": "Limpar o Andar 4 com maça equipada"},
		"recompensa": {"den": 300, "xp": 800, "items": []},
		"weapon_class": "maca", "from_tier": 0,
	},
}

# ==========================================
# API
# ==========================================
func xp_to_level_up(tier: int) -> int:
	match tier:
		0: return 50
		1: return 200
		2: return 400
	return 50

func get_display_name(weapon_class: String, data: Dictionary) -> String:
	var cdata = WEAPON_CLASSES.get(weapon_class, {})
	var tier  = data.get("tier", 0)
	if tier == 0:
		return cdata.get("path_name", weapon_class)
	var tiers = cdata.get("tiers", [])
	var idx   = tier - 1
	if idx < tiers.size():
		return tiers[idx].get("name", weapon_class)
	return weapon_class

func get_available_skill_tier_count(data: Dictionary) -> int:
	if data.get("tier", 0) < 1:
		return 0
	return mini(data.get("level", 0) / 5, 5)

func get_skill_tier(weapon_class: String, tier_idx: int) -> Array:
	var skill_tiers = WEAPON_CLASSES.get(weapon_class, {}).get("skill_tiers", [])
	if tier_idx < skill_tiers.size():
		return skill_tiers[tier_idx]
	return []

func get_promo_mission(weapon_class: String, from_tier: int) -> Dictionary:
	var cdata = WEAPON_CLASSES.get(weapon_class, {})
	var tiers = cdata.get("tiers", [])
	if from_tier >= tiers.size():
		return {}
	var mission_id = tiers[from_tier].get("promo_mission", "")
	return PROMOTION_MISSIONS.get(mission_id, {})

func get_promote_at(weapon_class: String, tier: int) -> int:
	var tiers = WEAPON_CLASSES.get(weapon_class, {}).get("tiers", [])
	if tier < tiers.size():
		return tiers[tier].get("promote_at", 9999)
	return 9999
