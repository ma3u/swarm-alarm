class_name Netz
extends Node
## Verbindet Quest und iPhones direkt im WLAN. Die Quest ist der Gastgeber.

const PORT := 8765
const SUCH_PORT := 8766
const FRAGE := "SCHWARM?5"
const ANTWORT := "SCHWARM!5"
const MAX_SPIELER := 8

# Gastgeber
signal angemeldet(peer: int, spieler_name: String, art: String, koennen: float)
signal abgemeldet(peer: int)
signal lage_erhalten(peer: int, pos: Vector3, yaw: float, pitch: float)
signal faehigkeit_erhalten(peer: int)
signal zappeln_erhalten(peer: int)
# iPhone
signal spiel_gefunden(adresse: String)
signal verbunden
signal getrennt
signal welt_erhalten(w: PackedFloat32Array)
signal ereignis_erhalten(art: String, daten: Dictionary)
signal zug_erhalten(v: Vector3)

var _such_server: UDPServer
var _sucher: PacketPeerUDP
var _such_uhr := 0.0

func _ready() -> void:
	multiplayer.peer_disconnected.connect(func(id: int) -> void: abgemeldet.emit(id))
	multiplayer.connected_to_server.connect(func() -> void: verbunden.emit())
	multiplayer.connection_failed.connect(_verloren)
	multiplayer.server_disconnected.connect(_verloren)

func _verloren() -> void:
	multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()
	getrennt.emit()

## Die eigene Adresse im WLAN. WLAN-Anschlüsse gehen vor, virtuelle Netze werden gemieden.
static func eigene_adresse() -> String:
	var beste := ""
	var punkte := -1
	for i: Dictionary in IP.get_local_interfaces():
		var n: String = i["name"]
		for a: String in i["addresses"]:
			var privat := a.begins_with("192.168.") or a.begins_with("10.") or (a.begins_with("172.") and int(a.get_slice(".", 1)) in range(16, 32))
			if not privat:
				continue
			var p := 3 if n in ["en0", "wlan0"] else (2 if n.begins_with("en") or n.begins_with("wlan") else 1)
			if p > punkte:
				punkte = p
				beste = a
	return beste

# ---------- Gastgeber (Quest) ----------
func gastgeber_starten() -> Error:
	var p := ENetMultiplayerPeer.new()
	var f := p.create_server(PORT, MAX_SPIELER)
	if f != OK:
		return f
	multiplayer.multiplayer_peer = p
	_such_server = UDPServer.new()
	_such_server.listen(SUCH_PORT)
	return OK

# ---------- iPhone ----------
func suche_starten() -> void:
	_sucher = PacketPeerUDP.new()
	_sucher.bind(0)
	_such_uhr = 0.0

func suche_beenden() -> void:
	if _sucher:
		_sucher.close()
		_sucher = null

## Nimmt eine ganze Adresse oder nur den Code (letzte Zahl der Adresse).
func beitreten(ziel: String) -> Error:
	ziel = ziel.strip_edges()
	if not ziel.contains("."):
		var ich := eigene_adresse()
		if ich == "" or not ziel.is_valid_int():
			return ERR_INVALID_PARAMETER
		ziel = ich.substr(0, ich.rfind(".") + 1) + ziel
	if not ziel.is_valid_ip_address():
		return ERR_INVALID_PARAMETER
	var p := ENetMultiplayerPeer.new()
	var f := p.create_client(ziel, PORT)
	if f == OK:
		multiplayer.multiplayer_peer = p
	return f

func _process(dt: float) -> void:
	if _such_server:
		_such_server.poll()
		while _such_server.is_connection_available():
			var p := _such_server.take_connection()
			if p.get_packet().get_string_from_utf8() == FRAGE:
				p.put_packet(ANTWORT.to_utf8_buffer())
	if _sucher:
		while _sucher.get_available_packet_count() > 0:
			var text := _sucher.get_packet().get_string_from_utf8()
			var von := _sucher.get_packet_ip()
			if text == ANTWORT:
				suche_beenden()
				spiel_gefunden.emit(von)
				return
		_such_uhr -= dt
		if _such_uhr <= 0.0:
			_such_uhr = 2.5
			_ueberall_fragen()

## Fragt jede Adresse im WLAN einzeln. So klappt es ohne Sondergenehmigung von Apple.
func _ueberall_fragen() -> void:
	var ich := eigene_adresse()
	var ziele := ["127.0.0.1"] if OS.get_name() == "macOS" else []
	if ich != "":
		var netzteil := ich.substr(0, ich.rfind(".") + 1)
		for i in range(1, 255):
			ziele.append(netzteil + str(i))
	for z in ziele:
		_sucher.set_dest_address(z, SUCH_PORT)
		_sucher.put_packet(FRAGE.to_utf8_buffer())

# ---------- Nachrichten iPhone -> Quest ----------
@rpc("any_peer", "call_remote", "reliable")
func anmelden(spieler_name: String, art: String, koennen: float) -> void:
	if multiplayer.is_server() and Regeln.ARTEN.has(art) and is_finite(koennen):
		angemeldet.emit(multiplayer.get_remote_sender_id(), spieler_name.strip_edges().left(12), art, clampf(koennen, 0.0, 1.0))

@rpc("any_peer", "call_remote", "unreliable_ordered", 1)
func lage(pos: Vector3, yaw: float, pitch: float) -> void:
	if multiplayer.is_server() and pos.is_finite() and is_finite(yaw) and is_finite(pitch):
		lage_erhalten.emit(multiplayer.get_remote_sender_id(), pos, yaw, pitch)

@rpc("any_peer", "call_remote", "reliable")
func faehigkeit() -> void:
	if multiplayer.is_server():
		faehigkeit_erhalten.emit(multiplayer.get_remote_sender_id())

@rpc("any_peer", "call_remote", "reliable")
func zappeln() -> void:
	if multiplayer.is_server():
		zappeln_erhalten.emit(multiplayer.get_remote_sender_id())

# ---------- Nachrichten Quest -> iPhone ----------
@rpc("authority", "call_remote", "unreliable_ordered", 2)
func welt(w: PackedFloat32Array) -> void:
	welt_erhalten.emit(w)

@rpc("authority", "call_remote", "reliable")
func ereignis(art: String, daten: Dictionary) -> void:
	ereignis_erhalten.emit(art, daten)

@rpc("authority", "call_remote", "unreliable")
func zug(v: Vector3) -> void:
	zug_erhalten.emit(v)
