import 'package:flutter/material.dart';

import '../../../features/admin/pages/add_staff_page.dart';
import '../../../features/admin/pages/staff_page.dart';
import '../../../features/auth/pages/login_page.dart';
import '../../../features/billing/pages/billing_page.dart';
import '../../../features/branch/pages/add_branch_page.dart';
import '../../../features/branch/pages/branch_page.dart';
import '../../../features/dashboard/pages/dashboard_page.dart';
import '../../../features/expense/pages/add_expense_page.dart';
import '../../../features/expense/pages/expense_page.dart';
import '../../../features/inventory/pages/add_inventory_item_page.dart';
import '../../../features/inventory/pages/add_inventory_movement_page.dart';
import '../../../features/inventory/pages/inventory_movements_page.dart';
import '../../../features/inventory/pages/inventory_page.dart';
import '../../../features/menu_management/pages/add_product_page.dart';
import '../../../features/menu_management/pages/menu_management_page.dart';
import '../../../features/purchases/pages/add_purchase_page.dart';
import '../../../features/purchases/pages/purchases_page.dart';
import '../../../features/reports/pages/order_pages.dart';
import '../../../features/reports/pages/sales_dashboard_page.dart';
import '../../../features/shifts/pages/shifts_page.dart';
import '../../../features/table/pages/table_grid.dart';
import '../../../features/table/pages/table_page.dart';
import '../../../shared/models/inventory_item.dart';
import '../../../shared/models/orders.dart';
import '../../../shared/models/table_model.dart';
import 'app_routes.dart';

class AppRouter {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {

      case AppRoutes.login:
        return MaterialPageRoute(builder: (_) => const LoginPage());

      case AppRoutes.dashboard:
        return MaterialPageRoute(builder: (_) => const DashboardPage());

      // ── Billing ──────────────────────────────────────────
      case AppRoutes.billing:
        final args = settings.arguments;
        if (args is TableModel) {
          return MaterialPageRoute(builder: (_) => BillingPage(table: args));
        }
        if (args is Orders) {
          return MaterialPageRoute(builder: (_) => BillingPage(existingOrder: args));
        }
        return MaterialPageRoute(builder: (_) => const BillingPage());

      // ── Staff ────────────────────────────────────────────
      case AppRoutes.staff:
        return MaterialPageRoute(builder: (_) => const StaffPage());
      case AppRoutes.addStaff:
        return MaterialPageRoute(builder: (_) => const AddStaffPage());

      // ── Branches ─────────────────────────────────────────
      case AppRoutes.branches:
        return MaterialPageRoute(builder: (_) => const BranchPage());
      case AppRoutes.addBranch:
        return MaterialPageRoute(builder: (_) => const AddBranchPage());

      // ── Tables ───────────────────────────────────────────
      case AppRoutes.tables:
        return MaterialPageRoute(builder: (_) => const AddTablePage());
      case AppRoutes.tableManagement:
        return MaterialPageRoute(builder: (_) => const TableGridPage());

      // ── Orders / Reports ─────────────────────────────────
      case AppRoutes.orders:
        return MaterialPageRoute(builder: (_) => const OrdersPage());
      case AppRoutes.salesDashboard:
        return MaterialPageRoute(builder: (_) => const SalesDashboardPage());

      // ── Expenses ─────────────────────────────────────────
      case AppRoutes.expenses:
        return MaterialPageRoute(builder: (_) => const ExpensePage());
      case AppRoutes.addExpense:
        return MaterialPageRoute(builder: (_) => const AddExpensePage());

      // ── Inventory ─────────────────────────────────────────
      case AppRoutes.inventory:
        return MaterialPageRoute(builder: (_) => const InventoryPage());
      case AppRoutes.addInventoryItem:
        return MaterialPageRoute(builder: (_) => const AddInventoryItemPage());
      case AppRoutes.addInventoryMovement:
        final item = settings.arguments as InventoryItem;
        return MaterialPageRoute(
            builder: (_) => AddInventoryMovementPage(item: item));
      case AppRoutes.inventoryMovements:
        final item = settings.arguments as InventoryItem;
        return MaterialPageRoute(
            builder: (_) => InventoryMovementsPage(item: item));

      // ── Purchases ─────────────────────────────────────────
      case AppRoutes.purchases:
        return MaterialPageRoute(builder: (_) => const PurchasesPage());
      case AppRoutes.addPurchase:
        return MaterialPageRoute(builder: (_) => const AddPurchasePage());

      // ── Shifts ────────────────────────────────────────────
      case AppRoutes.shifts:
        return MaterialPageRoute(builder: (_) => const ShiftsPage());

      // ── Menu Management ───────────────────────────────────
      case AppRoutes.menuManagement:
        return MaterialPageRoute(builder: (_) => const MenuManagementPage());
      case AppRoutes.addProduct:
        return MaterialPageRoute(builder: (_) => const AddProductPage());

      default:
        return MaterialPageRoute(
          builder: (_) => const Scaffold(
            body: Center(child: Text('Page Not Found')),
          ),
        );
    }
  }
}
