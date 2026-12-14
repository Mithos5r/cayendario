import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:ui_theme/ui_theme.dart';

import '../providers/calendar_provider.dart';

class CalendarScreen extends ConsumerStatefulWidget {
  const CalendarScreen({super.key});

  @override
  ConsumerState<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends ConsumerState<CalendarScreen> {
  late DateTime _currentMonth;
  late DateTime _selectedDay;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _currentMonth = DateTime(now.year, now.month);
    _selectedDay = DateTime(now.year, now.month, now.day);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final monthKey = _currentMonth.millisecondsSinceEpoch;
    final eventsAsync = ref.watch(calendarEventsProvider(monthKey));

    final selectedEvents = eventsAsync.asData?.value.events
            .where((e) => _eventCoversDate(e, _selectedDay))
            .toList() ??
        [];

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _buildMonthNavigator(),
            const SizedBox(height: 8),
            _buildCalendarGrid(theme, colors, eventsAsync),
            const SizedBox(height: 24),
            _buildSelectedDayEvents(theme, colors, selectedEvents),
          ],
        ),
      ),
    );
  }

  Widget _buildMonthNavigator() {
    final now = DateTime.now();
    final canGoBackYear = now.year - _currentMonth.year < 3;
    final canGoForward = _currentMonth.year - now.year < 3;
    final theme = Theme.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (canGoBackYear)
              IconButton(
                icon: const Icon(Icons.keyboard_double_arrow_left),
                onPressed: () => setState(() {
                  _currentMonth = DateTime(_currentMonth.year - 1, _currentMonth.month);
                }),
              ),
            IconButton(
              icon: const Icon(Icons.chevron_left),
              onPressed: () {
                setState(() {
                  _currentMonth =
                      DateTime(_currentMonth.year, _currentMonth.month - 1);
                });
              },
            ),
          ],
        ),
        Text(
          DateFormat('MMMM yyyy').format(_currentMonth),
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.chevron_right),
              onPressed: () {
                setState(() {
                  _currentMonth =
                      DateTime(_currentMonth.year, _currentMonth.month + 1);
                });
              },
            ),
            if (canGoForward)
              IconButton(
                icon: const Icon(Icons.keyboard_double_arrow_right),
                onPressed: () => setState(() {
                  _currentMonth = DateTime(_currentMonth.year + 1, _currentMonth.month);
                }),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildCalendarGrid(
    ThemeData theme,
    ColorScheme colors,
    AsyncValue<EventList> eventsAsync,
  ) {
    final eventColorMap = _buildEventColorMap(
      eventsAsync.asData?.value.events ?? [],
      colors.primary,
    );

    final firstDay = DateTime(_currentMonth.year, _currentMonth.month);
    final lastDay = DateTime(_currentMonth.year, _currentMonth.month + 1, 0);
    final firstWeekday = firstDay.weekday % 7;
    final totalDays = lastDay.day;

    return Column(
      children: [
        Row(
          children: List.generate(7, (i) {
            return Expanded(
              child: Center(
                child: Text(
                  _weekdayAbbr(i),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colors.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 4),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            childAspectRatio: 1.1,
          ),
          itemCount: firstWeekday + totalDays,
          itemBuilder: (_, index) {
            if (index < firstWeekday) return const SizedBox.shrink();
            final day = index - firstWeekday + 1;
            final date =
                DateTime(_currentMonth.year, _currentMonth.month, day);
            final isSelected = date == _selectedDay;
            final eventInfo = eventColorMap[date];

            return GestureDetector(
              onTap: () {
                setState(() => _selectedDay = date);

                final dayEvents = eventsAsync.asData?.value.events
                    .where((e) => _eventCoversDate(e, date))
                    .toList() ??
                    [];

                if (!context.mounted) return;

                final now = DateTime.now();
                final normalizedDate = DateTime(date.year, date.month, date.day);
                final normalizedToday = DateTime(now.year, now.month, now.day);
                if (!normalizedDate.isBefore(normalizedToday) && dayEvents.isEmpty) {
                  showDialog(
                    context: context,
                    builder: (dialogContext) => AlertDialog(
                      title: Text(DateFormat('EEEE, d \'de\' MMMM').format(date)),
                      content: const Text('No hay eventos este día'),
                      actions: [
                        TextButton(
                          onPressed: () {
                            Navigator.of(dialogContext).pop();
                            final dateStr = '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
                            context.push('/event/add?date=$dateStr');
                          },
                          child: const Text('Crear evento'),
                        ),
                      ],
                    ),
                  );
                }
              },
              child: Container(
                margin: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  color: isSelected ? colors.primary : null,
                  shape: BoxShape.circle,
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Text(
                      '$day',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: isSelected
                            ? colors.onPrimary
                            : colors.onSurface,
                        fontWeight: isSelected ? FontWeight.w600 : null,
                      ),
                    ),
                    if (eventInfo != null && !isSelected)
                      Positioned(
                        bottom: 6,
                        child: _buildEventIndicator(eventInfo.colors, eventInfo.count),
                      ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildSelectedDayEvents(
    ThemeData theme,
    ColorScheme colors,
    List<Event> selectedEvents,
  ) {
    final normalizedNow = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              _dayHeader(_selectedDay),
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const Spacer(),
            if (!_selectedDay.isBefore(normalizedNow))
              TextButton(
                onPressed: () {
                  final dateStr = '${_selectedDay.year}-${_selectedDay.month.toString().padLeft(2, '0')}-${_selectedDay.day.toString().padLeft(2, '0')}';
                  context.push('/event/add?date=$dateStr');
                },
                child: const Text('Añadir evento'),
              ),
          ],
        ),
        const SizedBox(height: 8),
        if (selectedEvents.isEmpty)
          Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                children: [
                  Icon(Icons.event_available_rounded,
                      size: 40, color: colors.onSurfaceVariant),
                  const SizedBox(height: 8),
                  Text(
                    'No hay eventos este día',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          )
        else
          ...selectedEvents.map((event) => Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: event.color != null
                          ? Color(int.parse(event.color!, radix: 16))
                              .withValues(alpha: 0.15)
                          : colors.primaryContainer,
                      borderRadius: AppTheme.md,
                    ),
                    child: Icon(Icons.event,
                        color: event.color != null
                            ? Color(int.parse(event.color!, radix: 16))
                            : colors.onPrimaryContainer),
                  ),
                  title: Text(event.nombre,
                      style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600)),
                  subtitle: event.hora != null
                      ? Text(
                          '${event.hora!.hour.toString().padLeft(2, '0')}:${event.hora!.minute.toString().padLeft(2, '0')}')
                      : null,
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/event/${event.id}'),
                ),
              )),
      ],
    );
  }

  String _weekdayAbbr(int index) {
    final date = DateTime(2024, 1, 1 + index);
    return DateFormat('E').format(date).substring(0, 2).toUpperCase();
  }

  String _dayHeader(DateTime date) {
    final weekday = DateFormat('EEEE').format(date);
    final dayFormatted = DateFormat('d \'de\' MMMM').format(date);
    return '${weekday[0].toUpperCase()}${weekday.substring(1)}, $dayFormatted';
  }

  Map<DateTime, ({Set<Color> colors, int count})> _buildEventColorMap(
    List<Event> events,
    Color defaultColor,
  ) {
    final map = <DateTime, ({Set<Color> colors, int count})>{};
    for (final event in events) {
      final start = DateTime(event.fecha.year, event.fecha.month, event.fecha.day);
      final end = event.fechaFin != null
          ? DateTime(event.fechaFin!.year, event.fechaFin!.month, event.fechaFin!.day)
          : start;
      final color = event.color != null
          ? Color(int.parse(event.color!, radix: 16))
          : defaultColor;
      for (var d = DateTime(start.year, start.month, start.day);
          !d.isAfter(end);
          d = DateTime(d.year, d.month, d.day + 1)) {
        final existing = map[d];
        if (existing == null) {
          map[d] = (colors: {color}, count: 1);
        } else {
          map[d] = (colors: {...existing.colors, color}, count: existing.count + 1);
        }
      }
    }
    return map;
  }

  Widget _buildEventIndicator(Set<Color> distinctColors, int totalCount) {
    final colorList = distinctColors.toList();
    final displayColors = colorList.take(2).toList();
    final extraCount = totalCount - displayColors.length;

    if (extraCount <= 0 && displayColors.length == 1) {
      return Container(
        width: 5,
        height: 5,
        decoration: BoxDecoration(
          color: displayColors.first,
          shape: BoxShape.circle,
        ),
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (int i = 0; i < displayColors.length; i++)
          Padding(
            padding: EdgeInsets.only(
              right: i < displayColors.length - 1 || extraCount > 0 ? 2 : 0,
            ),
            child: Container(
              width: 4,
              height: 4,
              decoration: BoxDecoration(
                color: displayColors[i],
                shape: BoxShape.circle,
              ),
            ),
          ),
        if (extraCount > 0)
          Text(
            '+$extraCount',
            style: const TextStyle(fontSize: 7, fontWeight: FontWeight.w600, height: 1),
          ),
      ],
    );
  }

  bool _eventCoversDate(Event e, DateTime date) {
    final day = DateTime(date.year, date.month, date.day);
    final start = DateTime(e.fecha.year, e.fecha.month, e.fecha.day);
    final end = e.fechaFin != null
        ? DateTime(e.fechaFin!.year, e.fechaFin!.month, e.fechaFin!.day)
        : start;
    return !day.isBefore(start) && !day.isAfter(end);
  }
}
