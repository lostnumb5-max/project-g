extends Node

# ==========================================
# BANCO DE DADOS DE ITENS
# Adicione novos itens aqui. O ID é a chave.
# tipo: deve corresponder ao nome do TipoEquipamento em Equipamento.gd
# ==========================================

const ITEMS: Dictionary = {
	# ── ARMAS DIREITAS ───────────────────────────────────────
	"espada_ferro": {
		"nome":      "Espada de Ferro",
		"tipo":      "ARMA_DIR",
		"raridade":  "comum",
		"ataque":    20,
		"defesa":    0,
		"peso":      5,
		"preco":     50,
		"descricao": "Uma espada básica de ferro forjado.",
	},
	"adaga_osso": {
		"nome":      "Adaga de Osso",
		"tipo":      "ARMA_DIR",
		"raridade":  "comum",
		"ataque":    13,
		"defesa":    0,
		"peso":      2,
		"preco":     25,
		"descricao": "Leve e rápida. Feita de osso de monstro.",
	},

	# ── ARMAS ESQUERDAS / ESCUDOS ────────────────────────────
	"escudo_madeira": {
		"nome":      "Escudo de Madeira",
		"tipo":      "ARMA_ESQ",
		"raridade":  "comum",
		"ataque":    0,
		"defesa":    8,
		"peso":      4,
		"preco":     35,
		"descricao": "Proteção simples, mas confiável.",
	},
	"escudo_ferro": {
		"nome":      "Escudo de Ferro",
		"tipo":      "ARMA_ESQ",
		"raridade":  "raro",
		"ataque":    0,
		"defesa":    15,
		"peso":      8,
		"preco":     80,
		"descricao": "Pesado, mas absorve muito dano.",
	},

	# ── CAPACETES ────────────────────────────────────────────
	"elmo_couro": {
		"nome":           "Elmo de Couro",
		"tipo":           "CAPACETE",
		"raridade":       "comum",
		"ataque":         0,
		"defesa":         3,
		"peso":           2,
		"preco":          20,
		"descricao":      "Proteção mínima para a cabeça.",
		"ocultar_cabelo": true,
		"bonus":          {},
		"visual":         {
			"set": "Noob/01",
			"regioes_m": {"Head_F": Rect2(61, 112, 35, 17), "Head_B": Rect2(0,0,0,0)},
			"regioes_f": {"Head_F": Rect2(64, 10, 36, 16), "Head_B": Rect2(0,0,0,0)},
		},
	},

	# ── TORSOS ───────────────────────────────────────────────
	"armadura_couro": {
		"nome":      "Armadura de Couro",
		"tipo":      "TORSO",
		"raridade":  "comum",
		"ataque":    0,
		"defesa":    5,
		"peso":      6,
		"preco":     45,
		"descricao": "Leve e flexível.",
		"bonus":     {"constituicao": 1},
		"visual":    {
			"set": "Noob/01", 
			"regioes_m": {
				"Torso_Arm": Rect2(21, 114, 25, 25),
				"Barriga_Arm": Rect2(22, 148, 24, 14),
				"Quadril_Arm": Rect2(18,167, 31, 22)},
			"regioes_f": {
				"Torso_Arm": Rect2(21, 115, 26, 23),
				"Barriga_Arm": Rect2(21, 146, 20, 14),
				"Quadril_Arm": Rect2(46,125, 36, 65),
				"Ombro_D_Arm": Rect2(79,81, 11, 11),
				"Braco_D_Arm": Rect2(80, 102, 16, 17),
				"Ombro_E_Arm": Rect2(79,81, 11, 11),
				"Braco_E_Arm": Rect2(80, 102, 16, 17)},
			}
	},

	# ── LUVAS ────────────────────────────────────────────────
	"luvas_couro": {
		"nome":      "Luvas de Couro",
		"tipo":      "LUVAS",
		"raridade":  "comum",
		"ataque":    0,
		"defesa":    2,
		"peso":      1,
		"preco":     15,
		"descricao": "Proteção básica para as mãos.",
		"bonus":     {},
		"visual":    {"set": "Noob/01", "regioes": {}},
	},

	# ── BOTAS ────────────────────────────────────────────────
	"botas_couro": {
		"nome":      "Botas de Couro",
		"tipo":      "BOTAS",
		"raridade":  "comum",
		"ataque":    0,
		"defesa":    2,
		"peso":      2,
		"preco":     15,
		"descricao": "Confortáveis e resistentes.",
		"bonus":     {"agilidade": 1},
		"visual":    {"set": "Noob/01", "regioes": {}},
	},

	# ── ACESSÓRIOS ───────────────────────────────────────────
	"colar_protetor": {
		"nome":      "Colar Protetor",
		"tipo":      "COLAR",
		"raridade":  "comum",
		"ataque":    0,
		"defesa":    4,
		"peso":      0,
		"preco":     30,
		"descricao": "Um colar com um amuleto protetor.",
	},
	"anel_forca": {
		"nome":      "Anel da Força",
		"tipo":      "ANEL_DIR",
		"raridade":  "raro",
		"ataque":    5,
		"defesa":    0,
		"peso":      0,
		"preco":     40,
		"descricao": "Aumenta ligeiramente o poder de ataque.",
	},
	"brincos_prata": {
		"nome":      "Brincos de Prata",
		"tipo":      "BRINCOS",
		"raridade":  "comum",
		"ataque":    0,
		"defesa":    3,
		"peso":      0,
		"preco":     25,
		"descricao": "Proteção mágica básica.",
	},

	# ── RANK E — Bronze (andares 3-4) ───────────────────────
	"escudo_bronze": {
		"nome":      "Escudo de Bronze",
		"tipo":      "ARMA_ESQ",
		"raridade":  "comum",
		"ataque":    0,
		"defesa":    10,
		"peso":      6,
		"preco":     55,
		"descricao": "Mais resistente que madeira, menos pesado que ferro.",
	},
	"armadura_bronze": {
		"nome":      "Armadura de Bronze",
		"tipo":      "TORSO",
		"raridade":  "comum",
		"ataque":    0,
		"defesa":    7,
		"peso":      7,
		"preco":     65,
		"descricao": "Proteção intermediária forjada em bronze.",
	},
	"elmo_bronze": {
		"nome":           "Elmo de Bronze",
		"tipo":           "CAPACETE",
		"raridade":       "comum",
		"ataque":         0,
		"defesa":         5,
		"peso":           3,
		"preco":          38,
		"descricao":      "Capacete pesado mas confiável.",
		"ocultar_cabelo": true,
	},

	# ── RANK D — Aço / Osso (andares 5-6) ───────────────────
	"espada_aco": {
		"nome":      "Espada de Aço",
		"tipo":      "ARMA_DIR",
		"raridade":  "incomum",
		"ataque":    28,
		"defesa":    0,
		"peso":      6,
		"preco":     95,
		"descricao": "Aço temperado. Corte preciso.",
	},
	"arco_osseo": {
		"nome":      "Arco de Osso",
		"tipo":      "ARMA_DIR",
		"raridade":  "incomum",
		"ataque":    22,
		"defesa":    0,
		"peso":      3,
		"preco":     70,
		"descricao": "Arco esculpido em osso de monstro. Ataque à distância.",
	},
	"escudo_aco": {
		"nome":      "Escudo de Aço",
		"tipo":      "ARMA_ESQ",
		"raridade":  "incomum",
		"ataque":    0,
		"defesa":    20,
		"peso":      9,
		"preco":     115,
		"descricao": "Escudo pesado forjado em aço.",
	},
	"armadura_aco": {
		"nome":      "Armadura de Aço",
		"tipo":      "TORSO",
		"raridade":  "incomum",
		"ataque":    0,
		"defesa":    10,
		"peso":      10,
		"preco":     105,
		"descricao": "Proteção sólida de aço temperado.",
	},
	"elmo_osseo": {
		"nome":           "Elmo Ósseo",
		"tipo":           "CAPACETE",
		"raridade":       "incomum",
		"ataque":         0,
		"defesa":         6,
		"peso":           3,
		"preco":          50,
		"descricao":      "Construído com crânios de monstros. Assustador.",
		"ocultar_cabelo": true,
	},

	# ── RANK C — Lagarto (andares 7-8) ───────────────────────
	"garra_lagarta": {
		"nome":      "Garra de Lagarto",
		"tipo":      "ARMA_DIR",
		"raridade":  "raro",
		"ataque":    36,
		"defesa":    0,
		"peso":      4,
		"preco":     175,
		"descricao": "Garra afiada arrancada de um lagarto duelista.",
	},
	"escama_lagarta": {
		"nome":      "Peitoral de Escamas",
		"tipo":      "TORSO",
		"raridade":  "raro",
		"ataque":    0,
		"defesa":    14,
		"peso":      8,
		"preco":     190,
		"descricao": "Escamas resistentes ao fogo e ao veneno.",
	},
	"amuleto_veneno": {
		"nome":      "Amuleto Venenoso",
		"tipo":      "COLAR",
		"raridade":  "raro",
		"ataque":    0,
		"defesa":    6,
		"peso":      0,
		"preco":     130,
		"descricao": "Imbuído com toxinas da Bruxa Lagarta.",
	},
	"anel_agilidade": {
		"nome":      "Anel da Agilidade",
		"tipo":      "ANEL_ESQ",
		"raridade":  "raro",
		"ataque":    4,
		"defesa":    0,
		"peso":      0,
		"preco":     95,
		"descricao": "Aumenta a velocidade de reação.",
	},

	# ── RANK B — Sombrio (andar 9) ───────────────────────────
	"espada_sombria": {
		"nome":      "Espada Sombria",
		"tipo":      "ARMA_DIR",
		"raridade":  "raro",
		"ataque":    48,
		"defesa":    0,
		"peso":      7,
		"preco":     320,
		"descricao": "Forjada em metal negro. Absorve luz.",
	},
	"escudo_sombrio": {
		"nome":      "Escudo Sombrio",
		"tipo":      "ARMA_ESQ",
		"raridade":  "raro",
		"ataque":    0,
		"defesa":    25,
		"peso":      10,
		"preco":     340,
		"descricao": "Escudo negro que parece beber o golpe inimigo.",
	},
	"armadura_sombria": {
		"nome":      "Armadura Sombria",
		"tipo":      "TORSO",
		"raridade":  "raro",
		"ataque":    0,
		"defesa":    18,
		"peso":      12,
		"preco":     360,
		"descricao": "Armadura dos Cavaleiros Sombrios.",
	},
	"elmo_sombrio": {
		"nome":      "Elmo Sombrio",
		"tipo":      "CAPACETE",
		"raridade":  "raro",
		"ataque":    0,
		"defesa":    10,
		"peso":      5,
		"preco":     230,
		"descricao": "Viseira fechada. Causa medo nos inimigos.",
	},

	# ── RANK A — Demoníaco (andar 10) ────────────────────────
	"lanca_demonia": {
		"nome":      "Lança Demoníaca",
		"tipo":      "ARMA_DIR",
		"raridade":  "épico",
		"ataque":    62,
		"defesa":    0,
		"peso":      8,
		"preco":     520,
		"descricao": "Forjada no abismo. Pulsa com energia maligna.",
	},
	"escudo_demonio": {
		"nome":      "Escudo do Demônio",
		"tipo":      "ARMA_ESQ",
		"raridade":  "épico",
		"ataque":    0,
		"defesa":    28,
		"peso":      14,
		"preco":     480,
		"descricao": "Feito da carapaça de um demônio antigo.",
	},
	"armadura_demonia": {
		"nome":      "Armadura Demoníaca",
		"tipo":      "TORSO",
		"raridade":  "épico",
		"ataque":    0,
		"defesa":    24,
		"peso":      15,
		"preco":     600,
		"descricao": "Concede resistência sobrenatural ao portador.",
	},
	"coroa_demonia": {
		"nome":      "Coroa Demoníaca",
		"tipo":      "CAPACETE",
		"raridade":  "épico",
		"ataque":    0,
		"defesa":    14,
		"peso":      5,
		"preco":     420,
		"descricao": "Símbolo de um antigo poder demoníaco.",
	},
	"anel_demonio": {
		"nome":      "Anel do Demônio",
		"tipo":      "ANEL_DIR",
		"raridade":  "épico",
		"ataque":    15,
		"defesa":    0,
		"peso":      0,
		"preco":     450,
		"descricao": "Amplifica o poder destrutivo do portador.",
	},

	# ── MATERIAIS DE FABRICAÇÃO ──────────────────────────────
	# Rank F
	"couro_bruto": {
		"nome": "Couro Bruto", "tipo": "material", "raridade": "comum",
		"preco": 8, "descricao": "Couro cru de monstros frágeis.",
	},
	"osso_triturado": {
		"nome": "Osso Triturado", "tipo": "material", "raridade": "comum",
		"preco": 6, "descricao": "Fragmentos de osso moído.",
	},
	"lingote_ferro": {
		"nome": "Lingote de Ferro", "tipo": "material", "raridade": "comum",
		"preco": 12, "descricao": "Ferro fundido e moldado em barra.",
	},
	# Rank E
	"lingote_bronze": {
		"nome": "Lingote de Bronze", "tipo": "material", "raridade": "comum",
		"preco": 22, "descricao": "Liga de cobre e estanho.",
	},
	"couro_tratado": {
		"nome": "Couro Tratado", "tipo": "material", "raridade": "comum",
		"preco": 18, "descricao": "Couro curtido e reforçado.",
	},
	# Rank D
	"lingote_aco": {
		"nome": "Lingote de Aço", "tipo": "material", "raridade": "incomum",
		"preco": 45, "descricao": "Aço temperado de alta qualidade.",
	},
	"osso_magico": {
		"nome": "Osso Mágico", "tipo": "material", "raridade": "incomum",
		"preco": 38, "descricao": "Osso imbuído de energia residual.",
	},
	# Rank C
	"escama_crua": {
		"nome": "Escama Bruta", "tipo": "material", "raridade": "raro",
		"preco": 80, "descricao": "Escama arrancada de lagarto gigante.",
	},
	"garra_endurecida": {
		"nome": "Garra Endurecida", "tipo": "material", "raridade": "raro",
		"preco": 65, "descricao": "Garra afiada de lagarto duelista.",
	},
	# Rank B
	"aco_negro": {
		"nome": "Aço Negro", "tipo": "material", "raridade": "raro",
		"preco": 150, "descricao": "Metal imbuído de energia sombria.",
	},
	"cristal_sombrio": {
		"nome": "Cristal Sombrio", "tipo": "material", "raridade": "raro",
		"preco": 200, "descricao": "Cristal opaco que absorve luz.",
	},

	# ── RUNAS E CRISTAIS DE FORTIFICAÇÃO ─────────────────────
	"runa_ataque_menor": {
		"nome": "Runa de Ataque Menor", "tipo": "material_fort", "raridade": "comum",
		"preco": 60, "descricao": "Grava +5 ATQ em uma arma principal.",
	},
	"runa_ataque": {
		"nome": "Runa de Ataque", "tipo": "material_fort", "raridade": "incomum",
		"preco": 160, "descricao": "Grava +12 ATQ em uma arma principal.",
	},
	"runa_defesa_menor": {
		"nome": "Runa de Defesa Menor", "tipo": "material_fort", "raridade": "comum",
		"preco": 55, "descricao": "Grava +3 DEF em armaduras ou escudo.",
	},
	"runa_defesa": {
		"nome": "Runa de Defesa", "tipo": "material_fort", "raridade": "incomum",
		"preco": 140, "descricao": "Grava +8 DEF em armaduras ou escudo.",
	},
	"cristal_poder": {
		"nome": "Cristal de Poder", "tipo": "material_fort", "raridade": "raro",
		"preco": 380, "descricao": "Infunde +20 ATQ em qualquer arma.",
	},
	"cristal_guardiao": {
		"nome": "Cristal do Guardião", "tipo": "material_fort", "raridade": "raro",
		"preco": 350, "descricao": "Infunde +15 DEF em armaduras ou escudo.",
	},

	# ── CONSUMÍVEIS ──────────────────────────────────────────
	"pocao_menor": {
		"nome":      "Poção Menor",
		"tipo":      "consumivel",
		"raridade":  "comum",
		"preco":     20,
		"descricao": "Restaura 40 HP imediatamente.",
		"efeito": {
			"tipo":   "heal_hp",
			"valor":  40,
			"target": "self",
		},
	},
	"pocao_maior": {
		"nome":      "Poção Maior",
		"tipo":      "consumivel",
		"raridade":  "incomum",
		"preco":     55,
		"descricao": "Restaura 100 HP imediatamente.",
		"efeito": {
			"tipo":   "heal_hp",
			"valor":  100,
			"target": "self",
		},
	},
	"elixir_de_mp": {
		"nome":      "Elixir de MP",
		"tipo":      "consumivel",
		"raridade":  "incomum",
		"preco":     40,
		"descricao": "Restaura 30 MP imediatamente.",
		"efeito": {
			"tipo":   "heal_mp",
			"valor":  30,
			"target": "self",
		},
	},
	"erva_curativa": {
		"nome":      "Erva Curativa",
		"tipo":      "consumivel",
		"raridade":  "comum",
		"preco":     15,
		"descricao": "Aplica regeneração por 3 turnos.",
		"efeito": {
			"tipo":          "apply_status",
			"status_id":     "regeneracao",
			"status_rounds": 3,
			"target":        "self",
		},
	},
	"bomba_de_fogo": {
		"nome":      "Bomba de Fogo",
		"tipo":      "consumivel",
		"raridade":  "comum",
		"preco":     30,
		"descricao": "Lança fogo em uma zona inimiga, aplicando queimadura.",
		"efeito": {
			"tipo":          "apply_status",
			"status_id":     "queimadura",
			"status_rounds": 2,
			"target":        "enemy_zone",
		},
	},
	"frasco_de_veneno": {
		"nome":      "Frasco de Veneno",
		"tipo":      "consumivel",
		"raridade":  "comum",
		"preco":     25,
		"descricao": "Envenena todos em uma zona inimiga por 3 turnos.",
		"efeito": {
			"tipo":          "apply_status",
			"status_id":     "veneno",
			"status_rounds": 3,
			"target":        "enemy_zone",
		},
	},
	"sais_revigorantes": {
		"nome":      "Sais Revigorantes",
		"tipo":      "consumivel",
		"raridade":  "incomum",
		"preco":     35,
		"descricao": "Remove todos os debuffs e status negativos.",
		"efeito": {
			"tipo":   "cleanse",
			"target": "self",
		},
	},
}

# Mapeia item_id → classe de proficiência com arma
const WEAPON_CLASS_MAP: Dictionary = {
	"espada_ferro":   "espada",
	"espada_aco":     "espada",
	"espada_sombria": "espada",
	"adaga_osso":     "adaga",
	"arco_osseo":     "arco",
	"lanca_demonia":  "lanca",
}

func get_weapon_class(item_id: String) -> String:
	return WEAPON_CLASS_MAP.get(item_id, "")

# Retorna os dados de um item pelo ID. Null se não existir.
func get_item(item_id: String) -> Dictionary:
	return ITEMS.get(item_id, {})

# Retorna o nome de exibição ou "—" se slot vazio.
func get_slot_label(item_id: String) -> String:
	if item_id == "":
		return "—"
	var item = get_item(item_id)
	return item.get("nome", "?")
