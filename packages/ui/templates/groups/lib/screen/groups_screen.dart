import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/groups_provider.dart';

class GroupsScreen extends ConsumerWidget {
  const GroupsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final groupsAsync = ref.watch(myGroupsProvider);

    return Scaffold(
      body: SafeArea(
        child: groupsAsync.when(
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
                    onPressed: () => _showCreateGroupDialog(context, ref),
                    icon: const Icon(Icons.add),
                    label: const Text('Crear grupo'),
                  ),
                ],
              ),
            );
          }
          return RefreshIndicator(
            onRefresh: () => ref.refresh(myGroupsProvider.future),
            child: GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.85,
              ),
              itemCount: groupList.groups.length,
              itemBuilder: (_, index) {
                final group = groupList.groups[index];
                final groupColor = group.color != null
                    ? Color(int.parse(group.color!, radix: 16))
                    : colors.secondaryContainer;
                return Card(
                  child: InkWell(
                    onTap: () => context.push('/group/${group.id}'),
                    borderRadius: BorderRadius.circular(16),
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
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => Center(
          child: Text('Error al cargar grupos',
              style: TextStyle(color: colors.error)),
        ),
      ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showCreateGroupDialog(context, ref),
        tooltip: 'Crear grupo',
        heroTag: 'groups_fab',
        child: const Icon(Icons.add),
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
}
