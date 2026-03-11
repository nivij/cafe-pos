import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../../shared/models/order_status.dart';
import '../../../shared/models/orders.dart';
import 'dashboard_event.dart';
import 'dashboard_state.dart';

class DashboardBloc extends Bloc<DashboardEvent, DashboardState> {

  // Mutable so it can be updated when the user logs in/out
  String? _branchId;

  DashboardBloc({String? branchId})
      : _branchId = branchId,
        super(DashboardState.initial()) {

    on<LoadDashboard>(_loadDashboard);

    // Auto-refresh whenever any order changes
    Hive.box<Orders>('orders').listenable().addListener(() {
      add(LoadDashboard());
    });
  }

  /// Called from main.dart's BlocListener when the logged-in user changes.
  void setBranchId(String? branchId) {
    _branchId = branchId;
  }

  Future<void> _loadDashboard(
    LoadDashboard event,
    Emitter<DashboardState> emit,
  ) async {
    final allOrders = Hive.box<Orders>('orders').values.toList();

    // Filter by branch for non-admin users
    final orders = _branchId == null
        ? allOrders
        : allOrders.where((o) => o.branchId == _branchId).toList();

    final now = DateTime.now();

    final todaySales = orders
        .where((o) => o.status == OrderStatus.paid && _isSameDay(o.createdAt, now))
        .fold<double>(0, (s, o) => s + o.total);

    final weekStart = now.subtract(Duration(days: now.weekday - 1));
    final weeklySales = orders
        .where((o) => o.status == OrderStatus.paid && o.createdAt.isAfter(weekStart.subtract(const Duration(seconds: 1))))
        .fold<double>(0, (s, o) => s + o.total);

    final monthlySales = orders
        .where((o) => o.status == OrderStatus.paid && o.createdAt.year == now.year && o.createdAt.month == now.month)
        .fold<double>(0, (s, o) => s + o.total);

    final activeOrders = orders
        .where((o) => o.status == OrderStatus.open || o.status == OrderStatus.hold)
        .length;

    emit(state.copyWith(
      totalOrders: orders.length,
      activeOrders: activeOrders,
      todaySales: todaySales,
      weeklySales: weeklySales,
      monthlySales: monthlySales,
    ));
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}
