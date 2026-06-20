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

# Alcance de arma: "short" (espada/adaga) ou "long" (arco)
var weapon_range: String = "short"

# Estado da barra de ação
var action_bar: float      = 0.0  # 0.0 a 1.0
var is_acting: bool        = false
var bar_frozen: bool       = false

# Ponto de movimento (0 ou 1, nunca acumula)
var movement_points: int   = 0

# Estado de espera (barra cheia sem alvo)
var is_waiting: bool   = false
var wait_timer: float  = 0.0
const WAIT_DURATION    = 5.0

# ==========================================
# PERSONALIDADE (-100 a +100)
# ==========================================
var arraigo: int  = 0   # Fixação de posição:  -100 Estático      / +100 Fluido
var postura: int  = 0   # Vocação de fileira:  -100 Retaguardista  / +100 Vanguardista
var mira: int     = 0   # Prioridade de alvo:  -100 Frontal        / +100 Perfurante
var coesao: int   = 0   # Aproveitamento área: -100 Disperso       / +100 Coeso
var tatica: int   = 0   # Tática de efeitos:   -100 Destruidor     / +100 Estrategista
