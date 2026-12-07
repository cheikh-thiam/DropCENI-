import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_theme.dart';
import '../../models/product.dart';
import '../../services/supabase_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ProductsScreen extends StatelessWidget {
  const ProductsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final service = SupabaseService(Supabase.instance.client);
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(title: const Text('Produits')),
      body: FutureBuilder<List<Product>>(
        future: service.getCatalog(),
        builder: (context, snapshot) {
          if (snapshot.hasError) return const Center(child: Text('Impossible de charger le catalogue. Réessayez plus tard.'));
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          if (snapshot.data!.isEmpty) return const Center(child: Text('Aucun produit publié pour le moment.'));
          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
            itemCount: snapshot.data!.length,
            itemBuilder: (context, index) {
              final product = snapshot.data![index];
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(12),
                  leading: Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(10)),
                    child: product.images.isNotEmpty
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: Image.network(
                                product.images.first,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) =>
                                    const Icon(Icons.inventory_2_outlined),
                              ),
                            )
                        : const Icon(Icons.inventory_2_outlined, color: AppColors.blue),
                  ),
                  title: Text(product.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text('${NumberFormat.decimalPattern('fr_SN').format(product.priceXof)} FCFA${product.isWinning ? ' • Produit gagnant' : ''}'),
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
