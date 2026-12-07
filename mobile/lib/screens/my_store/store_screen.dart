import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../services/supabase_service.dart';

class StoreScreen extends StatefulWidget {
  const StoreScreen({super.key});

  @override
  State<StoreScreen> createState() => _StoreScreenState();
}

class _StoreScreenState extends State<StoreScreen> {
  final _name = TextEditingController();
  final _slug = TextEditingController();
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _slug.dispose();
    super.dispose();
  }

  Future<void> _createStore() async {
    final slug = _slug.text.trim().toLowerCase();
    if (_name.text.trim().length < 2 || !RegExp(r'^[a-z0-9](?:[a-z0-9-]*[a-z0-9])?$').hasMatch(slug) || slug.length < 3) {
      setState(() => _error = 'Vérifiez le nom et l’adresse (3 caractères minimum, lettres/chiffres/tirets).');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final client = Supabase.instance.client;
      await client.from('stores').insert({
        'owner_id': client.auth.currentUser!.id,
        'name': _name.text.trim(),
        'slug': slug,
      });
      setState(() {});
    } on PostgrestException catch (error) {
      setState(() => _error = error.code == '23505' ? 'Cette adresse est déjà utilisée.' : 'La création a échoué. Vérifiez votre forfait et les migrations.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _toggleStore(String id, String currentStatus) async {
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await Supabase.instance.client
          .from('stores')
          .update({'status': currentStatus == 'active' ? 'inactive' : 'active'})
          .eq('id', id);
      setState(() {});
    } on PostgrestException {
      setState(() => _error = 'Le statut de la boutique n’a pas pu être modifié.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final service = SupabaseService(Supabase.instance.client);
    return Scaffold(
      appBar: AppBar(title: const Text('Ma boutique')),
      body: FutureBuilder<Map<String, dynamic>?>(
        future: service.getMyStore(),
        builder: (context, snapshot) {
          if (snapshot.hasError) return const Center(child: Text('Impossible de charger votre boutique.'));
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          final store = snapshot.data;
          if (store != null) {
            return ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Card(child: ListTile(
                  leading: const Icon(Icons.storefront_outlined),
                  title: Text(store['name'] as String),
                  subtitle: Text('${store['slug']}.dropceni.com • ${store['status']}'),
                )),
                const SizedBox(height: 10),
                FilledButton(
                  onPressed: _saving ? null : () => _toggleStore(store['id'] as String, store['status'] as String),
                  child: Text(_saving ? 'Mise à jour…' : store['status'] == 'active' ? 'Désactiver la boutique' : 'Activer la boutique'),
                ),
                if (_error != null) Padding(padding: const EdgeInsets.only(top: 10), child: Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error))),
                const SizedBox(height: 10),
                const Text('Le sous-domaine nécessite la configuration du domaine, du DNS wildcard et du HTTPS.'),
              ],
            );
          }
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text('Créer ma boutique', style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 16),
              TextField(controller: _name, decoration: const InputDecoration(labelText: 'Nom de la boutique')),
              const SizedBox(height: 12),
              TextField(controller: _slug, decoration: const InputDecoration(labelText: 'Adresse (ex. ma-boutique)')),
              if (_error != null) Padding(padding: const EdgeInsets.only(top: 12), child: Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error))),
              const SizedBox(height: 16),
              FilledButton(onPressed: _saving ? null : _createStore, child: Text(_saving ? 'Création…' : 'Créer ma boutique')),
            ],
          );
        },
      ),
    );
  }
}
