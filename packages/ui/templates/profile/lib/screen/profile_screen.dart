import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:get_it/get_it.dart';
import 'package:login/login.dart';
import 'package:ui_theme/ui_theme.dart';

import '../providers/profile_provider.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final userAsync = ref.watch(currentUserProvider);

    return Scaffold(
      body: SafeArea(
        child: userAsync.when(
        data: (user) {
          final initial =
              user?.nombre.isNotEmpty == true ? user!.nombre[0].toUpperCase() : '?';

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const SizedBox(height: 24),
              Center(
                child: Stack(
                  children: [
                    CircleAvatar(
                      radius: 48,
                      backgroundColor: colors.primaryContainer,
                      child: user?.fotoUrl != null
                          ? ClipOval(
                              child: Image.network(
                                user!.fotoUrl!,
                                width: 96,
                                height: 96,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => Text(
                                  initial,
                                  style: theme.textTheme.headlineMedium
                                      ?.copyWith(
                                    color: colors.onPrimaryContainer,
                                  ),
                                ),
                              ),
                            )
                          : Text(
                              initial,
                              style: theme.textTheme.headlineMedium?.copyWith(
                                color: colors.onPrimaryContainer,
                              ),
                            ),
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: colors.primary,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.camera_alt,
                          size: 18,
                          color: colors.onPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Center(
                child: Text(
                  user?.nombre ?? 'Sin nombre',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Center(
                child: Text(
                  user?.email ?? '',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ),
              const SizedBox(height: 32),
              _buildMenuItem(
                context,
                icon: Icons.edit_outlined,
                title: 'Editar perfil',
                onTap: () => _showEditDialog(context, ref, user),
              ),
              const Divider(height: 1),
              _buildMenuItem(
                context,
                icon: Icons.palette_outlined,
                title: 'Tema',
                trailing: Text(
                  switch (ref.watch(themeModeProvider)) {
                    ThemeMode.light => 'Claro',
                    ThemeMode.dark => 'Oscuro',
                    _ => 'Seguir sistema',
                  },
                ),
                onTap: () => _showThemePicker(context, ref),
              ),
              const Divider(height: 1),
              _buildMenuItem(
                context,
                icon: Icons.info_outline,
                title: 'Acerca de',
                trailing: const Text('v1.0.0'),
                onTap: () => showAboutDialog(
                  context: context,
                  applicationName: 'Cayendario',
                  applicationVersion: '1.0.0',
                ),
              ),
              const Divider(height: 1),
              _buildMenuItem(
                context,
                icon: Icons.logout,
                title: 'Cerrar sesión',
                color: colors.error,
                onTap: () => _confirmLogout(context, ref),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.error_outline, size: 48, color: colors.error),
              const SizedBox(height: 16),
              Text('Error al cargar perfil',
                  style: TextStyle(color: colors.error)),
            ],
          ),
        ),
      ),
      ),
    );
  }

  Widget _buildMenuItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color? color,
    Widget? trailing,
  }) {
    final colors = Theme.of(context).colorScheme;
    return ListTile(
      leading: Icon(icon, color: color ?? colors.onSurface),
      title: Text(title,
          style: TextStyle(color: color ?? colors.onSurface)),
      trailing: trailing ??
          Icon(Icons.chevron_right, color: colors.onSurfaceVariant),
      onTap: onTap,
    );
  }

  void _showEditDialog(
      BuildContext context, WidgetRef ref, dynamic user) {
    final nameController = TextEditingController(text: user?.nombre ?? '');
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Editar perfil'),
        content: TextField(
          controller: nameController,
          decoration: const InputDecoration(labelText: 'Nombre'),
          textCapitalization: TextCapitalization.words,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () async {
              final nombre = nameController.text.trim();
              if (nombre.isEmpty) return;
              final useCase = GetIt.instance<UpdateProfileUseCase>();
              await useCase.execute(UpdateProfileParams(nombre: nombre));
              if (dialogContext.mounted) {
                Navigator.of(dialogContext).pop();
                ref.invalidate(currentUserProvider);
              }
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }

  void _showThemePicker(BuildContext context, WidgetRef ref) {
    final currentMode = ref.watch(themeModeProvider);
    showModalBottomSheet(
      context: context,
      builder: (sheetContext) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Tema',
                style: Theme.of(sheetContext).textTheme.titleMedium),
            const SizedBox(height: 16),
            _themeOption(sheetContext, ref, 'Claro', Icons.light_mode,
                ThemeMode.light, currentMode),
            _themeOption(sheetContext, ref, 'Oscuro', Icons.dark_mode,
                ThemeMode.dark, currentMode),
            _themeOption(sheetContext, ref, 'Seguir sistema',
                Icons.settings_brightness, ThemeMode.system, currentMode),
          ],
        ),
      ),
    );
  }

  Widget _themeOption(BuildContext sheetContext, WidgetRef ref, String label,
      IconData icon, ThemeMode mode, ThemeMode currentMode) {
    final colors = Theme.of(sheetContext).colorScheme;
    final isSelected = mode == currentMode;
    return ListTile(
      leading: Icon(icon),
      title: Text(label),
      trailing: Icon(Icons.check,
          color: isSelected ? colors.primary : Colors.transparent, size: 20),
      onTap: () {
        ref.read(themeModeProvider.notifier).setThemeMode(mode);
        Navigator.of(sheetContext).pop();
      },
    );
  }

  void _confirmLogout(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Cerrar sesión'),
        content: const Text('¿Estás seguro de que quieres cerrar sesión?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () async {
              if (dialogContext.mounted) Navigator.of(dialogContext).pop();
              if (context.mounted) {
                await ref.read(authNotifierProvider.notifier).logout();
              }
            },
            child: const Text('Cerrar sesión'),
          ),
        ],
      ),
    );
  }
}
