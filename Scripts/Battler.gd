class_name Battler
extends RefCounted

# ==========================================
# ENUMS
# ==========================================
enum Team { ALLY, ENEMY }

enum ZoneID {
	ALLY_BACK,
	ALLY_LEFT,
	ALLY_RIGHT,
	ALLY_FRONT,
	CENTER,
	ENEMY_FRONT,
	ENEMY_LEFT,
	ENEMY_RIGHT,
	ENEMY_BACK,
}

# ==========================================
# ATRIBUTOS
# ==========================================
var char_name: String   = "?"
var team: Team          = Team.ALLY
var hp: int             = 100
var max_hp: int         = 100
var attack: int         = 20
var action_speed: float = 0.3  # quanto a barra avança por segundo (1.0 = barra cheia)
var zone: ZoneID        = ZoneID.ALLY_BACK

# Estado da barra de ação
var action_bar: float  = 0.0   # 0.0 a 1.0
var is_acting: bool    = false  # está avançando para o centro agora
var bar_frozen: bool   = false  # barra pausada durante resolução
