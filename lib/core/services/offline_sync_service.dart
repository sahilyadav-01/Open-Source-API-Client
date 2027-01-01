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
      bool dropCorruptAction = false;
      try {
        final decoded = jsonDecode(action.payload);
        if (decoded is! Map<String, dynamic>) {
          dropCorruptAction = true;
        } else if (action.actionType == 'STAR_REPO' || action.actionType == 'UNSTAR_REPO') {
          final owner = decoded['owner'];
          final repo = decoded['repo'];
          if (owner is! String || owner.isEmpty || repo is! String || repo.isEmpty) {
            dropCorruptAction = true;
          } else {
            final encodedOwner = Uri.encodeComponent(owner);
            final encodedRepo = Uri.encodeComponent(repo);
            final path = '/user/starred/$encodedOwner/$encodedRepo';
            if (action.actionType == 'STAR_REPO') {
              await _apiClient.put(path);
            } else {
              await _apiClient.delete(path);
            }
            success = true;
          }
        } else {
          dropCorruptAction = true;
        }
      } on FormatException catch (e) {
        AppLogger.error('OfflineSyncService: Dropping malformed action ${action.id} - $e');
        dropCorruptAction = true;
      } catch (e) {
        AppLogger.error('OfflineSyncService: Error processing action ${action.id} - $e');
        break; // Stop processing further actions if network fails
      }

      if (success || dropCorruptAction) {
        await _isar.writeTxn(() async {
          await _isar.queuedActionEntitys.delete(action.id);
        });
      }
    }
  }
}
