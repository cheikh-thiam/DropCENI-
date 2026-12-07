import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../services/supabase_service.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final service = SupabaseService(Supabase.instance.client);
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(title: const Text('Commandes')),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: service.getMyOrders(),
        builder: (context, snapshot) {
          if (snapshot.hasError) return const Center(child: Text('Impossible de charger les commandes.'));
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          if (snapshot.data!.isEmpty) return const Center(child: Text('Aucune commande à afficher.'));
          return ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: snapshot.data!.length,
            itemBuilder: (context, index) {
              final order = snapshot.data![index];
              final id = (order['id'] as String).substring(0, 8).toUpperCase();
              final amount = NumberFormat.decimalPattern('fr_SN').format(order['total_amount']);
              return Card(
                child: ListTile(
                  title: Text('Commande #$id'),
                  subtitle: Text('${order['status']} • $amount FCFA'),
                  trailing: const Icon(Icons.chevron_right),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
