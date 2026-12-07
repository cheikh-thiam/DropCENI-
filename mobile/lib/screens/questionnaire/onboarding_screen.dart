import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, required this.onCompleted});

  final VoidCallback onCompleted;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  String? _source;
  int? _goal;
  String? _channel;
  bool _saving = false;
  String? _error;

  Future<void> _save() async {
    if (_source == null || _goal == null || _channel == null) {
      setState(() => _error = 'Répondez aux trois questions pour continuer.');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final userId = Supabase.instance.client.auth.currentUser!.id;
      await Supabase.instance.client.from('user_onboarding').upsert({
        'user_id': userId,
        'discovery_source': _source,
        'monthly_goal': _goal,
        'sales_channel': _channel,
      });
      widget.onCompleted();
    } on PostgrestException {
      if (mounted) setState(() => _error = 'Les réponses n’ont pas pu être enregistrées.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Votre activité')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text('Faisons connaissance', style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 8),
          const Text('Vos objectifs sont déclaratifs et ne représentent pas une promesse de revenus.'),
          const SizedBox(height: 22),
          _choice<String>('Comment avez-vous découvert DropCENI ?', _source, ['TikTok', 'Instagram', 'Facebook', 'YouTube', 'Snapchat', 'Un ami', 'Autre'], (value) => setState(() => _source = value)),
          _choice<int>('Quel est votre objectif mensuel ?', _goal, [100000, 300000, 1000000], (value) => setState(() => _goal = value), label: (value) => '$value FCFA'),
          _choice<String>('Quel canal de vente souhaitez-vous utiliser ?', _channel, ['online_store', 'whatsapp_phone'], (value) => setState(() => _channel = value), label: (value) => value == 'online_store' ? 'Ma boutique en ligne' : 'WhatsApp / Téléphone'),
          if (_error != null) Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
          const SizedBox(height: 12),
          FilledButton(onPressed: _saving ? null : _save, child: Text(_saving ? 'Enregistrement…' : 'Continuer')),
        ],
      ),
    );
  }

  Widget _choice<T>(
    String title,
    T? value,
    List<T> options,
    ValueChanged<T?> onChanged, {
    String Function(T)? label,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: DropdownButtonFormField<T>(
        value: value,
        decoration: InputDecoration(labelText: title),
        items: options.map((option) => DropdownMenuItem(
          value: option,
          child: Text(label?.call(option) ?? option.toString()),
        )).toList(),
        onChanged: onChanged,
      ),
    );
  }
}
