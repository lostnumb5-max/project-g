class_name Battler
extends RefCounted

# ==========================================
# ENUMS
# ==========================================
enum Team { ALLY, ENEMY }

enum ZoneID {
	ALLY_BACK, ALLY_LEFT, ALLY_RIGHT, ALLY_FRONT,
	CENTER,
	ENEMY_FRONT, ENEMY_LEFT, ENEMY_RIGHT, ENEMY_BACK,
}

# ==========================================
# IDENTIFICAÇÃO
# ==========================================
var char_name: String = "?"
var team: Team        = Team.ALLY
var nivel: int        = 1

# ==========================================
# STATUS BASE
# ==========================================
var forca: int        = 5  # FOR — dano físico, defesa, empurrão
var destreza: int     = 5  # DES — acerto, crítico, reação
var inteligencia: int = 5  # INT — magia, cura, MP
var agilidade: int    = 5  # AGI — velocidade de ação, iniciativa
var constituicao: int = 5  # CON — HP, resistência, interceptação

# ==========================================
# ARMA BASE (substituída por equipamento depois)
# ==========================================
var weapon_damage: int   = 0
var weapon_range: String = "short"

# ==========================================
# VALORES BASE POR RAÇA/CLASSE
# Ajustam a magnitude dos secundários por tipo de personagem
# ==========================================
var hp_base: int       = 50   # HP extra além do CON
var mp_base: int       = 10   # MP extra além do INT
var vel_base: float    = 0.15 # velocidade base antes de AGI

# ==========================================
# STATUS SECUNDÁRIOS (calculados)
# ==========================================
var hp: int            = 1
var max_hp: int        = 1
var mp: int            = 0
var max_mp: int        = 0
var attack: int        = 0    # ATQ físico calculado
var def_fis: int       = 0    # DEF física calculada
var action_speed: float = 0.15

# ==========================================
# ESTADO DE BATALHA
# ==========================================
var zone: ZoneID        = ZoneID.ALLY_BACK
var visual_pos: Vector2 = Vector2.ZERO   # posição de tela (animada)
var action_bar: float   = 0.0
var is_acting: bool     = false
var bar_frozen: bool    = false
var movement_points: int = 0
var is_waiting: bool    = false
var wait_timer: float   = 0.0
const WAIT_DURATION     = 5.0

# ==========================================
# PERSONALIDADE (-100 a +100)
# ==========================================
var member_id: String = ""  # ID do membro da guilda (vazio para inimigos/jogador)
var xp_reward: int    = 0   # XP concedido ao morrer
var den_reward: int   = 0   # Den concedido ao morrer
var drops: Array      = []
var enemy_skills: Array = []  # [{status_id, mp_cost, rounds, target, use_chance}]

# ==========================================
# MODO DE REAÇÃO
# ==========================================
enum ReactionMode { DODGE, DEFENSE }
var reaction_mode: ReactionMode = ReactionMode.DODGE

# ==========================================
# STATUS FASE B
# ==========================================
var crit_chance: float = 0.01  # CRIT — chance % de crítico
var reac: float        = 0.0   # REAC — chance de ativar desvio/defesa
var ebloq: int         = 0     # EBLOQ — dano mitigado ao defender
var peso_max: int      = 0     # PESO MAX — capacidade de carga
var peso_atual: int    = 0     # PESO ATUAL — soma do equipamento
var pas: int           = 1     # PAS — máx. pontos de movimento armazenáveis

var arraigo: int  = 0
var postura: int  = 0
var mira: int     = 0
var coesao: int   = 0
var tatica: int   = 0

# ==========================================
# STATUS ATIVOS (buffs / debuffs)
# ==========================================
# Cada entrada: { "id": String, "stacks": int, "rounds_left": int }
var active_statuses: Array = []
var def_fis_bonus:   int   = 0    # soma de buffs de DEF ativos
var speed_penalty:   float = 0.0  # redução de action_speed por debuffs

# ==========================================
# CÁLCULO DE STATUS
# ==========================================

# Chame ao criar o Battler: calcula tudo e define HP/MP ao máximo.
func init_stats() -> void:
	recalculate_stats()
	hp = max_hp
	mp = max_mp
	# Iniciativa: barra começa parcialmente cheia baseado em AGI acima de 5
	action_bar = clampf((agilidade - 5) * 0.04, 0.0, 0.9)

# Chame ao equipar/desvestir: recalcula sem alterar HP/MP atual.
func recalculate_stats() -> void:
	# HP = hp_base + CON × 10
	max_hp  = hp_base + constituicao * 10

	# MP = mp_base + INT × 8
	max_mp  = mp_base + inteligencia * 8

	# ATQ = WD² × FOR / 100   (fórmula: base × base × FOR%)
	attack  = maxi(1, int(weapon_damage * weapon_damage * forca / 100.0))

	# DEF = FOR × 0.5  (equipamento será somado futuramente)
	def_fis = int(forca * 0.5)

	# VEL = vel_base + AGI × 0.02
	action_speed = vel_base + agilidade * 0.02

	# CRIT = 1% + 1% por 10 de DES
	crit_chance = (1 + int(destreza / 10)) / 100.0

	# REAC = AGI × 0.2 + DES × 0.15
	reac = agilidade * 0.2 + destreza * 0.15

	# EBLOQ = item_mão × (1 + FOR/100) — sem equipamento por enquanto
	ebloq = 0

	# PESO_MAX = FOR × 2 + CON
	peso_max = forca * 2 + constituicao

	# PAS não deriva de atributos — definido por itens/habilidades
