import 'dart:convert';
import 'package:isar_community/isar.dart';
import '../database/entities/queued_action_entity.dart';
import '../api/api_client.dart';
import '../logger/app_logger.dart';

class OfflineSyncService {
  final Isar _isar;
  final ApiClient _apiClient;

  OfflineSyncService(this._isar, this._apiClient);

  Future<void> enqueueAction(String actionType, Map<String, dynamic> payload) async {
    final entity = QueuedActionEntity()
      ..actionType = actionType
      ..payload = jsonEncode(payload)
      ..timestamp = DateTime.now();

    await _isar.writeTxn(() async {
      await _isar.queuedActionEntitys.put(entity);
    });
  }

  Future<void> processQueue() async {
    final pendingActions = await _isar.queuedActionEntitys.where().sortByTimestamp().findAll();
    
    for (final action in pendingActions) {
      bool success = false;
      try {
        final payload = jsonDecode(action.payload) as Map<String, dynamic>;
        if (action.actionType == 'STAR_REPO') {
          final owner = payload['owner'];
          final repo = payload['repo'];
          await _apiClient.put('/user/starred/$owner/$repo');
          success = true;
        } else if (action.actionType == 'UNSTAR_REPO') {
          final owner = payload['owner'];
          final repo = payload['repo'];
          await _apiClient.delete('/user/starred/$owner/$repo');
          success = true;
        }
      } catch (e) {
        AppLogger.error('OfflineSyncService: Error processing action ${action.id} - $e');
        break; // Stop processing further actions if network fails
      }

      if (success) {
        await _isar.writeTxn(() async {
          await _isar.queuedActionEntitys.delete(action.id);
        });
      }
    }
  }
}
