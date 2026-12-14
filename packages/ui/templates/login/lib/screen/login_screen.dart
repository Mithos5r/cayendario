import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ui_theme/ui_theme.dart';

import '../providers/auth_provider.dart';
import '../widgets/auth_text_field.dart';
import '../widgets/google_sign_in_button.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  bool _showEmailForm = false;
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  final _emailFocusNode = FocusNode();
  final _passwordFocusNode = FocusNode();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _emailFocusNode.dispose();
    _passwordFocusNode.dispose();
    super.dispose();
  }

  void _submitEmailForm() {
    if (_formKey.currentState?.validate() ?? false) {
      ref.read(authNotifierProvider.notifier).login(
        _emailController.text.trim(),
        _passwordController.text,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final authState = ref.watch(authNotifierProvider);

    ref.listen<AuthState>(authNotifierProvider, (prev, next) {
      if (next.error != null && prev?.error != next.error) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.error!),
            backgroundColor: colors.error,
          ),
        );
        ref.read(authNotifierProvider.notifier).clearError();
      }
      if (next.status == AuthStatus.authenticated && prev?.status != AuthStatus.authenticated) {
        context.go('/dashboard');
      }
    });

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: _showEmailForm
                  ? _buildEmailForm(colors, authState)
                  : _buildWelcome(colors, authState),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildWelcome(ColorScheme colors, AuthState authState) {
    return Column(
      key: const ValueKey('welcome'),
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 120,
          height: 120,
          decoration: BoxDecoration(
            color: colors.primaryContainer,
            borderRadius: AppTheme.xl,
          ),
          child: Icon(
            Icons.calendar_month_rounded,
            size: 60,
            color: colors.onPrimaryContainer,
          ),
        ),
        const SizedBox(height: 32),
        Text(
          'Cayendario',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                color: colors.onSurface,
              ),
        ),
        const SizedBox(height: 12),
        Text(
          'Comparte eventos con tus amigos',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: colors.onSurfaceVariant,
              ),
        ),
        const SizedBox(height: 48),
        GoogleSignInButton(
          isLoading: authState.isLoading,
          onPressed: () async {
            await ref.read(authNotifierProvider.notifier).loginWithGoogle();
          },
        ),
        const SizedBox(height: 16),
        TextButton(
          onPressed: () => setState(() => _showEmailForm = true),
          child: Text(
            'O usa email y contraseña',
            style: TextStyle(color: colors.primary),
          ),
        ),
        const SizedBox(height: 48),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '¿No tienes cuenta? ',
              style: TextStyle(color: colors.onSurfaceVariant),
            ),
            TextButton(
              onPressed: () => context.go('/create-account'),
              child: Text(
                'Regístrate',
                style: TextStyle(
                  color: colors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        TextButton(
          onPressed: () => context.go('/forgot-password'),
          child: Text(
            '¿Olvidaste tu contraseña?',
            style: TextStyle(color: colors.onSurfaceVariant),
          ),
        ),
      ],
    );
  }

  Widget _buildEmailForm(ColorScheme colors, AuthState authState) {
    return Form(
      key: _formKey,
      child: AutofillGroup(
        child: Column(
          key: const ValueKey('email_form'),
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: colors.primaryContainer,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(
                Icons.mail_outline_rounded,
                size: 40,
                color: colors.onPrimaryContainer,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Iniciar sesión',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: colors.onSurface,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'Ingresa tu email y contraseña',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: 32),
            AuthTextField(
              controller: _emailController,
              label: 'Email',
              hintText: 'tu@email.com',
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              prefixIcon: Icons.email_outlined,
              autofillHints: const [AutofillHints.email],
              focusNode: _emailFocusNode,
              onFieldSubmitted: (_) => _passwordFocusNode.requestFocus(),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Ingresa tu email';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            AuthTextField(
              controller: _passwordController,
              label: 'Contraseña',
              hintText: '••••••••',
              obscureText: true,
              textInputAction: TextInputAction.done,
              prefixIcon: Icons.lock_outlined,
              autofillHints: const [AutofillHints.password],
              focusNode: _passwordFocusNode,
              onFieldSubmitted: (_) => _submitEmailForm(),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Ingresa tu contraseña';
                }
                return null;
              },
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: authState.isLoading
                    ? null
                    : _submitEmailForm,
                child: authState.isLoading
                    ? SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: colors.onPrimary,
                        ),
                      )
                    : const Text('Iniciar sesión'),
              ),
            ),
            const SizedBox(height: 16),
            TextButton(
              onPressed: () => setState(() => _showEmailForm = false),
              child: Text(
                'Volver',
                style: TextStyle(color: colors.onSurfaceVariant),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
