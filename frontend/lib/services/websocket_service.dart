import 'package:socket_io_client/socket_io_client.dart' as io;

import '../models/player_model.dart';

class WebSocketService {
  static final WebSocketService _instance = WebSocketService._internal();
  factory WebSocketService() => _instance;

  WebSocketService._internal();

  static const String baseUrl = 'http://localhost:3000';

  io.Socket? _socket;
  void Function(Player)? onPlayerUpdated;

  void connect() {
    if (_socket != null && _socket!.connected) return;

    _socket = io.io(
      baseUrl,
      io.OptionBuilder().setTransports(['websocket']).build(),
    );

    _socket!.onConnect((_) {
      // Connected
    });

    _socket!.on('player_updated', (data) {
      try {
        final map = data as Map<String, dynamic>?;
        if (map == null) return;
        final playerData = map['player'];
        if (playerData is Map<String, dynamic>) {
          final player = Player.fromJson(playerData);
          onPlayerUpdated?.call(player);
        }
      } catch (_) {
        // Ignore malformed payloads
      }
    });

    _socket!.onDisconnect((_) {
      // Disconnected
    });

    _socket!.onConnectError((err) {
      // Connection error
    });
  }

  void disconnect() {
    _socket?.disconnect();
    _socket?.dispose();
    _socket = null;
  }
}
