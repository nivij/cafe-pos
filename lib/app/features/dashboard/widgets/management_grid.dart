import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/config/routes/app_routes.dart';
import '../../auth/bloc/auth_bloc.dart';
import 'management_card.dart';

class ManagementGrid extends StatelessWidget {

  const ManagementGrid({super.key});

  @override
  Widget build(BuildContext context) {

    final auth = context.read<AuthBloc>();

    return GridView.count(
      crossAxisCount: 3,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,

      children: [

        /// STAFF (Admin + Manager)
        if (auth.isAdmin || auth.isManager)
          ManagementCard(
            title: "Staff",
            icon: Icons.people,
            onTap: () {
              Navigator.pushNamed(context, AppRoutes.staff);
            },
          ),

        /// BRANCHES (Admin only)
        if (auth.isAdmin)
          ManagementCard(
            title: "Branches",
            icon: Icons.store,
            onTap: () {
              Navigator.pushNamed(context, AppRoutes.branches);
            },
          ),

        /// ORDERS (Manager + Cashier)
        if (auth.isManager || auth.isCashier)
          ManagementCard(
            title: "Orders",
            icon: Icons.receipt_long,
            onTap: () {
              Navigator.pushNamed(context, AppRoutes.orders);
            },
          ),

        /// MENU (Admin + Manager)
        // if (auth.isAdmin || auth.isManager)
        //   ManagementCard(
        //     title: "Menu",
        //     icon: Icons.restaurant_menu,
        //     onTap: () {
        //       Navigator.pushNamed(context, AppRoutes.menu);
        //     },
        //   ),

        /// EXPENSES (Admin + Manager)
        if (auth.isAdmin || auth.isManager)
          ManagementCard(
            title: "Expenses",
            icon: Icons.money,
            onTap: () {
              Navigator.pushNamed(context, AppRoutes.expenses);
            },
          ),

        if (auth.isManager || auth.isCashier)
          ManagementCard(
            title: "Tables",
            icon: Icons.table_restaurant,
            onTap: () {
              Navigator.pushNamed(context, AppRoutes.tableManagement);
            },
          ),
        /// TABLES (Manager + Cashier)
        if (auth.isManager || auth.isCashier)
          ManagementCard(
            title: " Add Tables",
            icon: Icons.table_restaurant,
            onTap: () {
              Navigator.pushNamed(context, AppRoutes.tables);
            },
          ),

      ],
    );
  }
}