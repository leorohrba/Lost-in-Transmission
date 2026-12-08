extends Node

signal objective_changed(objective_id: StringName, title: String, description: String)

var objective_id: StringName = &"terminal"
var objective_title: String = "INICIE NO TERMINAL DE MANUTENÇÃO"
var objective_description: String = "Acesse o terminal para consultar o estado da comunicação e iniciar o diagnóstico."
var _maintenance_terminal_visited: bool = false

func _ready() -> void:
	NetworkState.changed.connect(_refresh_objective)
	_refresh_objective()

func record_interaction(screen_id: StringName) -> void:
	if screen_id == &"terminal":
		_maintenance_terminal_visited = true
	_refresh_objective()

func reset_mission() -> void:
	_maintenance_terminal_visited = false
	NetworkState.reset_mission()
	_refresh_objective()

func _refresh_objective() -> void:
	var next_id: StringName = _get_objective_id()
	if next_id == objective_id:
		return
	objective_id = next_id
	match objective_id:
		&"terminal":
			objective_title = "INICIE NO TERMINAL DE MANUTENÇÃO"
			objective_description = "Acesse o terminal para consultar o estado da comunicação e iniciar o diagnóstico."
		&"radio":
			objective_title = "RESTABELEÇA O ENLACE DE RÁDIO"
			objective_description = "No painel de rádio, ajuste frequência e modulação até o SNR ficar acima de 8 dB."
		&"network":
			objective_title = "CORRIJA A CONFIGURAÇÃO DE REDE"
			objective_description = "Configure 10.0.0.20 / 255.255.255.0 e gateway 10.0.0.1 no aparelho de rede."
		&"services":
			objective_title = "RESTAURE A CONEXÃO SEGURA"
			objective_description = "Ative HTTPS e valide o certificado de ground-control.local; depois confirme com curl no terminal."
		&"complete":
			objective_title = "COMUNICAÇÃO RESTAURADA"
			objective_description = "Missão concluída. O enlace, a rota IP e a conexão HTTPS estão operacionais."
	objective_changed.emit(objective_id, objective_title, objective_description)

func _get_objective_id() -> StringName:
	if not _maintenance_terminal_visited:
		return &"terminal"
	if not NetworkState.is_radio_operational():
		return &"radio"
	if not NetworkState.is_network_operational():
		return &"network"
	if not NetworkState.is_mission_complete():
		return &"services"
	return &"complete"