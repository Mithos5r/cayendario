import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ui_theme/ui_theme.dart';

import '../providers/groups_provider.dart';

class GroupDetailScreen extends ConsumerStatefulWidget {
  const GroupDetailScreen({super.key, required this.groupId});

  final String groupId;

  @override
  ConsumerState<GroupDetailScreen> createState() => _GroupDetailScreenState();
}

class _GroupDetailScreenState extends ConsumerState<GroupDetailScreen> {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final groupAsync = ref.watch(groupDetailProvider(widget.groupId));
    final currentUserAsync = ref.watch(currentUserProvider);
    final currentUserId = currentUserAsync.asData?.value?.id;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        actions: [
          if (groupAsync.asData?.value != null &&
              groupAsync.asData!.value!.adminId == currentUserId)
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              onPressed: () =>
                  _showEditGroupDialog(context, groupAsync.asData!.value!),
            ),
        ],
      ),
      body: groupAsync.when(
        data: (group) {
          if (group == null) {
            return Center(
              child: Text('Grupo no encontrado',
                  style: TextStyle(color: colors.error)),
            );
          }
          final groupColor = group.color != null
              ? Color(int.parse(group.color!, radix: 16))
              : colors.secondaryContainer;

          return ListView(
            children: [
              Container(
                height: 200,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [groupColor, colors.surface],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
                child: Center(
                  child: CircleAvatar(
                    radius: 48,
                    backgroundColor: colors.surface.withValues(alpha: 0.3),
                    child: group.fotoUrl != null
                        ? ClipOval(
                            child: Image.network(group.fotoUrl!,
                                width: 96, height: 96, fit: BoxFit.cover),
                          )
                        : Text(
                            group.nombre.isNotEmpty
                                ? group.nombre[0].toUpperCase()
                                : '?',
                            style: theme.textTheme.headlineMedium
                                ?.copyWith(color: colors.onSurface),
                          ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(group.nombre,
                        style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w600)),
                    if (group.descripcion != null &&
                        group.descripcion!.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(group.descripcion!,
                          style: theme.textTheme.bodyMedium?.copyWith(
                              color: colors.onSurfaceVariant)),
                    ],
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: colors.surfaceContainerHighest,
                        borderRadius: AppTheme.md,
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.share_rounded,
                              color: colors.onSurfaceVariant, size: 20),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Código: ${group.codigoInvitacion}',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontFamily: 'monospace',
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.copy, size: 18),
                            onPressed: () {
                              Clipboard.setData(ClipboardData(
                                  text: group.codigoInvitacion));
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                    content: Text('Código copiado')),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text('Miembros',
                        style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    _buildMembersSection(group.memberIds, theme, colors),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.tonalIcon(
                        onPressed: () => _shareGroup(context, group),
                        icon: const Icon(Icons.share_rounded),
                        label: const Text('Invitar miembros'),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () => _confirmLeaveGroup(context),
                        icon: const Icon(Icons.exit_to_app),
                        label: const Text('Salir del grupo'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: colors.error,
                          side: BorderSide(color: colors.error),
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => Center(
          child: Text('Error al cargar el grupo',
              style: TextStyle(color: colors.error)),
        ),
      ),
    );
  }

  void _shareGroup(BuildContext context, Group group) async {
    final useCase = getIt<InviteToGroupUseCase>();
    await useCase.execute(
      InviteToGroupParams(groupId: group.id),
    );
  }

  void _showEditGroupDialog(BuildContext context, Group group) {
    final nameController = TextEditingController(text: group.nombre);
    final descController = TextEditingController(text: group.descripcion ?? '');
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Editar grupo'),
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
              final useCase = getIt<UpdateGroupUseCase>();
              final result = await useCase.execute(
                UpdateGroupParams(
                  groupId: group.id,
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
                (_) => ref.refresh(groupDetailProvider(widget.groupId).future),
              );
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }

  void _confirmLeaveGroup(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Salir del grupo'),
        content: const Text('¿Estás seguro de que quieres salir del grupo?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () async {
              final useCase = getIt<LeaveGroupUseCase>();
              await useCase.execute(
                LeaveGroupParams(groupId: widget.groupId),
              );
              if (dialogContext.mounted) Navigator.of(dialogContext).pop();
              if (context.mounted) context.go('/groups');
            },
            child: const Text('Salir'),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(dialogContext).colorScheme.error,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMembersSection(
    List<String> memberIds,
    ThemeData theme,
    ColorScheme colors,
  ) {
    final membersAsync = ref.watch(groupMembersProvider(memberIds));
    return membersAsync.when(
      data: (membersMap) => Wrap(
        spacing: 16,
        runSpacing: 12,
        children: memberIds.map((memberId) {
          final user = membersMap[memberId];
          final name = user?.nombre ?? user?.email ?? 'Usuario';
          final initial = name.isNotEmpty ? name[0].toUpperCase() : '?';
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: colors.primaryContainer,
                backgroundImage: user?.fotoUrl != null
                    ? NetworkImage(user!.fotoUrl!)
                    : null,
                child: user?.fotoUrl != null
                    ? null
                    : Text(initial,
                        style: TextStyle(color: colors.onPrimaryContainer)),
              ),
              const SizedBox(height: 4),
              SizedBox(
                width: 60,
                child: Text(
                  name,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall,
                ),
              ),
            ],
          );
        }).toList(),
      ),
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, __) => const Text('Error al cargar miembros'),
    );
  }
}
