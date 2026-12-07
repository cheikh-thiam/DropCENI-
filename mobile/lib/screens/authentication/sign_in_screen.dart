import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/widgets/dropceni_mark.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirmation = TextEditingController();
  final _firstName = TextEditingController();
  final _lastName = TextEditingController();
  final _code = TextEditingController();
  bool _isSignUp = false;
  bool _awaitingCode = false;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _confirmation.dispose();
    _firstName.dispose();
    _lastName.dispose();
    _code.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final auth = Supabase.instance.client.auth;
      if (_awaitingCode) {
        await auth.verifyOTP(
          email: _email.text.trim(),
          token: _code.text.trim(),
          type: OtpType.signup,
        );
      } else if (_isSignUp) {
        final response = await auth.signUp(
          email: _email.text.trim(),
          password: _password.text,
          data: {
            'first_name': _firstName.text.trim(),
            'last_name': _lastName.text.trim(),
          },
        );
        if (response.session == null && mounted) {
          setState(() => _awaitingCode = true);
        }
      } else {
        await auth.signInWithPassword(
          email: _email.text.trim(),
          password: _password.text,
        );
      }
    } on AuthException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } catch (_) {
      if (mounted) setState(() => _error = 'Connexion impossible. Réessayez.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _forgotPassword() async {
    final email = _email.text.trim();
    if (!email.contains('@')) {
      setState(() => _error = 'Saisissez votre adresse e-mail avant de demander un lien.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await Supabase.instance.client.auth.resetPasswordForEmail(email);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Si un compte correspond à cette adresse, un lien lui a été envoyé.')),
        );
      }
    } on AuthException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 430),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Center(child: DropCeniMark()),
                    const SizedBox(height: 20),
                    Text(
                      _awaitingCode
                          ? 'Vérifiez votre e-mail'
                          : _isSignUp
                              ? 'Créer un compte'
                              : 'Bon retour',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _awaitingCode
                          ? 'Entrez le code à six chiffres envoyé à votre adresse.'
                          : 'Trouvez • Ajoutez • Vendez',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 26),
                    if (_error != null) ...[
                      Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
                      const SizedBox(height: 12),
                    ],
                    if (_isSignUp && !_awaitingCode) ...[
                      TextFormField(
                        controller: _firstName,
                        decoration: const InputDecoration(labelText: 'Prénom'),
                        validator: (value) => value == null || value.trim().isEmpty ? 'Champ obligatoire' : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _lastName,
                        decoration: const InputDecoration(labelText: 'Nom'),
                        validator: (value) => value == null || value.trim().isEmpty ? 'Champ obligatoire' : null,
                      ),
                      const SizedBox(height: 12),
                    ],
                    if (!_awaitingCode) ...[
                      TextFormField(
                        controller: _email,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(labelText: 'Adresse e-mail'),
                        validator: (value) => value == null || !value.contains('@') ? 'Adresse e-mail invalide' : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _password,
                        obscureText: true,
                        decoration: const InputDecoration(labelText: 'Mot de passe'),
                        validator: (value) => value == null || value.length < 10 ? '10 caractères minimum' : null,
                      ),
                      if (_isSignUp) ...[
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _confirmation,
                          obscureText: true,
                          decoration: const InputDecoration(labelText: 'Confirmer le mot de passe'),
                          validator: (value) => value != _password.text ? 'Les mots de passe ne correspondent pas' : null,
                        ),
                      ],
                    ] else
                      TextFormField(
                        controller: _code,
                        keyboardType: TextInputType.number,
                        maxLength: 6,
                        decoration: const InputDecoration(labelText: 'Code de vérification'),
                        validator: (value) => value == null || value.length != 6 ? 'Saisissez les six chiffres' : null,
                      ),
                    const SizedBox(height: 18),
                    FilledButton(
                      onPressed: _busy ? null : _submit,
                      child: Text(_busy ? 'Veuillez patienter…' : _awaitingCode ? 'Vérifier' : _isSignUp ? 'Créer mon compte' : 'Se connecter'),
                    ),
                    if (!_isSignUp && !_awaitingCode)
                      TextButton(
                        onPressed: _busy ? null : _forgotPassword,
                        child: const Text('Mot de passe oublié ?'),
                      ),
                    if (!_awaitingCode)
                      TextButton(
                        onPressed: () => setState(() => _isSignUp = !_isSignUp),
                        child: Text(_isSignUp ? 'J’ai déjà un compte' : 'Créer un compte'),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
