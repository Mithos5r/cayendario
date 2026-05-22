import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:middleware/middleware.dart';

import '../providers/groups_provider.dart';

class GroupDetailScreen extends ConsumerStatefulWidget {
  const GroupDetailScreen({super.key, required this.groupId});

  final String groupId;

  @override
  ConsumerState<GroupDetailScreen> createState() => _GroupDetailScreenState();
}

class _GroupDetailScreenState extends ConsumerState<GroupDetailScreen> {
  final _inviteEmailController = TextEditingController();

  @override
  void dispose() {
    _inviteEmailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final groupAsync = ref.watch(groupDetailProvider(widget.groupId));

    return Scaffold(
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
              Stack(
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
                  Positioned(
                    top: 48,
                    left: 8,
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back),
                      onPressed: () => context.pop(),
                    ),
                  ),
                ],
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
                        borderRadius: BorderRadius.circular(12),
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
                    Wrap(
                      spacing: 16,
                      runSpacing: 12,
                      children: group.memberIds.map((memberId) {
                        return Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CircleAvatar(
                              radius: 20,
                              backgroundColor: colors.primaryContainer,
                              child: Text(
                                memberId.isNotEmpty
                                    ? memberId[0].toUpperCase()
                                    : '?',
                                style: TextStyle(
                                    color: colors.onPrimaryContainer),
                              ),
                            ),
                            const SizedBox(height: 4),
                            SizedBox(
                              width: 50,
                              child: Text(
                                memberId.length > 6
                                    ? '${memberId.substring(0, 6)}...'
                                    : memberId,
                                textAlign: TextAlign.center,
                                style: theme.textTheme.labelSmall?.copyWith(
                                    color: colors.onSurfaceVariant),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.tonalIcon(
                        onPressed: () => _showInviteBottomSheet(context),
                        icon: const Icon(Icons.person_add),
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

  void _showInviteBottomSheet(BuildContext context) {
    _inviteEmailController.clear();
    showModalBottomSheet(
      context: context,
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(sheetContext).viewInsets.bottom,
          left: 16,
          right: 16,
          top: 16,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Invitar por email',
                style: Theme.of(sheetContext).textTheme.titleMedium),
            const SizedBox(height: 16),
            TextField(
              controller: _inviteEmailController,
              decoration: const InputDecoration(
                labelText: 'Email del usuario',
                hintText: 'usuario@email.com',
              ),
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () async {
                  final email = _inviteEmailController.text.trim();
                  if (email.isEmpty) return;
                  final useCase = getIt<InviteToGroupMiddleware>();
                  await useCase.execute(
                    InviteToGroupParams(
                      groupId: widget.groupId,
                      userEmail: email,
                    ),
                  );
                  if (sheetContext.mounted) Navigator.of(sheetContext).pop();
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Invitación enviada')),
                    );
                  }
                },
                child: const Text('Enviar invitación'),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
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
              final useCase = getIt<LeaveGroupMiddleware>();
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
}
