import 'package:get/get.dart';

import '../models/player_model.dart';
import '../services/api_service.dart';
import '../services/websocket_service.dart';

class PlayerController extends GetxController {
  final ApiService _apiService = ApiService();
  final WebSocketService _wsService = WebSocketService();

  final RxList<Player> players = <Player>[].obs;

  @override
  void onInit() {
    super.onInit();
    _loadCachedPlayers();
    _wsService.onPlayerUpdated = _onPlayerUpdated;
    _wsService.connect();
  }

  @override
  void onClose() {
    _wsService.onPlayerUpdated = null;
    _wsService.disconnect();
    super.onClose();
  }

  Future<void> _loadCachedPlayers() async {
    try {
      final list = await _apiService.fetchCachedPlayers();
      players.assignAll(list);
    } catch (_) {
      players.clear();
    }
  }

  void _onPlayerUpdated(Player player) {
    final idx = players.indexWhere((p) => p.id == player.id);
    if (idx >= 0) {
      players[idx] = player;
      players.refresh();
    } else {
      players.add(player);
    }
    final name = '${player.firstName} ${player.lastName}'.trim();
    Get.snackbar(
      'Update',
      'Player ${name.isNotEmpty ? name : '#'} updated!',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  /// Refreshes the cached players list from the API.
  Future<void> refreshPlayers() async {
    await _loadCachedPlayers();
  }

  final RxBool isCsvLoading = false.obs;

  /// Triggers CSV download via GET /player. Returns CSV string or null.
  Future<String?> triggerCsvDownload() async {
    isCsvLoading.value = true;
    try {
      return await _apiService.triggerCsvDownload();
    } finally {
      isCsvLoading.value = false;
    }
  }
}
