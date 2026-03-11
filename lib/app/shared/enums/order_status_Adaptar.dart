import 'package:hive/hive.dart';
import '../models/order_status.dart';

class OrderStatusAdapter extends TypeAdapter<OrderStatus> {
  @override
  final int typeId = 10;

  @override
  OrderStatus read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return OrderStatus.open;
      case 1:
        return OrderStatus.hold;
      case 2:
        return OrderStatus.paid;
      case 3:
        return OrderStatus.cancelled;
      default:
        return OrderStatus.open;
    }
  }

  @override
  void write(BinaryWriter writer, OrderStatus obj) {
    switch (obj) {
      case OrderStatus.open:
        writer.writeByte(0);
        break;
      case OrderStatus.hold:
        writer.writeByte(1);
        break;
      case OrderStatus.paid:
        writer.writeByte(2);
        break;
      case OrderStatus.cancelled:
        writer.writeByte(3);
        break;
    }
  }
}