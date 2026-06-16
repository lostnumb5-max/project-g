extends Resource
class_name Equipamento

# Enumeração que define todas as categorias suportadas pelo CharacterRig
enum TipoEquipamento {
	CAPACETE,
	TORSO,
	LUVAS,
	BOTAS,
	BRINCOS,
	ARMA_DIR,
	ARMA_ESQ,
	ANEL_DIR,
	ANEL_ESQ
}

@export_group("Informações Básicas")
@export var id: String = "000"
@export var nome: String = "Novo Equipamento"
@export var tipo: TipoEquipamento = TipoEquipamento.TORSO

@export_group("Texturas de Visual")
## Textura principal (Frente do chapéu, lâmina da arma, peitoral, anel, etc.)
@export var textura_principal: Texture2D
## Textura secundária (Fundo do chapéu, parte de trás da capa, etc. Usado principalmente em capacetes)
@export var textura_costas: Texture2D

@export_group("Configurações de Cabelo (Apenas Capacetes)")
## Se ativo, o shader de máscara será aplicado aos cabelos para não vazarem pelo capacete
@export var usa_recorte_cabelo: bool = false
## Imagem (Preto e Branco) que define onde o cabelo deve sumir
@export var mascara_recorte: Texture2D

@export_group("Atributos do Jogo")
@export var defesa: int = 0
@export var ataque: int = 0
@export var peso: float = 1.0
