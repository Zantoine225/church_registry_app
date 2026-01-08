import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtl = TextEditingController();
  final _passCtl = TextEditingController();
  bool _loading = false;
  bool _isSignUp = false; // Toggle entre connexion et inscription

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthService>(context, listen: false);
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Form(
                key: _formKey,
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Text('Church Registry', style: Theme.of(context).textTheme.headlineSmall),
                  const SizedBox(height: 8),
                  Text(
                    _isSignUp 
                      ? 'Créez votre compte pour commencer' 
                      : 'Bienvenue — connectez-vous pour continuer',
                    style: Theme.of(context).textTheme.bodySmall
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _emailCtl,
                    decoration: const InputDecoration(
                      labelText: 'Email',
                      prefixIcon: Icon(Icons.email)
                    ),
                    keyboardType: TextInputType.emailAddress,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'L\'email est requis';
                      }
                      final email = value.trim();
                      // Validation plus robuste de l'email
                      final emailRegex = RegExp(
                        r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$'
                      );
                      if (!emailRegex.hasMatch(email)) {
                        return 'Entrez un email valide';
                      }
                      // Vérifier que le domaine n'a pas de caractères invalides
                      if (email.contains('..') || email.startsWith('.') || email.endsWith('.')) {
                        return 'Format d\'email invalide';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _passCtl,
                    decoration: const InputDecoration(
                      labelText: 'Mot de passe',
                      prefixIcon: Icon(Icons.lock)
                    ),
                    obscureText: true,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Le mot de passe est requis';
                      }
                      if (value.length < 6) {
                        return 'Le mot de passe doit contenir au moins 6 caractères';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _loading
                        ? null
                        : () async {
                            // Valider le formulaire
                            if (!_formKey.currentState!.validate()) {
                              return;
                            }
                            
                            final email = _emailCtl.text.trim();
                            final password = _passCtl.text.trim();
                            
                            setState(() => _loading = true);
                            try {
                              if (_isSignUp) {
                                await auth.signUpWithEmail(email, password);
                                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Compte créé avec succès!')));
                              } else {
                                await auth.signInWithEmail(email, password);
                              }
                            } catch (e) {
                              debugPrint("Error during ${_isSignUp ? 'sign up' : 'sign in'}: $e");
                              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erreur: $e')));
                            }
                            setState(() => _loading = false);
                          },
                    child: SizedBox(
                      width: double.infinity, 
                      child: Center(child: Text(_isSignUp ? 'S\'inscrire' : 'Se connecter'))
                    ),
                  ),
                if (!_isSignUp) // Mot de passe oublié uniquement en mode connexion
                  TextButton(
                      onPressed: () async {
                        final email = _emailCtl.text.trim();
                        if (email.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Entrer votre email')));
                          return;
                        }
                        await auth.sendPasswordReset(email);
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Email de réinitialisation envoyé')));
                      },
                      child: const Text('Mot de passe oublié')),
                const SizedBox(height: 8),
                // Toggle entre connexion et inscription
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      _isSignUp ? 'Vous avez déjà un compte?' : 'Pas encore de compte?',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    TextButton(
                      onPressed: () {
                        setState(() {
                          _isSignUp = !_isSignUp;
                        });
                      },
                      child: Text(_isSignUp ? 'Se connecter' : 'S\'inscrire'),
                    ),
                  ],
                ),
                const Divider(),
                OutlinedButton(
                  onPressed: _loading
                      ? null
                      : () async {
                          setState(() => _loading = true);
                          try {
                            await auth.signInWithGoogle();
                          } catch (e) {
                            debugPrint("Error during sign in: $e");
                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erreur Google: $e')));
                          }
                          setState(() => _loading = false);
                        },
                  style: OutlinedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.black87,
                    side: const BorderSide(color: Colors.grey, width: 1),
                    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Image.network(
                        'https://lh3.googleusercontent.com/COxitqgJr1sJnIDe8-jiKhxDx1FrYbtRHKJ9z_hELisAlapwE9LUPh6fcXIfb5vwpbMl4xl9H9TRFPc5NOO8Sb3VSgIBrfRYvW6cUA',
                        height: 24,
                        width: 24,
                        errorBuilder: (context, error, stackTrace) {
                          return const Icon(Icons.login, size: 24);
                        },
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Text(
                          'Continuer avec Google',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                )
                ]),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
