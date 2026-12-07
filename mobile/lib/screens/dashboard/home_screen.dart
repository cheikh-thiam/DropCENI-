import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/theme/app_theme.dart';
import '../../services/supabase_service.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = Supabase.instance.client.auth.currentUser;
    final firstName = user?.userMetadata?['first_name'] as String? ?? 'Bienvenue';
    return FutureBuilder<List<int>>(
      future: SupabaseService(Supabase.instance.client).getDashboardMetrics(),
      builder: (context, snapshot) {
        return ListView(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
          children: [
            Text('Bonjour, $firstName', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 5),
            const Text('Voici un aperçu de votre activité.'),
            const SizedBox(height: 18),
            if (snapshot.hasError)
              const _DashboardNotice(message: 'Les données ne sont pas disponibles. Vérifiez votre connexion et les accès Supabase.')
            else if (!snapshot.hasData)
              const LinearProgressIndicator()
            else ...[
              Row(
                children: [
                  Expanded(child: _Metric(label: 'Commandes', value: '${snapshot.data![0]}', icon: Icons.receipt_long_outlined)),
                  const SizedBox(width: 10),
                  Expanded(child: _Metric(label: 'Produits', value: '${snapshot.data![1]}', icon: Icons.inventory_2_outlined)),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(child: _Metric(label: 'Valeur livrée', value: '${NumberFormat.decimalPattern('fr_SN').format(snapshot.data![2])} FCFA', icon: Icons.payments_outlined)),
                  const SizedBox(width: 10),
                  const Expanded(child: _Metric(label: 'Visites', value: '—', icon: Icons.visibility_outlined)),
                ],
              ),
              const SizedBox(height: 8),
              const Text('Valeur basée sur les commandes marquées livrées. Les encaissements et visites ne sont pas encore connectés.', style: TextStyle(fontSize: 11, color: Colors.blueGrey)),
            ],
            const SizedBox(height: 18),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(17),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Activité récente', style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 12),
                    const Text('Les changements de statut de livraison sont gérés par l’administration DropCENI.', style: TextStyle(fontSize: 12, height: 1.5, color: Colors.blueGrey)),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

}

class _Metric extends StatelessWidget {
  const _Metric({required this.label, required this.value, required this.icon});

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: AppColors.blue, size: 19),
              const SizedBox(height: 13),
              Text(value, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
              Text(label, style: const TextStyle(fontSize: 11, color: Colors.blueGrey)),
            ],
          ),
        ),
      );
}

class _DashboardNotice extends StatelessWidget {
  const _DashboardNotice({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => Card(
        color: const Color(0xFFFFF8E9),
        child: Padding(padding: const EdgeInsets.all(14), child: Text(message)),
      );
}
