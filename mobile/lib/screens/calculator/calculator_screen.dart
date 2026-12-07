import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  final _controllers = List.generate(5, (_) => TextEditingController(text: '0'));
  final _labels = const ['Prix d’achat', 'Prix de vente', 'Publicité', 'Livraison', 'Autres dépenses'];

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  int get _profit {
    final values = _controllers.map((controller) => int.tryParse(controller.text) ?? 0).toList();
    return values[1] - values[0] - values[2] - values[3] - values[4];
  }

  @override
  Widget build(BuildContext context) {
    final amount = NumberFormat.decimalPattern('fr_SN');
    final sale = int.tryParse(_controllers[1].text) ?? 0;
    final margin = sale == 0 ? null : _profit / sale * 100;
    return Scaffold(
      appBar: AppBar(title: const Text('Calculateur')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          for (var index = 0; index < _controllers.length; index++) ...[
            TextField(
              controller: _controllers[index],
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: '${_labels[index]} (FCFA)'),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 12),
          ],
          Card(child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Bénéfice estimé : ${amount.format(_profit)} FCFA'),
                const SizedBox(height: 8),
                Text('Marge estimée : ${margin?.toStringAsFixed(1) ?? '—'} %'),
                const SizedBox(height: 8),
                const Text('Estimation indicative, sans garantie de revenus.', style: TextStyle(fontSize: 11)),
              ],
            ),
          )),
        ],
      ),
    );
  }
}
