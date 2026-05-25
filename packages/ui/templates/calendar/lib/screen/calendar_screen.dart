import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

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
    _selectedDay = now;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final monthKey = _currentMonth.millisecondsSinceEpoch;
    final eventsAsync = ref.watch(calendarEventsProvider(monthKey));

    final selectedEvents = eventsAsync.asData?.value.events
            .where((e) =>
                e.fecha.year == _selectedDay.year &&
                e.fecha.month == _selectedDay.month &&
                e.fecha.day == _selectedDay.day)
            .toList() ??
        [];

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _buildMonthNavigator(theme, colors),
            const SizedBox(height: 8),
            _buildCalendarGrid(theme, colors, eventsAsync),
            const SizedBox(height: 24),
            _buildSelectedDayEvents(theme, colors, selectedEvents),
          ],
        ),
      ),
    );
  }

  Widget _buildMonthNavigator(ThemeData theme, ColorScheme colors) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        IconButton(
          icon: const Icon(Icons.chevron_left),
          onPressed: () {
            setState(() {
              _currentMonth =
                  DateTime(_currentMonth.year, _currentMonth.month - 1);
            });
          },
        ),
        Text(
          _monthYearStr(_currentMonth),
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        IconButton(
          icon: const Icon(Icons.chevron_right),
          onPressed: () {
            setState(() {
              _currentMonth =
                  DateTime(_currentMonth.year, _currentMonth.month + 1);
            });
          },
        ),
      ],
    );
  }

  Widget _buildCalendarGrid(
    ThemeData theme,
    ColorScheme colors,
    AsyncValue<EventList> eventsAsync,
  ) {
    final eventDates = eventsAsync.asData?.value.events
            .map((e) => DateTime(e.fecha.year, e.fecha.month, e.fecha.day))
            .toSet() ??
        <DateTime>{};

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
            final hasEvent = eventDates.contains(date);

            return GestureDetector(
              onTap: () => setState(() => _selectedDay = date),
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
                    if (hasEvent && !isSelected)
                      Positioned(
                        bottom: 6,
                        child: Container(
                          width: 5,
                          height: 5,
                          decoration: BoxDecoration(
                            color: colors.primary,
                            shape: BoxShape.circle,
                          ),
                        ),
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
    List<dynamic> selectedEvents,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _dayHeader(_selectedDay),
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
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
                      borderRadius: BorderRadius.circular(10),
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

  String _monthYearStr(DateTime date) {
    const months = [
      'Enero', 'Febrero', 'Marzo', 'Abril', 'Mayo', 'Junio',
      'Julio', 'Agosto', 'Septiembre', 'Octubre', 'Noviembre', 'Diciembre',
    ];
    return '${months[date.month - 1]} ${date.year}';
  }

  String _weekdayAbbr(int index) {
    const days = ['DO', 'LU', 'MA', 'MI', 'JU', 'VI', 'SA'];
    return days[index];
  }

  String _dayHeader(DateTime date) {
    const weekdays = [
      'Domingo', 'Lunes', 'Martes', 'Miércoles',
      'Jueves', 'Viernes', 'Sábado',
    ];
    return '${weekdays[date.weekday % 7]}, ${date.day} de ${_monthYearStr(date).split(' ')[0]}';
  }
}
