import 'package:hive/hive.dart';

import '../../shared/models/orders.dart';

class OrderService {

  static Future<void> saveOrder(Orders order) async {

    final box = Hive.box<Orders>('orders');

    await box.add(order);
  }

  static List<Orders> getOrders() {

    final box = Hive.box<Orders>('orders');

    return box.values.toList();
  }

}