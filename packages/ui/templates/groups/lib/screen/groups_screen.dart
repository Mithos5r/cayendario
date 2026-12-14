import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ui_theme/ui_theme.dart';

import '../providers/groups_provider.dart';

class GroupsScreen extends ConsumerStatefulWidget {
  const GroupsScreen({super.key});

  @override
  ConsumerState<GroupsScreen> createState() => _GroupsScreenState();
}

class _GroupsScreenState extends ConsumerState<GroupsScreen>
    with SingleTickerProviderStateMixin {
  bool _fabExpanded = false;
  late AnimationController _animController;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  void _toggleFab() {
    setState(() {
      _fabExpanded = !_fabExpanded;
      if (_fabExpanded) {
        _animController.forward();
      } else {
        _animController.reverse();
      }
    });
  }

  void _closeFab() {
    if (_fabExpanded) {
      setState(() {
        _fabExpanded = false;
        _animController.reverse();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final groupsAsync = ref.watch(myGroupsProvider);

    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            groupsAsync.when(
        data: (groupList) {
          if (groupList.groups.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.group_rounded,
                      size: 64, color: colors.onSurfaceVariant),
                  const SizedBox(height: 16),
                  Text(
                    'Todavía no tienes grupos',
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: () {
                      _showCreateGroupDialog(context, ref);
                    },
                    icon: const Icon(Icons.add),
                    label: const Text('Crear grupo'),
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            );
          }
          return GestureDetector(
            onTap: _closeFab,
            child: RefreshIndicator(
              onRefresh: () => ref.refresh(myGroupsProvider.future),
              child: GridView.builder(
                padding: const EdgeInsets.all(16),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 0.85,
                ),
                itemCount: groupList.groups.length + 1,
                itemBuilder: (_, index) {
                  if (index == groupList.groups.length) {
                    return _buildAddGroupCard(colors, theme);
                  }
                  final group = groupList.groups[index];
                  final groupColor = group.color != null
                      ? Color(int.parse(group.color!, radix: 16))
                      : colors.secondaryContainer;
                  return Card(
                    child: InkWell(
                      onTap: () => context.push('/group/${group.id}'),
                      borderRadius: AppTheme.lg,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CircleAvatar(
                              radius: 28,
                              backgroundColor: groupColor,
                              child: group.fotoUrl != null
                                  ? ClipOval(
                                      child: Image.network(
                                        group.fotoUrl!,
                                        width: 56,
                                        height: 56,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, __, ___) =>
                                            _initialText(group.nombre, colors),
                                      ),
                                    )
                                  : _initialText(group.nombre, colors),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              group.nombre,
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${group.memberIds.length} miembros',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => Center(
          child: Text('Error al cargar grupos',
              style: TextStyle(color: colors.error)),
        ),
        ),
            ],
          ),
        ),
        floatingActionButton: _buildExpandableFab(context, ref, colors),
    );
  }

  Widget _buildExpandableFab(
    BuildContext context,
    WidgetRef ref,
    ColorScheme colors,
  ) {
    return SizedBox(
      width: 56,
      height: 200,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          AnimatedOpacity(
            opacity: _fabExpanded ? 1.0 : 0.0,
            duration: const Duration(milliseconds: 200),
            child: IgnorePointer(
              ignoring: !_fabExpanded,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 16),
                  FloatingActionButton.small(
                    heroTag: 'join_group_fab',
                    backgroundColor: colors.secondaryContainer,
                    onPressed: () {
                      _closeFab();
                      _showJoinWithCodeDialog(context, ref);
                    },
                    tooltip: 'Unirse a grupo',
                    child: const Icon(Icons.vpn_key),
                  ),
                  const SizedBox(height: 12),
                  FloatingActionButton.small(
                    heroTag: 'create_group_fab',
                    backgroundColor: colors.primaryContainer,
                    onPressed: () {
                      _closeFab();
                      _showCreateGroupDialog(context, ref);
                    },
                    tooltip: 'Crear grupo',
                    child: const Icon(Icons.group_add),
                  ),
                  const SizedBox(height: 68),
                ],
              ),
            ),
          ),
          FloatingActionButton(
            heroTag: 'groups_fab',
            onPressed: _toggleFab,
            child: AnimatedRotation(
              turns: _fabExpanded ? 0.125 : 0,
              duration: const Duration(milliseconds: 300),
              child: const Icon(Icons.add),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAddGroupCard(ColorScheme colors, ThemeData theme) {
    return Card(
      child: InkWell(
        onTap: () => _showCreateGroupDialog(context, ref),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: colors.surfaceContainerHighest,
                child: Icon(Icons.add,
                    color: colors.onSurfaceVariant, size: 28),
              ),
              const SizedBox(height: 12),
              Text(
                'Crear grupo',
                textAlign: TextAlign.center,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _initialText(String nombre, ColorScheme colors) {
    return Text(
      nombre.isNotEmpty ? nombre[0].toUpperCase() : '?',
      style: TextStyle(
        color: colors.onSecondaryContainer,
        fontWeight: FontWeight.w600,
        fontSize: 20,
      ),
    );
  }

  void _showCreateGroupDialog(BuildContext context, WidgetRef ref) {
    final nameController = TextEditingController();
    final descController = TextEditingController();
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Crear grupo'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'Nombre del grupo'),
              textCapitalization: TextCapitalization.words,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: descController,
              decoration:
                  const InputDecoration(labelText: 'Descripción (opcional)'),
              maxLines: 2,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () async {
              if (nameController.text.trim().isEmpty) return;
              final useCase = getIt<CreateGroupUseCase>();
              final result = await useCase.execute(
                CreateGroupParams(
                  nombre: nameController.text.trim(),
                  descripcion: descController.text.trim().isEmpty
                      ? null
                      : descController.text.trim(),
                ),
              );
              if (dialogContext.mounted) Navigator.of(dialogContext).pop();
              result.fold(
                (failure) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(failure.message ?? 'Error')),
                    );
                  }
                },
                (_) => ref.refresh(myGroupsProvider.future),
              );
            },
            child: const Text('Crear'),
          ),
        ],
      ),
    );
  }

  void _showJoinWithCodeDialog(BuildContext context, WidgetRef ref) {
    final codeController = TextEditingController();
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Unirse a grupo'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Introduce el código de invitación del grupo.'),
            const SizedBox(height: 16),
            TextField(
              controller: codeController,
              decoration: const InputDecoration(
                labelText: 'Código',
                hintText: 'Ej: ABC12345',
              ),
              textCapitalization: TextCapitalization.characters,
              maxLength: 8,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () async {
              final code = codeController.text.trim().toUpperCase();
              if (code.isEmpty) return;
              final useCase = getIt<JoinGroupWithCodeUseCase>();
              final result = await useCase.execute(
                JoinGroupWithCodeParams(codigoInvitacion: code),
              );
              if (dialogContext.mounted) Navigator.of(dialogContext).pop();
              result.fold(
                (failure) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(failure.message ?? 'Error')),
                    );
                  }
                },
                (_) => ref.refresh(myGroupsProvider.future),
              );
            },
            child: const Text('Unirse'),
          ),
        ],
      ),
    );
  }
}
