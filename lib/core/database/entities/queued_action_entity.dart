import 'package:isar_community/isar.dart';

part 'queued_action_entity.g.dart';

@collection
class QueuedActionEntity {
  Id id = Isar.autoIncrement;

  @Index()
  late String actionType; // e.g. "STAR_REPO" or "UNSTAR_REPO"

  late String payload; // JSON string payload

  @Index()
  late DateTime timestamp;
}
