extends Node

signal changed

const MISSION_NAME: String = "RESTABELECER COMUNICAÇÃO"
const FREQUENCIES: Array[String] = ["2.40 GHz", "2.45 GHz", "2.48 GHz"]
const MODULATIONS: Array[String] = ["BPSK", "QPSK", "16-QAM"]

var frequency_index: int = 1
var modulation_index: int = 2
var ip_address: String = "10.0.1.20"
var subnet_mask: String = "255.255.255.0"
var gateway: String = "10.0.1.1"
var https_service_enabled: bool = false
var certificate_valid: bool = false
var https_request_verified: bool = false

func reset_mission() -> void:
	frequency_index = 1
	modulation_index = 2
	ip_address = "10.0.1.20"
	subnet_mask = "255.255.255.0"
	gateway = "10.0.1.1"
	https_service_enabled = false
	certificate_valid = false
	https_request_verified = false
	changed.emit()

func set_frequency(index: int) -> void:
	if index < 0 or index >= FREQUENCIES.size():
		return
	frequency_index = index
	changed.emit()

func set_modulation(index: int) -> void:
	if index < 0 or index >= MODULATIONS.size():
		return
	modulation_index = index
	changed.emit()

func get_snr() -> float:
	var base_snr: float = 18.0 if frequency_index != 1 else 6.0
	var modulation_penalty: float = [0.0, 4.0, 10.0][modulation_index]
	return base_snr - modulation_penalty

func get_ber() -> String:
	var snr: float = get_snr()
	if snr >= 12.0:
		return "< 1e-6"
	if snr >= 8.0:
		return "2e-4"
	return "3e-2"

func is_radio_operational() -> bool:
	return get_snr() >= 8.0

func get_radio_state() -> String:
	return "OPERACIONAL" if is_radio_operational() else "DEGRADADO"

func configure_network(new_ip: String, new_mask: String, new_gateway: String) -> bool:
	if not _is_valid_ipv4(new_ip) or not _is_valid_ipv4(new_mask) or not _is_valid_ipv4(new_gateway):
		return false
	ip_address = new_ip
	subnet_mask = new_mask
	gateway = new_gateway
	changed.emit()
	return true

func _is_valid_ipv4(address: String) -> bool:
	var parts: PackedStringArray = address.split(".")
	if parts.size() != 4:
		return false
	for part: String in parts:
		if not part.is_valid_int() or int(part) < 0 or int(part) > 255:
			return false
	return true

func is_network_operational() -> bool:
	return ip_address == "10.0.0.20" and subnet_mask == "255.255.255.0" and gateway == "10.0.0.1"

func get_ip_state() -> String:
	return "OPERACIONAL" if is_network_operational() else "ERRO DE CONFIGURAÇÃO"

func enable_https_service() -> void:
	https_service_enabled = true
	changed.emit()

func validate_certificate(hostname: String) -> bool:
	certificate_valid = hostname == "ground-control.local"
	changed.emit()
	return certificate_valid

func get_service_state() -> String:
	if not is_network_operational():
		return "REDE INALCANÇÁVEL"
	if not https_service_enabled:
		return "TCP/443 FECHADA"
	if not certificate_valid:
		return "CERTIFICADO TLS INVÁLIDO"
	return "HTTPS PRONTO"

func is_mission_complete() -> bool:
	return is_radio_operational() and is_network_operational() and https_service_enabled and certificate_valid and https_request_verified

func get_mission_summary() -> String:
	return "RESUMO DA MISSÃO\n- Interferência de rádio: corrigida\n- Configuração de rede: corrigida\n- Serviço HTTPS e certificado TLS: corrigidos\n- Testes: ping, traceroute, curl\n- Resultado: comunicação restaurada"

func get_status_text() -> String:
	return "ENLACE DE RÁDIO  %s\nSNR              %+.1f dB\nBER              %s\nREDE IP          %s\nHTTPS TERRESTRE  %s" % [
		get_radio_state(),
		get_snr(),
		get_ber(),
		get_ip_state(),
		get_service_state(),
	]

func get_terminal_status_text() -> String:
	var radio_state: String = "OPERATIONAL" if is_radio_operational() else "DEGRADED"
	var network_state: String = "OPERATIONAL" if is_network_operational() else "CONFIGURATION ERROR"
	var service_state: String = "NETWORK UNREACHABLE"
	if is_network_operational():
		service_state = "TCP/443 CLOSED" if not https_service_enabled else "TLS CERTIFICATE INVALID"
		if certificate_valid:
			service_state = "HTTPS READY"
	return "RADIO LINK       %s\nSNR              %+.1f dB\nBER              %s\nIP NETWORK       %s\nGROUND HTTPS     %s" % [
		radio_state,
		get_snr(),
		get_ber(),
		network_state,
		service_state,
	]

func get_equipment_text() -> String:
	return "TRANSCEPTOR DE RÁDIO\n\nFrequência      %s\nModulação       %s\nInterferência   %s\nQualidade       %s" % [
		FREQUENCIES[frequency_index],
		MODULATIONS[modulation_index],
		"ALTA" if frequency_index == 1 else "BAIXA",
		get_radio_state(),
	]

func get_ping_result() -> String:
	if is_radio_operational() and is_network_operational():
		return "64 bytes from 10.0.0.1: icmp_seq=1 ttl=63 time=42 ms\n--- 10.0.0.1 ping statistics ---\n1 packets transmitted, 1 received, 0% packet loss"
	if not is_radio_operational():
		return "Request timeout for icmp_seq 1\n--- 10.0.0.1 ping statistics ---\n1 packets transmitted, 0 received, 100% packet loss\nRadio link quality is below operational threshold."
	return "From 10.0.1.20: Destination Host Unreachable\n--- 10.0.0.1 ping statistics ---\n1 packets transmitted, 0 received, 100% packet loss\nDefault gateway or subnet configuration is invalid."

func get_ip_addr_text() -> String:
	return "1: lo    127.0.0.1/8\n2: radio0\n   inet %s\n   netmask %s" % [ip_address, subnet_mask]

func get_ip_route_text() -> String:
	return "default via %s dev radio0\n10.0.0.0/24 dev radio0\nsrc %s" % [gateway, ip_address]

func get_traceroute_text() -> String:
	if not is_radio_operational():
		return "traceroute: radio link unavailable"
	if not is_network_operational():
		return "traceroute to 10.0.0.10\n 1  %s  !H  network unreachable" % gateway
	return "traceroute to 10.0.0.10\n 1  10.0.0.1  41.8 ms\n 2  10.0.0.10  83.2 ms"

func get_curl_result(url: String) -> String:
	if url != "https://ground-control.local" and url != "http://ground-control.local":
		return "curl: (6) Could not resolve host: ground-control.local"
	if not is_radio_operational() or not is_network_operational():
		return "curl: (7) Failed to connect to ground-control.local: Network is unreachable"
	if not https_service_enabled:
		return "curl: (7) Failed to connect to ground-control.local port 443: Connection refused"
	if url.begins_with("https") and not certificate_valid:
		return "curl: (60) SSL certificate problem: certificate validation failed"
	if not https_request_verified:
		https_request_verified = true
		changed.emit()
	return "HTTP/1.1 200 OK\nContent-Type: application/json\n\n{\"status\":\"communication-restored\"}"