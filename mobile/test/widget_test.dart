import 'package:flutter_test/flutter_test.dart';

import 'package:dropceni/app.dart';

void main() {
  testWidgets('shows setup guidance when Supabase is not configured', (tester) async {
    await tester.pumpWidget(const DropCeniApp(supabaseConfigured: false));
    expect(find.text('Bienvenue sur DropCENI'), findsOneWidget);
    expect(find.textContaining('SUPABASE_URL'), findsOneWidget);
  });
}
