extends Node

# ==========================================
# GAME DATA — Autoload Singleton
# Guarda os dados do jogador em memória e
# salva/carrega do disco.
# ==========================================

const SAVE_PATH = "user://save.json"

# Dados do personagem
var char_name: String = ""
var gender: String = "masculino"
var look: Dictionary = {
	"skin_color_idx": 0,
	"head_frame": 0,
	"hair_frame": 0, "hair_color_idx": 0,
	"eyes_frame": 0, "eyes_color_idx": 0,
	"mouth_frame": 0, "mouth_color_idx": 0,
	"nose_frame": 0, "eyebrows_frame": 0
}
var outfit_id: String = ""

# Progresso do jogo
var highest_floor_unlocked: int = 1
var current_floor: int          = 1
var current_sublevel: int       = 1
var battles_won_on_floor: int   = 0

# ==========================================
# SALVAR E CARREGAR
# ==========================================
func save():
	var data = {
		"char_name": char_name,
		"gender": gender,
		"look": look,
		"outfit_id": outfit_id,
		"highest_floor_unlocked": highest_floor_unlocked,
	}
	var file = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	file.store_string(JSON.stringify(data))
	file.close()
	print("Jogo salvo!")

func load_game() -> bool:
	if not FileAccess.file_exists(SAVE_PATH):
		return false

	var file = FileAccess.open(SAVE_PATH, FileAccess.READ)
	var raw = file.get_as_text()
	file.close()

	var parsed = JSON.parse_string(raw)
	if parsed == null:
		return false

	char_name              = parsed.get("char_name", "")
	gender                 = parsed.get("gender", "masculino")
	look                   = parsed.get("look", look)
	outfit_id              = parsed.get("outfit_id", "")
	highest_floor_unlocked = parsed.get("highest_floor_unlocked", 1)

	print("Jogo carregado! Personagem: ", char_name)
	return true

func has_save() -> bool:
	return FileAccess.file_exists(SAVE_PATH)

func delete_save():
	if has_save():
		DirAccess.remove_absolute(SAVE_PATH)
		print("Save deletado.")
