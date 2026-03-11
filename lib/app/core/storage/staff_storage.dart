import 'package:hive/hive.dart';
import '../../shared/models/staff.dart';

class StaffStorage {

  static const boxName = "staff";

  static List<Staff> getStaff() {
    final box = Hive.box<Staff>(boxName);
    return box.values.toList();
  }

  static Future<void> addStaff(Staff staff) async {
    final box = Hive.box<Staff>(boxName);
    await box.add(staff);
  }

  static Future<void> deleteStaff(int index) async {
    final box = Hive.box<Staff>(boxName);
    await box.deleteAt(index);
  }
}