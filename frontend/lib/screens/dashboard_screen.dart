import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/player_controller.dart';
import '../models/player_model.dart';
import '../utils/download_helper.dart';
import '../utils/ui_helpers.dart';

class DashboardScreen extends GetView<PlayerController> {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Players'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => controller.refreshPlayers(),
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: Stack(
        children: [
          Obx(() {
            if (controller.players.isEmpty) {
              return const Center(
                  child: Text('No players cached. Tap Sync to load.'));
            }
            return ListView.builder(
              itemCount: controller.players.length,
              itemBuilder: (context, index) {
                final player = controller.players[index];
                return _PlayerListItem(player: player);
              },
            );
          }),
          Obx(() {
            if (!controller.isCsvLoading.value) return const SizedBox.shrink();
            return Container(
              color: Colors.black26,
              child: const Center(child: CircularProgressIndicator()),
            );
          }),
        ],
      ),
      floatingActionButton: Obx(() {
        final isLoading = controller.isCsvLoading.value;
        return FloatingActionButton.extended(
          onPressed: isLoading ? null : _onSyncTap,
          icon: const Icon(Icons.download),
          label: const Text('Sync & Download CSV'),
        );
      }),
    );
  }

  Future<void> _onSyncTap() async {
    try {
      final csv = await controller.triggerCsvDownload();
      if (csv != null && csv.isNotEmpty) {
        downloadCsvFile(csv, 'players.csv');
        showSuccessSnackbar('CSV downloaded (${csv.split('\n').length - 1} players)');
      } else {
        showErrorSnackbar('Failed to download CSV');
      }
    } catch (e) {
      showErrorSnackbar('Error: $e');
    }
  }
}

class _PlayerListItem extends StatelessWidget {
  final Player player;

  const _PlayerListItem({required this.player});

  @override
  Widget build(BuildContext context) {
    final name = '${player.firstName} ${player.lastName}'.trim();
    return ListTile(
      title: Text(name.isNotEmpty ? name : 'Player #${player.id}'),
      subtitle: Text('${player.team} • ${player.position}'),
    );
  }
}
