import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/product.dart';

class SupabaseService {
  SupabaseService(this.client);

  final SupabaseClient client;

  Future<List<Product>> getCatalog() async {
    final rows = await client
        .from('products')
        .select('id,name,description,price,images,winning_product')
        .eq('is_active', true)
        .order('created_at', ascending: false);
    return rows.map((row) => Product.fromJson(row)).toList();
  }

  Future<List<Map<String, dynamic>>> getMyOrders() async {
    final rows = await client
        .from('orders')
        .select('id,status,total_amount,created_at')
        .order('created_at', ascending: false);
    return rows;
  }

  Future<List<int>> getDashboardMetrics() async {
    final result = await client.rpc('user_dashboard_metrics');
    if (result is! List || result.isEmpty || result.first is! Map) {
      throw StateError('Dashboard metrics response is invalid.');
    }
    final row = Map<String, dynamic>.from(result.first as Map);
    return [
      (row['order_count'] as num).toInt(),
      (row['product_count'] as num).toInt(),
      (row['delivered_value_xof'] as num).toInt(),
    ];
  }

  Future<Map<String, dynamic>?> getMyStore() async {
    final userId = client.auth.currentUser?.id;
    if (userId == null) return null;
    return client
        .from('stores')
        .select('id,name,slug,status')
        .eq('owner_id', userId)
        .maybeSingle();
  }
}
