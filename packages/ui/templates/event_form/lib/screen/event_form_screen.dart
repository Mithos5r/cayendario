import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:middleware/middleware.dart';
import 'package:ui_theme/ui_theme.dart';

import 'package:dashboard/dashboard.dart' hide getIt;
import 'package:calendar/calendar.dart' hide getIt;
import '../providers/event_form_provider.dart';

class EventFormScreen extends ConsumerStatefulWidget {
  const EventFormScreen({super.key, this.eventId, this.initialDate});

  final String? eventId;
  final DateTime? initialDate;

  @override
  ConsumerState<EventFormScreen> createState() => _EventFormScreenState();
}

class _EventFormScreenState extends ConsumerState<EventFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nombreController = TextEditingController();
  final _descripcionController = TextEditingController();
  final _ubicacionController = TextEditingController();

  final Set<String> _selectedUserIds = {};
  final Set<String> _selectedGroupIds = {};
  // final Map<String, String> _userNames = {};
  final Map<String, String> _groupNames = {};

  DateTime _fecha = DateTime.now();
  TimeOfDay? _hora;
  bool _todoElDia = false;
  bool _showMasOpciones = false;
  bool _tieneFechaFin = false;
  DateTime? _fechaFin;
  String _originalCreadorId = '';
  Color _selectedColor = Colors.transparent;
  int _notificarAntes = 0;
  bool _isReadOnly = false;
  bool _isSaving = false;

  final List<int> _notifyOptions = [0, 15, 30, 60, 1440];
  final List<Color> _colorOptions = [
    Colors.transparent,
    const Color(0xff7e4a8a),
    const Color(0xff006398),
    const Color(0xff006a63),
    const Color(0xffba1a1a),
    const Color(0xffe65100),
    const Color(0xff1565c0),
  ];

  @override
  void initState() {
    super.initState();
    if (widget.eventId != null) {
      _loadEvent();
    } else if (widget.initialDate != null) {
      _fecha = widget.initialDate!;
    }
  }

  Future<void> _loadEvent() async {
    final event = await ref.read(eventDetailProvider(widget.eventId!).future);
    if (event != null && mounted) {
      setState(() {
        _nombreController.text = event.nombre;
        _descripcionController.text = event.descripcion ?? '';
        _fecha = event.fecha;
        _hora = event.hora != null
            ? TimeOfDay(hour: event.hora!.hour, minute: event.hora!.minute)
            : null;
        _todoElDia = event.todoElDia;
        _ubicacionController.text = event.ubicacion ?? '';
        _fechaFin = event.fechaFin;
        _tieneFechaFin = event.fechaFin != null;
        if (event.color != null) {
          try {
            _selectedColor = Color(int.parse(event.color!, radix: 16));
          } catch (_) {
            _selectedColor = Colors.transparent;
          }
        }
        _notificarAntes = event.notificarAntes;
        _originalCreadorId = event.creadorId;
        _selectedUserIds.addAll(event.invitedUserIds);
        _selectedGroupIds.addAll(event.invitedGroupIds);
      });
    }
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _descripcionController.dispose();
    _ubicacionController.dispose();
    super.dispose();
  }

  bool get _isEditing => widget.eventId != null;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Editar evento' : 'Crear evento'),
        actions: [
          if (_isEditing && !_isReadOnly)
            TextButton(
              onPressed: _confirmDelete,
              child: Text('Borrar',
                  style: TextStyle(color: colors.error)),
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _buildField(
              label: 'Nombre del evento',
              required: true,
              child: TextFormField(
                controller: _nombreController,
                readOnly: _isReadOnly,
                decoration: const InputDecoration(hintText: 'Ej: Cumpleaños'),
                validator: (v) => (v == null || v.isEmpty) ? 'Requerido' : null,
              ),
            ),
            const SizedBox(height: 16),
            _buildField(
              label: 'Fecha',
              required: true,
              child: InkWell(
                onTap: _isReadOnly ? null : () => _pickDate(context),
                child: InputDecorator(
                  decoration: const InputDecoration(
                    suffixIcon: Icon(Icons.calendar_today),
                  ),
                  child: Text('${_fecha.day}/${_fecha.month}/${_fecha.year}'),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildField(
                    label: 'Hora',
                    child: InkWell(
                      onTap: (_isReadOnly || _todoElDia)
                          ? null
                          : () => _pickTime(context),
                      child: InputDecorator(
                        decoration: const InputDecoration(
                          suffixIcon: Icon(Icons.access_time),
                        ),
                        child: Text(
                          _todoElDia
                              ? 'Todo el día'
                              : _hora != null
                              ? '${_hora!.hour.toString().padLeft(2, '0')}:${_hora!.minute.toString().padLeft(2, '0')}'
                              : 'Seleccionar',
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Todo el día'),
                    Switch(
                      value: _todoElDia,
                      onChanged: _isReadOnly
                          ? null
                          : (v) => setState(() {
                              _todoElDia = v;
                              if (v) _hora = null;
                            }),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildField(
              label: 'Invitar grupos',
              child: _buildUserGroupSelector(
                hint: 'Seleccionar grupos...',
                selectedIds: _selectedGroupIds,
                names: _groupNames,
                onTap: () => _showGroupPicker(context),
                onDeleted: (id) => setState(() => _selectedGroupIds.remove(id)),
              ),
            ),
            const SizedBox(height: 8),
            InkWell(
              onTap: () => setState(() => _showMasOpciones = !_showMasOpciones),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  children: [
                    Icon(
                      _showMasOpciones ? Icons.expand_less : Icons.expand_more,
                      color: colors.primary,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Más opciones',
                      style: TextStyle(
                        color: colors.primary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (_showMasOpciones) ...[
              const SizedBox(height: 8),
              _buildField(
                label: 'Descripción',
                child: TextFormField(
                  controller: _descripcionController,
                  readOnly: _isReadOnly,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    hintText: 'Añadir descripción...',
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _buildField(
                      label: 'Fecha fin',
                      child: InkWell(
                        onTap: (_isReadOnly || !_tieneFechaFin)
                            ? null
                            : () => _pickEndDate(context),
                        child: InputDecorator(
                          decoration: const InputDecoration(
                            suffixIcon: Icon(Icons.calendar_today),
                          ),
                          child: Text(
                            _fechaFin != null
                                ? '${_fechaFin!.day}/${_fechaFin!.month}/${_fechaFin!.year}'
                                : 'Seleccionar',
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('¿Tiene fecha fin?'),
                      Switch(
                        value: _tieneFechaFin,
                        onChanged: _isReadOnly
                            ? null
                            : (v) => setState(() {
                                _tieneFechaFin = v;
                                if (!v) _fechaFin = null;
                              }),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _buildField(
                label: 'Ubicación',
                child: TextFormField(
                  controller: _ubicacionController,
                  readOnly: _isReadOnly,
                  decoration: const InputDecoration(
                    hintText: 'Ej: Parque Central',
                    prefixIcon: Icon(Icons.location_on_outlined),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              _buildField(
                label: 'Color',
                child: Wrap(
                  spacing: 8,
                  children: _colorOptions.map((c) {
                    final isSelected = _selectedColor.toARGB32() == c.toARGB32();
                    if (c == Colors.transparent) {
                      return GestureDetector(
                        onTap: _isReadOnly
                            ? null
                            : () => setState(() => _selectedColor = c),
                        child: Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: colors.surfaceContainerHighest,
                            shape: BoxShape.circle,
                            border: isSelected
                                ? Border.all(color: colors.primary, width: 3)
                                : null,
                          ),
                          child: Icon(
                            Icons.close,
                            size: 16,
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      );
                    }
                    return GestureDetector(
                      onTap: _isReadOnly
                          ? null
                          : () => setState(() => _selectedColor = c),
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: c,
                          shape: BoxShape.circle,
                          border: isSelected
                              ? Border.all(color: colors.primary, width: 3)
                              : null,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 16),
              _buildField(
                label: 'Notificar antes',
                child: DropdownButtonFormField<int>(
                  initialValue: _notificarAntes,
                  decoration: const InputDecoration(),
                  items: _notifyOptions.map((minutes) {
                    String label;
                    if (minutes == 0)
                      label = 'Sin notificación';
                    else if (minutes == 1440)
                      label = '1 día antes';
                    else
                      label = '$minutes min antes';
                    return DropdownMenuItem(value: minutes, child: Text(label));
                  }).toList(),
                  onChanged: _isReadOnly
                      ? null
                      : (v) {
                          if (v != null) setState(() => _notificarAntes = v);
                        },
                ),
              ),
            ],
            if (!_isReadOnly) ...[
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _saveEvent,
                  child: Text(_isEditing ? 'Guardar cambios' : 'Crear evento'),
                ),
              ),
            ],
            if (widget.eventId != null && _isReadOnly && !_isSaving) ...[
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: FilledButton(
                      onPressed: () => _respondInvitation(true),
                      child: const Text('Aceptar'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => _respondInvitation(false),
                      child: const Text('Rechazar'),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildField({
    required String label,
    required Widget child,
    bool required = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              label,
              style: Theme.of(
                context,
              ).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w500),
            ),
            if (required)
              Text(
                ' *',
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
          ],
        ),
        const SizedBox(height: 6),
        child,
      ],
    );
  }

  Future<void> _pickDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _fecha,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365 * 3)),
    );
    if (picked != null) setState(() => _fecha = picked);
  }

  Future<void> _pickEndDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _fechaFin ?? _fecha,
      firstDate: _fecha,
      lastDate: DateTime.now().add(const Duration(days: 365 * 3)),
    );
    if (picked != null) setState(() => _fechaFin = picked);
  }

  Future<void> _pickTime(BuildContext context) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _hora ?? const TimeOfDay(hour: 12, minute: 0),
    );
    if (picked != null) setState(() => _hora = picked);
  }

  Future<void> _saveEvent() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _isSaving = true);
    if (widget.eventId == null) {
      final useCase = getIt<CreateEventUseCase>();
      final result = await useCase.execute(
        CreateEventParams(
          nombre: _nombreController.text.trim(),
          fecha: _fecha,
          hora: _todoElDia
              ? null
              : DateTime(
                  _fecha.year,
                  _fecha.month,
                  _fecha.day,
                  _hora?.hour ?? 12,
                  _hora?.minute ?? 0,
                ),
          descripcion: _descripcionController.text.trim().isEmpty
              ? null
              : _descripcionController.text.trim(),
          ubicacion: _ubicacionController.text.trim().isEmpty
              ? null
              : _ubicacionController.text.trim(),
          color: _selectedColor == Colors.transparent
              ? null
              : _selectedColor.toARGB32().toRadixString(16),
          fechaFin: _tieneFechaFin ? _fechaFin : null,
          todoElDia: _todoElDia,
          notificarAntes: _notificarAntes,
          invitedUserIds: _selectedUserIds.toList(),
          invitedGroupIds: _selectedGroupIds.toList(),
        ),
      );
      bool created = false;
      result.fold(
        (failure) {
          String message = 'Error al crear evento';
          if (failure is PastEventTimeFailure) {
            message = 'No puedes crear un evento a una hora que ya pasó';
          }
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(message)),
            );
          }
        },
        (event) async {
          created = true;
          try {
            final scheduler = getIt<ReminderScheduler>();
            await scheduler.scheduleForEvent(event);
          } catch (_) {}
          ref.invalidate(upcomingEventsProvider);
          ref.invalidate(monthEventsProvider);
          ref.invalidate(calendarEventsProvider);
        },
      );
      setState(() => _isSaving = false);
      if (created && mounted) context.go('/dashboard');
    } else {
      final useCase = getIt<UpdateEventUseCase>();
      final updateResult = await useCase.execute(
        UpdateEventParams(
          event: Event(
            id: widget.eventId!,
            nombre: _nombreController.text.trim(),
            fecha: _fecha,
            hora: _todoElDia
                ? null
                : DateTime(
                    _fecha.year,
                    _fecha.month,
                    _fecha.day,
                    _hora?.hour ?? 12,
                    _hora?.minute ?? 0,
                  ),
            creadorId: _originalCreadorId,
            descripcion: _descripcionController.text.trim().isEmpty
                ? null
                : _descripcionController.text.trim(),
            ubicacion: _ubicacionController.text.trim().isEmpty
                ? null
                : _ubicacionController.text.trim(),
            color: _selectedColor == Colors.transparent
                ? null
                : _selectedColor.toARGB32().toRadixString(16),
            fechaFin: _tieneFechaFin ? _fechaFin : null,
            todoElDia: _todoElDia,
            notificarAntes: _notificarAntes,
            invitedUserIds: _selectedUserIds.toList(),
            invitedGroupIds: _selectedGroupIds.toList(),
          ),
        ),
      );
      bool updated = false;
      updateResult.fold(
        (failure) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Error al guardar cambios')),
            );
          }
        },
        (_) {
          updated = true;
          ref.invalidate(upcomingEventsProvider);
          ref.invalidate(monthEventsProvider);
          ref.invalidate(calendarEventsProvider);
        },
      );
      setState(() => _isSaving = false);
      if (updated && mounted) context.go('/dashboard');
    }
  }

  Future<void> _confirmDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Borrar evento'),
        content:
            const Text('¿Estás seguro de que quieres borrar este evento?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text('Borrar',
                style: TextStyle(color: Theme.of(context).colorScheme.error)),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    final useCase = getIt<DeleteEventUseCase>();
    final result = await useCase.execute(
      DeleteEventParams(eventId: widget.eventId!),
    );
    result.fold(
      (failure) {
        String message = 'Error al borrar evento';
        if (failure is EventNotOwnedFailure) {
          message = 'No puedes borrar un evento que no te pertenece';
        }
        debugPrint('DeleteEventFailure type: ${failure.runtimeType}');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(message)),
          );
        }
      },
      (_) {
        ref.invalidate(upcomingEventsProvider);
        ref.invalidate(monthEventsProvider);
        ref.invalidate(calendarEventsProvider);
        if (mounted) context.go('/dashboard');
      },
    );
  }

  Future<void> _respondInvitation(bool accept) async {
    final useCase = getIt<AcceptEventInvitationUseCase>();
    await useCase.execute(
      AcceptEventInvitationParams(eventId: widget.eventId!, accept: accept),
    );
    ref.invalidate(upcomingEventsProvider);
    ref.invalidate(monthEventsProvider);
    ref.invalidate(calendarEventsProvider);
    if (mounted) context.go('/dashboard');
  }

  Widget _buildUserGroupSelector({
    required String hint,
    required Set<String> selectedIds,
    required Map<String, String> names,
    required VoidCallback onTap,
    required void Function(String) onDeleted,
  }) {
    final colors = Theme.of(context).colorScheme;
    return InkWell(
      onTap: _isReadOnly ? null : onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          border: Border.all(color: colors.outline),
          borderRadius: AppTheme.xsm,
        ),
        child: selectedIds.isEmpty
            ? Text(hint, style: TextStyle(color: colors.onSurfaceVariant))
            : Wrap(
                spacing: 8,
                runSpacing: 4,
                children: selectedIds.map((id) {
                  final label = names[id] ?? id;
                  return Chip(
                    label: Text(label, style: const TextStyle(fontSize: 13)),
                    deleteIcon: const Icon(Icons.close, size: 16),
                    onDeleted: _isReadOnly ? null : () => onDeleted(id),
                  );
                }).toList(),
              ),
      ),
    );
  }

  // void _showUserPicker(BuildContext context) {
  //   final searchController = TextEditingController();
  //   showModalBottomSheet(
  //     context: context,
  //     isScrollControlled: true,
  //     builder: (sheetContext) => StatefulBuilder(
  //       builder: (ctx, setSheetState) => Padding(
  //         padding: EdgeInsets.only(
  //           bottom: MediaQuery.of(sheetContext).viewInsets.bottom,
  //           left: 16,
  //           right: 16,
  //           top: 16,
  //         ),
  //         child: Column(
  //           mainAxisSize: MainAxisSize.min,
  //           children: [
  //             Text('Invitar personas',
  //                 style: Theme.of(sheetContext).textTheme.titleMedium),
  //             const SizedBox(height: 8),
  //             TextField(
  //               controller: searchController,
  //               decoration: const InputDecoration(
  //                 hintText: 'Buscar por nombre...',
  //                 prefixIcon: Icon(Icons.search),
  //               ),
  //               onChanged: (_) => setSheetState(() {}),
  //             ),
  //             const SizedBox(height: 8),
  //             SizedBox(
  //               height: 300,
  //               child: Consumer(builder: (context, ref, _) {
  //                 final query = searchController.text.trim();
  //                 if (query.length < 2) {
  //                   return Center(
  //                     child: Text(
  //                       'Escribe al menos 2 caracteres',
  //                       style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
  //                     ),
  //                   );
  //                 }
  //                 final usersAsync = ref.watch(searchUsersProvider(query));
  //                 return usersAsync.when(
  //                   data: (users) {
  //                     if (users.isEmpty) {
  //                       return Center(
  //                         child: Text(
  //                           'Sin resultados',
  //                           style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
  //                         ),
  //                       );
  //                     }
  //                     return ListView.builder(
  //                       itemCount: users.length,
  //                       itemBuilder: (_, i) {
  //                         final user = users[i];
  //                         final isSelected = _selectedUserIds.contains(user.id);
  //                         return CheckboxListTile(
  //                           secondary: CircleAvatar(
  //                             radius: 16,
  //                             backgroundColor: Theme.of(context).colorScheme.primaryContainer,
  //                             backgroundImage: user.fotoUrl != null
  //                                 ? NetworkImage(user.fotoUrl!)
  //                                 : null,
  //                             child: user.fotoUrl != null
  //                                 ? null
  //                                 : Text(user.nombre.isNotEmpty
  //                                     ? user.nombre[0].toUpperCase()
  //                                     : '?'),
  //                           ),
  //                           title: Text(user.nombre),
  //                           subtitle: Text(user.email),
  //                           value: isSelected,
  //                           onChanged: (selected) {
  //                             setState(() {
  //                               if (selected == true) {
  //                                 _selectedUserIds.add(user.id);
  //                                 _userNames[user.id] = user.nombre;
  //                               } else {
  //                                 _selectedUserIds.remove(user.id);
  //                               }
  //                             });
  //                             setSheetState(() {});
  //                           },
  //                         );
  //                       },
  //                     );
  //                   },
  //                   loading: () => const Center(child: CircularProgressIndicator()),
  //                   error: (_, __) => const Center(child: Text('Error al cargar usuarios')),
  //                 );
  //               }),
  //             ),
  //             const Divider(),
  //             Text('${_selectedUserIds.length} seleccionados'),
  //             const SizedBox(height: 8),
  //             SizedBox(
  //               width: double.infinity,
  //               child: FilledButton(
  //                 onPressed: () => Navigator.of(sheetContext).pop(),
  //                 child: const Text('Listo'),
  //               ),
  //             ),
  //           ],
  //         ),
  //       ),
  //     ),
  //   );
  // }

  void _showGroupPicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          final groupsAsync = ref.watch(myGroupsForEventProvider);
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Invitar grupos',
                  style: Theme.of(sheetContext).textTheme.titleMedium,
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 300,
                  child: groupsAsync.when(
                    data: (groups) {
                      if (groups.groups.isEmpty) {
                        return Center(
                          child: Text(
                            'No tienes grupos',
                            style: TextStyle(
                              color: Theme.of(
                                context,
                              ).colorScheme.onSurfaceVariant,
                            ),
                          ),
                        );
                      }
                      return ListView.builder(
                        itemCount: groups.groups.length,
                        itemBuilder: (_, i) {
                          final group = groups.groups[i];
                          final isSelected = _selectedGroupIds.contains(
                            group.id,
                          );
                          return CheckboxListTile(
                            secondary: CircleAvatar(
                              radius: 16,
                              backgroundColor: Theme.of(
                                context,
                              ).colorScheme.primaryContainer,
                              child: Text(
                                group.nombre.isNotEmpty
                                    ? group.nombre[0].toUpperCase()
                                    : '?',
                              ),
                            ),
                            title: Text(group.nombre),
                            subtitle: Text(
                              '${group.memberIds.length} miembros',
                            ),
                            value: isSelected,
                            onChanged: (selected) {
                              setState(() {
                                if (selected == true) {
                                  _selectedGroupIds.add(group.id);
                                  _groupNames[group.id] = group.nombre;
                                } else {
                                  _selectedGroupIds.remove(group.id);
                                }
                              });
                              setSheetState(() {});
                            },
                          );
                        },
                      );
                    },
                    loading: () =>
                        const Center(child: CircularProgressIndicator()),
                    error: (_, __) =>
                        const Center(child: Text('Error al cargar grupos')),
                  ),
                ),
                const Divider(),
                Text('${_selectedGroupIds.length} seleccionados'),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () => Navigator.of(sheetContext).pop(),
                    child: const Text('Listo'),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
