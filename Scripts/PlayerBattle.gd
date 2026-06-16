extends Node2D
class_name PlayerBattle

# ==========================================
# VARIÁVEIS DE TEMPO (BARRAS DE AÇÃO)
# ==========================================
@export var move_cooldown: float = 2.0 # Segundos para encher a barra de movimento
@export var attack_cooldown: float = 3.5 # Segundos para encher a barra de ataque

var current_move_time: float = 0.0
var current_attack_time: float = 0.0

var can_move: bool = false
var can_attack: bool = false

# ==========================================
# SISTEMA DE GRID (2x2)
# ==========================================
# Posições possíveis: 
# [0,0] (Esq-Cima)   | [1,0] (Dir-Cima)
# [0,1] (Esq-Baixo)  | [1,1] (Dir-Baixo)
var grid_position: Vector2i = Vector2i(0, 1) # Começa no canto inferior esquerdo

# Sinais para atualizar a Interface de Usuário (Barras na tela)
signal move_bar_updated(percentage: float)
signal attack_bar_updated(percentage: float)
signal player_moved(new_grid_pos: Vector2i)
signal player_attacked()

func _ready():
	# Inicializa as barras vazias
	current_move_time = 0.0
	current_attack_time = 0.0

func _process(delta: float):
	process_action_bars(delta)

func process_action_bars(delta: float):
	# Processa a Barra de Movimento
	if not can_move:
		current_move_time += delta
		emit_signal("move_bar_updated", current_move_time / move_cooldown)
		
		if current_move_time >= move_cooldown:
			can_move = true
			current_move_time = move_cooldown
			print("Movimento Pronto!")

	# Processa a Barra de Ataque
	if not can_attack:
		current_attack_time += delta
		emit_signal("attack_bar_updated", current_attack_time / attack_cooldown)
		
		if current_attack_time >= attack_cooldown:
			can_attack = true
			current_attack_time = attack_cooldown
			print("Ataque Pronto!")

# ==========================================
# CONTROLES DO JOGADOR
# ==========================================
# Você pode chamar essas funções usando botões na UI ou Swipes na tela
func try_move(direction: Vector2i):
	if can_move:
		var new_pos = grid_position + direction
		
		# Limita o movimento ao nosso Grid 2x2 do jogador (x: 0 a 1, y: 0 a 1)
		if new_pos.x >= 0 and new_pos.x <= 1 and new_pos.y >= 0 and new_pos.y <= 1:
			grid_position = new_pos
			can_move = false
			current_move_time = 0.0 # Reseta a barra
			emit_signal("player_moved", grid_position)
			print("Jogador moveu para: ", grid_position)
		else:
			print("Movimento inválido! Fora do grid.")

func try_attack():
	if can_attack:
		can_attack = false
		current_attack_time = 0.0 # Reseta a barra
		emit_signal("player_attacked")
		print("Jogador Atacou!")
		# Aqui chamaremos a lógica de dar dano no inimigo focado
