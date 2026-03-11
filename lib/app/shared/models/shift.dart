import 'package:hive/hive.dart';

part 'shift.g.dart';

@HiveType(typeId: 15)
class Shift extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String staffId;

  @HiveField(2)
  String staffName;

  @HiveField(3)
  String branchId;

  @HiveField(4)
  double openingCash;

  @HiveField(5)
  double? closingCash;

  @HiveField(6)
  DateTime startedAt;

  @HiveField(7)
  DateTime? endedAt;

  @HiveField(8)
  DateTime? scheduledStart; // manager-assigned scheduled start time

  @HiveField(9)
  DateTime? scheduledEnd;   // manager-assigned scheduled end time

  Shift({
    required this.id,
    required this.staffId,
    required this.staffName,
    required this.branchId,
    required this.openingCash,
    required this.startedAt,
    this.closingCash,
    this.endedAt,
    this.scheduledStart,
    this.scheduledEnd,
  });

  bool get isOpen => endedAt == null;
  Duration get duration => (endedAt ?? DateTime.now()).difference(startedAt);

  Duration? get scheduledDuration {
    if (scheduledStart == null || scheduledEnd == null) return null;
    return scheduledEnd!.difference(scheduledStart!);
  }
}
