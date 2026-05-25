import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/dashboard_provider.dart';
import '../widgets/group_avatar.dart';
import '../widgets/mini_calendar.dart';
import '../widgets/upcoming_event_card.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final upcomingAsync = ref.watch(upcomingEventsProvider);
    final groupsAsync = ref.watch(myGroupsProvider);

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(upcomingEventsProvider.future).then(
              (_) => ref.refresh(myGroupsProvider.future),
            ),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
            children: [
              _buildUpcomingEventsSection(context, theme, colors, upcomingAsync),
              const SizedBox(height: 24),
              _buildGroupsSection(context, theme, colors, groupsAsync),
              const SizedBox(height: 24),
              _buildMiniCalendarSection(context, theme, colors),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/event/add'),
        tooltip: 'Crear evento',
        heroTag: 'dashboard_fab',
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildUpcomingEventsSection(
    BuildContext context,
    ThemeData theme,
    ColorScheme colors,
    AsyncValue<EventList> upcomingAsync,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Próximos eventos',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            TextButton(
              onPressed: () => context.go('/calendar'),
              child: const Text('Ver todo'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        upcomingAsync.when(
          data: (eventList) {
            if (eventList.events.isEmpty) {
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Center(
                    child: Column(
                      children: [
                        Icon(
                          Icons.event_busy_rounded,
                          size: 40,
                          color: colors.onSurfaceVariant,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'No tienes eventos próximos',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }
            return Column(
              children: eventList.events.take(5).map((event) {
                return UpcomingEventCard(
                  nombre: event.nombre,
                  fecha: event.fecha,
                  hora: event.hora,
                  color: event.color,
                  onTap: () => context.push('/event/${event.id}'),
                );
              }).toList(),
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, __) => Center(
            child: Text(
              'Error al cargar eventos',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.error,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildGroupsSection(
    BuildContext context,
    ThemeData theme,
    ColorScheme colors,
    AsyncValue<GroupList> groupsAsync,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Tus grupos',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        groupsAsync.when(
          data: (groupList) {
            if (groupList.groups.isEmpty) {
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Center(
                    child: Column(
                      children: [
                        Icon(
                          Icons.group_add_rounded,
                          size: 40,
                          color: colors.onSurfaceVariant,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Todavía no tienes grupos',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 8),
                        FilledButton.tonal(
                          onPressed: () => context.go('/groups'),
                          child: const Text('Descubrir grupos'),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }
            return SizedBox(
              height: 90,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: groupList.groups.length,
                separatorBuilder: (_, __) => const SizedBox(width: 16),
                itemBuilder: (_, index) {
                  final group = groupList.groups[index];
                  return GroupAvatar(
                    nombre: group.nombre,
                    fotoUrl: group.fotoUrl,
                    color: group.color,
                    onTap: () => context.push('/group/${group.id}'),
                  );
                },
              ),
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, __) => Center(
            child: Text(
              'Error al cargar grupos',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.error,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMiniCalendarSection(
    BuildContext context,
    ThemeData theme,
    ColorScheme colors,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Calendario',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Consumer(
              builder: (context, ref, _) {
                final eventsAsync = ref.watch(upcomingEventsProvider);
                final eventDates = eventsAsync.asData?.value.events
                        .map((e) => DateTime(e.fecha.year, e.fecha.month, e.fecha.day))
                        .toSet() ??
                    <DateTime>{};
                return MiniCalendar(eventDates: eventDates);
              },
            ),
          ),
        ),
      ],
    );
  }
}
