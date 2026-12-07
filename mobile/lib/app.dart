import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/theme/app_theme.dart';
import 'core/widgets/dropceni_mark.dart';
import 'screens/authentication/sign_in_screen.dart';
import 'screens/dashboard/dashboard_screen.dart';
import 'screens/questionnaire/onboarding_screen.dart';

class DropCeniApp extends StatelessWidget {
  const DropCeniApp({super.key, required this.supabaseConfigured});

  final bool supabaseConfigured;

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'DropCENI',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: supabaseConfigured ? const AuthGate() : const SupabaseSetupScreen(),
      );
}

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  String? _completedUserId;

  @override
  Widget build(BuildContext context) => StreamBuilder<AuthState>(
        stream: Supabase.instance.client.auth.onAuthStateChange,
        builder: (context, snapshot) {
          final session = snapshot.data?.session ??
              Supabase.instance.client.auth.currentSession;
          if (session == null) {
            _completedUserId = null;
            return const SignInScreen();
          }
          if (_completedUserId == session.user.id) {
            return const DashboardScreen();
          }
          return FutureBuilder<String?>(
            key: ValueKey(session.user.id),
            future: _loadAccountState(session.user.id),
            builder: (context, onboarding) {
              if (onboarding.hasError) {
                return ErrorScreen(
                  message: 'Impossible de charger votre profil.',
                  onRetry: () => setState(() {}),
                );
              }
              if (!onboarding.hasData) {
                return const Scaffold(body: Center(child: CircularProgressIndicator()));
              }
              if (onboarding.data == 'suspended') return const AccountSuspendedScreen();
              if (onboarding.data == 'ready') return const DashboardScreen();
              return OnboardingScreen(
                onCompleted: () => setState(() => _completedUserId = session.user.id),
              );
            },
          );
        },
      );

  Future<String> _loadAccountState(String userId) async {
    final client = Supabase.instance.client;
    final profile = await client
        .from('profiles')
        .select('account_status')
        .eq('id', userId)
        .maybeSingle();
    if (profile?['account_status'] == 'suspended') return 'suspended';
    final onboarding = await client
        .from('user_onboarding')
        .select('user_id')
        .eq('user_id', userId)
        .maybeSingle();
    return onboarding == null ? 'onboarding' : 'ready';
  }
}

class AccountSuspendedScreen extends StatelessWidget {
  const AccountSuspendedScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Compte suspendu', style: Theme.of(context).textTheme.headlineSmall),
                const SizedBox(height: 10),
                const Text('Contactez l’équipe DropCENI pour obtenir de l’aide.'),
                const SizedBox(height: 18),
                OutlinedButton(
                  onPressed: () => Supabase.instance.client.auth.signOut(),
                  child: const Text('Se déconnecter'),
                ),
              ],
            ),
          ),
        ),
      );
}

class SupabaseSetupScreen extends StatelessWidget {
  const SupabaseSetupScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const DropCeniMark(),
                const SizedBox(height: 22),
                Text('Bienvenue sur DropCENI', style: Theme.of(context).textTheme.headlineSmall),
                const SizedBox(height: 10),
                const Text(
                  'Configurez SUPABASE_URL et SUPABASE_ANON_KEY avec --dart-define pour activer la connexion sécurisée.',
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      );
}

class ErrorScreen extends StatelessWidget {
  const ErrorScreen({super.key, required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(message, textAlign: TextAlign.center),
                const SizedBox(height: 14),
                FilledButton(onPressed: onRetry, child: const Text('Réessayer')),
              ],
            ),
          ),
        ),
      );
}
