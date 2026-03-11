class DashboardState {

  final double todaySales;
  final double weeklySales;
  final double monthlySales;

  final int totalOrders;
  final int activeOrders;

  DashboardState({
    required this.todaySales,
    required this.weeklySales,
    required this.monthlySales,
    required this.totalOrders,
    required this.activeOrders,
  });

  factory DashboardState.initial() {
    return DashboardState(
      todaySales: 0,
      weeklySales: 0,
      monthlySales: 0,
      totalOrders: 0,
      activeOrders: 0,
    );
  }

  DashboardState copyWith({
    double? todaySales,
    double? weeklySales,
    double? monthlySales,
    int? totalOrders,
    int? activeOrders,
  }) {
    return DashboardState(
      todaySales: todaySales ?? this.todaySales,
      weeklySales: weeklySales ?? this.weeklySales,
      monthlySales: monthlySales ?? this.monthlySales,
      totalOrders: totalOrders ?? this.totalOrders,
      activeOrders: activeOrders ?? this.activeOrders,
    );
  }
}