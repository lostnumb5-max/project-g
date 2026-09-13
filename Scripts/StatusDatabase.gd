extends Node

# ==========================================
# BANCO DE DADOS DE STATUS / BUFFS / DEBUFFS
# ==========================================
# tipo:
#   "dot"          — dano por round (veneno, queimadura)
#   "hot"          — cura por round (regeneração)
#   "buff_def"     — bônus flat de DEF por round
#   "debuff_speed" — reduz velocidade de ação
#   "stun"         — perde a ação neste round
#
# power_ratio: % do max_hp por round  (dot/hot)
# power_flat:  bônus flat de stat     (buff_def)
# power_ratio_speed: fração de penalidade de velocidade (debuff_speed)

const STATUSES: Dictionary = {
	"veneno": {
		"nome":        "Veneno",
		"tipo":        "dot",
		"cor":         Color(0.50, 0.90, 0.10),
		"power_ratio": 0.05,
		"max_stacks":  3,
		"default_rounds": 3,
	},
	"queimadura": {
		"nome":        "Queimadura",
		"tipo":        "dot",
		"cor":         Color(1.00, 0.40, 0.05),
		"power_ratio": 0.04,
		"max_stacks":  2,
		"default_rounds": 2,
	},
	"regeneracao": {
		"nome":        "Regeneração",
		"tipo":        "hot",
		"cor":         Color(0.20, 0.90, 0.45),
		"power_ratio": 0.07,
		"max_stacks":  2,
		"default_rounds": 3,
	},
	"escudo_chamas": {
		"nome":        "Escudo de Chamas",
		"tipo":        "buff_def",
		"cor":         Color(1.00, 0.55, 0.10),
		"power_flat":  10,
		"max_stacks":  1,
		"default_rounds": 3,
	},
	"aura_defensiva": {
		"nome":        "Aura Defensiva",
		"tipo":        "buff_def",
		"cor":         Color(0.40, 0.65, 1.00),
		"power_flat":  8,
		"max_stacks":  1,
		"default_rounds": 2,
	},
	"lentidao": {
		"nome":        "Lentidão",
		"tipo":        "debuff_speed",
		"cor":         Color(0.60, 0.30, 0.85),
		"power_ratio_speed": 0.50,
		"max_stacks":  1,
		"default_rounds": 2,
	},
	"atordoado": {
		"nome":        "Atordoado",
		"tipo":        "stun",
		"cor":         Color(1.00, 1.00, 0.20),
		"max_stacks":  1,
		"default_rounds": 1,
	},
}

func get_status(id: String) -> Dictionary:
	return STATUSES.get(id, {})
