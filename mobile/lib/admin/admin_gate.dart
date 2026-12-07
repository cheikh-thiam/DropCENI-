import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AdminGate extends StatelessWidget {
  const AdminGate({super.key});

  @override
  Widget build(BuildContext context) {
    final userId = Supabase.instance.client.auth.currentUser?.id;
    if (userId == null) return const _AdminDenied(message: 'Connectez-vous pour continuer.');
    return FutureBuilder<Map<String, dynamic>?>(
      future: Supabase.instance.client
          .from('profiles')
          .select('role,account_status')
          .eq('id', userId)
          .maybeSingle(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const _AdminDenied(message: 'Impossible de vérifier les autorisations administrateur.');
        }
        if (!snapshot.hasData) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        final profile = snapshot.data;
        if (profile?['role'] != 'admin' || profile?['account_status'] != 'active') {
          return const _AdminDenied(message: 'Accès réservé à un administrateur DropCENI.');
        }
        return Scaffold(
          appBar: AppBar(title: const Text('Administration')),
          body: const Padding(
            padding: EdgeInsets.all(20),
            child: Text(
              'Accès administrateur vérifié dans Supabase. Les écrans de gestion complète sont disponibles via l’espace web /admin.',
            ),
          ),
        );
      },
    );
  }
}

class _AdminDenied extends StatelessWidget {
  const _AdminDenied({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Administration')),
        body: Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(message, textAlign: TextAlign.center))),
      );
}
