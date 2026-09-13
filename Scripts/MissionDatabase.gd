extends Node

# ==========================================
# BANCO DE MISSÕES
# Tipos de objetivo:
#   "clear_floor"  – limpar o andar N (GameData.floors_cleared)
#   "win_battles"  – vencer N batalhas desde a aceitação
#   "collect"      – ter N do item_id no inventário (consumido ao entregar)
# ==========================================

const MISSIONS: Array = [
	# ══════════════════════════════════════
	# RANK F  (andares 1-2)
	# ══════════════════════════════════════
	{
		"id": "f_001", "rank": "F",
		"titulo": "Provisões para o Restaurante",
		"historia": (
			"O dono da taberna local apareceu na guilda com olheiras fundas e mãos tremendo.\n\n"
			+ "\"Goblins invadiram meu depósito de alimentos na semana passada. Perdi tudo. "
			+ "Se eu não abrir o restaurante hoje, serei expulso pelo senhorio.\"\n\n"
			+ "Ele precisa que alguém limpe a área e garanta que os goblins não voltem."
		),
		"objetivo": {"tipo": "clear_floor", "floor": 1, "desc": "Limpar o Andar 1 da Torre"},
		"recompensa": {"den": 80, "xp": 40, "items": []},
	},
	{
		"id": "f_002", "rank": "F",
		"titulo": "Ervas para a Curandeira",
		"historia": (
			"A curandeira do bairro sul bateu na porta da guilda mais cedo do que de costume.\n\n"
			+ "\"Minhas reservas de poções acabaram no mês passado e não consigo repor a tempo. "
			+ "As criaturas das tocas carregam consigo substâncias que posso processar. "
			+ "Traga-me o que encontrar, por favor.\"\n\n"
			+ "Ela parece cansada, mas determinada."
		),
		"objetivo": {"tipo": "collect", "item_id": "pocao_menor", "qty": 2, "desc": "Obter 2 Poções Menores"},
		"recompensa": {"den": 60, "xp": 30, "items": ["pocao_menor"]},
	},

	# ══════════════════════════════════════
	# RANK E  (andares 3-4)
	# ══════════════════════════════════════
	{
		"id": "e_001", "rank": "E",
		"titulo": "O Fazendeiro Assustado",
		"historia": (
			"Um fazendeiro idoso chegou à guilda em seu burrinho, com uma expressão de pavor no rosto.\n\n"
			+ "\"Minha fazenda fica próxima ao segundo nível da torre. "
			+ "À noite, escuto barulhos horríveis. Minhas vacas pararam de dar leite de tanto medo. "
			+ "Minha neta tem pesadelos todo dia.\"\n\n"
			+ "Ele empurrou algumas moedas sobre a mesa. \"É tudo que tenho. Por favor.\""
		),
		"objetivo": {"tipo": "clear_floor", "floor": 2, "desc": "Limpar o Andar 2 da Torre"},
		"recompensa": {"den": 150, "xp": 80, "items": []},
	},
	{
		"id": "e_002", "rank": "E",
		"titulo": "Armadura para o Aprendiz",
		"historia": (
			"Um jovem ferreiro entrou na guilda vermelho de vergonha, segurando um desenho mal-feito.\n\n"
			+ "\"Meu mestre quer que eu reproduza este elmo de bronze como prova de habilidade. "
			+ "Mas nunca vi um de perto para estudar as proporções. "
			+ "Se a guilda puder trazer um como referência...\"\n\n"
			+ "Ele pausou. \"Posso pagar. Não muito, mas posso.\""
		),
		"objetivo": {"tipo": "collect", "item_id": "elmo_bronze", "qty": 1, "desc": "Obter 1 Elmo de Bronze"},
		"recompensa": {"den": 120, "xp": 60, "items": ["lingote_bronze", "lingote_bronze"]},
	},

	# ══════════════════════════════════════
	# RANK D  (andares 5-6)
	# ══════════════════════════════════════
	{
		"id": "d_001", "rank": "D",
		"titulo": "Rota dos Mercadores",
		"historia": (
			"Um representante da guilda de mercadores chegou de carruagem com cara fechada.\n\n"
			+ "\"Três caravanas desapareceram perto do quarto andar da torre neste mês. "
			+ "Perdemos sedas, especiarias e dois cocheiros experientes. "
			+ "O conselho de comércio exige que alguém faça algo antes que a rota seja permanentemente fechada.\"\n\n"
			+ "Ele bateu um contrato na mesa. \"Assinem aqui.\""
		),
		"objetivo": {"tipo": "clear_floor", "floor": 4, "desc": "Limpar o Andar 4 da Torre"},
		"recompensa": {"den": 300, "xp": 150, "items": ["pocao_maior"]},
	},
	{
		"id": "d_002", "rank": "D",
		"titulo": "O Ferreiro em Apuros",
		"historia": (
			"O ferreiro principal da cidade veio pessoalmente, coisa rara.\n\n"
			+ "\"Recebi uma encomenda do capitão da guarda: vinte espadas de aço antes do amanhecer de sexta-feira. "
			+ "Mas meu fornecedor sumiu depois de ir à torre. "
			+ "Preciso de lingotes de aço. Dois pelo menos, para começar.\"\n\n"
			+ "Ele franzou a testa. \"E não me venham com ferro. Já testei. Não serve.\""
		),
		"objetivo": {"tipo": "collect", "item_id": "lingote_aco", "qty": 2, "desc": "Obter 2 Lingotes de Aço"},
		"recompensa": {"den": 250, "xp": 100, "items": ["espada_aco"]},
	},

	# ══════════════════════════════════════
	# RANK C  (andares 7-8)
	# ══════════════════════════════════════
	{
		"id": "c_001", "rank": "C",
		"titulo": "A Pesquisadora de Criaturas",
		"historia": (
			"Uma mulher com cadernos empilhados nos braços quase tropeçou ao entrar na guilda.\n\n"
			+ "\"Estou pesquisando a resistência natural dos lagartos da torre ao veneno. "
			+ "Minhas amostras foram destruídas num incêndio no laboratório. "
			+ "Preciso de escamas brutas. Frescas, se possível — mas preservadas também funcionam.\"\n\n"
			+ "Ela ajustou os óculos. \"Pagarei bem. Isso pode salvar vidas, literalmente.\""
		),
		"objetivo": {"tipo": "collect", "item_id": "escama_crua", "qty": 3, "desc": "Obter 3 Escamas Brutas"},
		"recompensa": {"den": 450, "xp": 200, "items": ["amuleto_veneno"]},
	},
	{
		"id": "c_002", "rank": "C",
		"titulo": "Resistência Prolongada",
		"historia": (
			"O conselho da cidade convocou os líderes das guildas para uma reunião fechada.\n\n"
			+ "\"Precisamos saber se esta guilda tem capacidade para defesas de longa duração. "
			+ "Não basta uma escaramuça vencida — queremos ver batalhas consecutivas, "
			+ "disciplina e resistência ao desgaste.\"\n\n"
			+ "A proposta chegou com um envelope selado: 'Completem o desafio e o contrato é de vocês.'"
		),
		"objetivo": {"tipo": "win_battles", "qty": 15, "desc": "Vencer 15 batalhas"},
		"recompensa": {"den": 500, "xp": 250, "items": ["elixir_de_mp"]},
	},

	# ══════════════════════════════════════
	# RANK B  (andar 9)
	# ══════════════════════════════════════
	{
		"id": "b_001", "rank": "B",
		"titulo": "As Sombras Avançam",
		"historia": (
			"Um mensageiro chegou à meia-noite, tremendo e sem conseguir falar por um minuto inteiro.\n\n"
			+ "\"Criaturas sombrias. Estão descendo. Mataram dois sentinelas no oitavo andar. "
			+ "Os moradores dos arredores da torre estão fugindo. "
			+ "Já há tendas na praça central.\"\n\n"
			+ "Ele entregou um pergaminho com o símbolo do governo. "
			+ "\"O prefeito assina pessoalmente. Precisamos que alguém pare isso.\""
		),
		"objetivo": {"tipo": "clear_floor", "floor": 8, "desc": "Limpar o Andar 8 da Torre"},
		"recompensa": {"den": 800, "xp": 400, "items": ["espada_sombria"]},
	},
	{
		"id": "b_002", "rank": "B",
		"titulo": "O Contrato do Nobre",
		"historia": (
			"O Conde Harlan chegou em sua carruagem dourada sem aviso prévio.\n\n"
			+ "\"Estou considerando contratar esta guilda para proteção permanente de minhas terras. "
			+ "Mas antes, preciso de uma demonstração convincente de capacidade. "
			+ "Vitórias consecutivas, sem hesitação.\"\n\n"
			+ "Ele olhou ao redor da guilda com sobrancelha levantada. "
			+ "\"Vença vinte e cinco batalhas e considerarei o contrato.\""
		),
		"objetivo": {"tipo": "win_battles", "qty": 25, "desc": "Vencer 25 batalhas"},
		"recompensa": {"den": 900, "xp": 450, "items": ["armadura_sombria"]},
	},

	# ══════════════════════════════════════
	# RANK A  (andar 10)
	# ══════════════════════════════════════
	{
		"id": "a_001", "rank": "A",
		"titulo": "Antes do Fim",
		"historia": (
			"O oráculo da cidade nunca sai de seu templo. Mas ele saiu hoje.\n\n"
			+ "\"Vi o nono andar em chamas nas minhas visões. Vi o décimo escurecido. "
			+ "Se o que dorme lá dentro despertar completamente, esta cidade não existirá até o verão.\"\n\n"
			+ "Ele pressionou uma gema antiga nas mãos do líder da guilda. "
			+ "\"Isso é tudo que posso oferecer. Façam o que precisar ser feito.\""
		),
		"objetivo": {"tipo": "clear_floor", "floor": 9, "desc": "Limpar o Andar 9 da Torre"},
		"recompensa": {"den": 1500, "xp": 700, "items": ["lanca_demonia"]},
	},
	{
		"id": "a_002", "rank": "A",
		"titulo": "A Coroa do Demônio",
		"historia": (
			"Não veio nenhum cliente. A missão apareceu pregada na porta da guilda durante a madrugada.\n\n"
			+ "\"Quem ousar chegar ao topo da torre e derrotar o que lá habita "
			+ "receberá o título de Herói desta terra e tudo o que vier com ele.\"\n\n"
			+ "Sem assinatura. Sem selo. Mas todos na guilda sabem que a hora chegou."
		),
		"objetivo": {"tipo": "clear_floor", "floor": 10, "desc": "Limpar o Andar 10 da Torre"},
		"recompensa": {"den": 5000, "xp": 2000, "items": ["coroa_demonia", "anel_demonio"]},
	},
]

# ==========================================
# API
# ==========================================
func get_mission(mission_id: String) -> Dictionary:
	for m in MISSIONS:
		if m["id"] == mission_id:
			return m
	return {}

func get_missions_by_rank(rank: String) -> Array:
	return MISSIONS.filter(func(m): return m["rank"] == rank)

func is_objective_met(mission: Dictionary, battles_since_accept: int) -> bool:
	var obj = mission.get("objetivo", {})
	match obj.get("tipo", ""):
		"clear_floor":
			return GameData.floors_cleared.get(str(obj.get("floor", 0)), false)
		"win_battles":
			return battles_since_accept >= obj.get("qty", 1)
		"collect":
			return GameData.inventory.count(obj.get("item_id", "")) >= obj.get("qty", 1)
	return false

func consume_collect_items(mission: Dictionary) -> void:
	var obj = mission.get("objetivo", {})
	if obj.get("tipo", "") != "collect":
		return
	var item_id = obj.get("item_id", "")
	for _i in range(obj.get("qty", 1)):
		GameData.inventory.erase(item_id)

func apply_reward(mission: Dictionary) -> void:
	var r = mission.get("recompensa", {})
	GameData.den += r.get("den", 0)
	GameData.ganhar_xp(r.get("xp", 0))
	for item_id in r.get("items", []):
		GameData.inventory.append(item_id)
