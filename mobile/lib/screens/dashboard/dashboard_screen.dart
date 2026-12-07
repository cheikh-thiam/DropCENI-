import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/theme/app_theme.dart';
import '../../admin/admin_gate.dart';
import '../calculator/calculator_screen.dart';
import '../my_store/store_screen.dart';
import '../orders/orders_screen.dart';
import '../products/products_screen.dart';
import 'home_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _index = 0;
  final _pages = const [
    HomeScreen(),
    OrdersScreen(),
    ProductsScreen(),
    AccountScreen(),
  ];

  void _quickActions() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.add_business_outlined),
              title: const Text('Créer ma boutique'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const StoreScreen()));
              },
            ),
            ListTile(
              leading: const Icon(Icons.calculate_outlined),
              title: const Text('Calculer une marge'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const CalculatorScreen()));
              },
            ),
            ListTile(
              leading: const Icon(Icons.inventory_2_outlined),
              title: const Text('Parcourir les produits'),
              onTap: () {
                Navigator.pop(context);
                setState(() => _index = 2);
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: const Text('DropCENI', style: TextStyle(fontWeight: FontWeight.w800)),
          actions: [
            IconButton(
              tooltip: 'Déconnexion',
              onPressed: () async => Supabase.instance.client.auth.signOut(),
              icon: const Icon(Icons.logout),
            ),
          ],
        ),
        body: IndexedStack(index: _index, children: _pages),
        floatingActionButton: FloatingActionButton(
          onPressed: _quickActions,
          backgroundColor: AppColors.blue,
          foregroundColor: Colors.white,
          tooltip: 'Actions rapides',
          child: const Icon(Icons.add),
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
        bottomNavigationBar: BottomAppBar(
          shape: const CircularNotchedRectangle(),
          notchMargin: 7,
          child: SizedBox(
            height: 58,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _NavItem(icon: Icons.home_outlined, label: 'Accueil', selected: _index == 0, onTap: () => setState(() => _index = 0)),
                _NavItem(icon: Icons.receipt_long_outlined, label: 'Commandes', selected: _index == 1, onTap: () => setState(() => _index = 1)),
                const SizedBox(width: 46),
                _NavItem(icon: Icons.inventory_2_outlined, label: 'Produits', selected: _index == 2, onTap: () => setState(() => _index = 2)),
                _NavItem(icon: Icons.menu, label: 'Menu', selected: _index == 3, onTap: () => setState(() => _index = 3)),
              ],
            ),
          ),
        ),
      );
}

class _NavItem extends StatelessWidget {
  const _NavItem({required this.icon, required this.label, required this.selected, required this.onTap});

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: SizedBox(
          width: 61,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 20, color: selected ? AppColors.blue : Colors.blueGrey),
              const SizedBox(height: 3),
              Text(label, style: TextStyle(fontSize: 9, color: selected ? AppColors.blue : Colors.blueGrey)),
            ],
          ),
        ),
      );
}

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = Supabase.instance.client.auth.currentUser;
    final firstName = user?.userMetadata?['first_name'] as String? ?? 'Compte';
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Text('Menu', style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 16),
        Card(
          child: ListTile(
            leading: const CircleAvatar(child: Icon(Icons.person_outline)),
            title: Text(firstName),
            subtitle: Text(user?.email ?? ''),
          ),
        ),
        Card(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.storefront_outlined),
                title: const Text('Ma boutique'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const StoreScreen())),
              ),
              ListTile(
                leading: const Icon(Icons.calculate_outlined),
                title: const Text('Calculateur'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const CalculatorScreen())),
              ),
              FutureBuilder<Map<String, dynamic>?>(
                key: ValueKey(user?.id),
                future: Supabase.instance.client
                    .from('profiles')
                    .select('role,account_status')
                    .eq('id', user?.id ?? '')
                    .maybeSingle(),
                builder: (context, snapshot) {
                  if (snapshot.data?['role'] != 'admin' || snapshot.data?['account_status'] != 'active') {
                    return const SizedBox.shrink();
                  }
                  return ListTile(
                    leading: const Icon(Icons.admin_panel_settings_outlined),
                    title: const Text('Administration'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const AdminGate())),
                  );
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}
