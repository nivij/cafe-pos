import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'app/core/config/routes/app_router.dart';
import 'app/core/config/routes/app_routes.dart';
import 'app/core/theme/app_theme.dart';
import 'app/core/storage/session_service.dart';
import 'app/features/auth/bloc/auth_bloc.dart';
import 'app/features/dashboard/bloc/dashboard_bloc.dart';
import 'app/features/dashboard/bloc/dashboard_event.dart';

// Models
import 'app/shared/models/user.dart';
import 'app/shared/models/branch.dart';
import 'app/shared/models/expense.dart';
import 'app/shared/models/order_items.dart';
import 'app/shared/models/orders.dart';
import 'app/shared/models/staff.dart';
import 'app/shared/models/admin_credentials.dart';
import 'app/shared/models/table_model.dart';
import 'app/shared/models/inventory_item.dart';
import 'app/shared/models/inventory_movement.dart';
import 'app/shared/models/purchase.dart';
import 'app/shared/models/shift.dart';
import 'app/shared/models/category.dart';
import 'app/shared/models/menu_item.dart';

// Enums
import 'app/shared/enums/user_role.dart';
import 'app/shared/enums/order_status_Adaptar.dart';
import 'app/shared/enums/expense_category.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();
  await Hive.deleteFromDisk();
  // ── Register all adapters (typeIds must be unique — no gaps, no duplicates) ─
  Hive.registerAdapter(OrdersAdapter());             // typeId 0
  Hive.registerAdapter(OrderItemAdapter());          // typeId 1
  Hive.registerAdapter(ExpenseAdapter());            // typeId 2
  Hive.registerAdapter(StaffAdapter());              // typeId 3
  Hive.registerAdapter(UserRoleAdapter());           // typeId 4
  Hive.registerAdapter(BranchAdapter());             // typeId 5
  Hive.registerAdapter(TableModelAdapter());         // typeId 6
  Hive.registerAdapter(AdminCredentialsAdapter());   // typeId 7
  Hive.registerAdapter(InventoryItemAdapter());      // typeId 8
  Hive.registerAdapter(MovementTypeAdapter());       // typeId 9
  Hive.registerAdapter(OrderStatusAdapter());        // typeId 10
  Hive.registerAdapter(InventoryMovementAdapter());  // typeId 18
  Hive.registerAdapter(PurchaseItemAdapter());       // typeId 12
  Hive.registerAdapter(PurchaseAdapter());           // typeId 13
  Hive.registerAdapter(ExpenseCategoryAdapter());    // typeId 14
  Hive.registerAdapter(ShiftAdapter());              // typeId 15
  Hive.registerAdapter(CategoryAdapter());           // typeId 16
  Hive.registerAdapter(MenuItemAdapter());           // typeId 17

  await SessionService.init();

  await Future.wait([
    // Existing boxes
    Hive.openBox<TableModel>('tables'),
    Hive.openBox<Branch>('branches'),
    Hive.openBox<Staff>('staff'),
    Hive.openBox<Expense>('expenses'),
    Hive.openBox<Orders>('orders'),
    Hive.openBox<AdminCredentials>('admin'),
    // New boxes
    Hive.openBox<InventoryItem>('inventory_items'),
    Hive.openBox<InventoryMovement>('inventory_movements'),
    Hive.openBox<Purchase>('purchases'),
    Hive.openBox<Shift>('shifts'),
    Hive.openBox<Category>('categories'),
    Hive.openBox<MenuItem>('menu_items'),
  ]);

  runApp(const CafePOSApp());
}

class CafePOSApp extends StatelessWidget {
  const CafePOSApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => AuthBloc()),
        BlocProvider(create: (_) => DashboardBloc()),
      ],
      child: BlocListener<AuthBloc, User?>(
        listener: (context, user) {
          context.read<DashboardBloc>()
            ..setBranchId(user?.branchId)
            ..add(LoadDashboard());
        },
        child: MaterialApp(
          title: 'Cafe POS',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.darkTheme,
          initialRoute: SessionService.restore() != null
              ? AppRoutes.dashboard
              : AppRoutes.login,
          onGenerateRoute: AppRouter.generateRoute,
        ),
      ),
    );
  }
}
