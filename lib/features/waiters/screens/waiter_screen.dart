import 'package:flutter/material.dart';

import '../../tables/screens/tables_screen.dart';
import '../../orders/screens/orders_screen.dart';
import '../../../core/l10n/l10n.dart';

class WaiterScreen extends StatelessWidget {
  const WaiterScreen({super.key});
  @override
  Widget build(BuildContext context) => DefaultTabController(
    length: 2,
    child: Column(
      children: [
        TabBar(
          tabs: [
            Tab(text: context.l10n.navTables),
            Tab(text: context.l10n.waiterMisPedidos),
          ],
        ),
        Expanded(child: TabBarView(children: [TablesScreen(), OrdersScreen()])),
      ],
    ),
  );
}
