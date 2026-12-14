import 'package:flutter/material.dart';

class MiniCalendar extends StatefulWidget {
  const MiniCalendar({
    super.key,
    this.eventDates = const {},
  });

  final Map<DateTime, ({Set<Color> colors, int count})> eventDates;

  @override
  State<MiniCalendar> createState() => _MiniCalendarState();
}

class _MiniCalendarState extends State<MiniCalendar> {
  late DateTime _currentMonth;

  @override
  void initState() {
    super.initState();
    _currentMonth = DateTime(DateTime.now().year, DateTime.now().month);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final now = DateTime.now();
    final firstDay = DateTime(_currentMonth.year, _currentMonth.month);
    final lastDay = DateTime(_currentMonth.year, _currentMonth.month + 1, 0);
    final firstWeekday = firstDay.weekday % 7;
    final totalDays = lastDay.day;

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            IconButton(
              icon: const Icon(Icons.chevron_left),
              onPressed: () => setState(
                () => _currentMonth = DateTime(_currentMonth.year, _currentMonth.month - 1),
              ),
            ),
            Text(
              _monthYearStr(_currentMonth),
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            IconButton(
              icon: const Icon(Icons.chevron_right),
              onPressed: () => setState(
                () => _currentMonth = DateTime(_currentMonth.year, _currentMonth.month + 1),
              ),
            ),
          ],
        ),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            childAspectRatio: 1,
          ),
          itemCount: firstWeekday + totalDays,
          itemBuilder: (context, index) {
            if (index < firstWeekday) {
              return const SizedBox.shrink();
            }
            final day = index - firstWeekday + 1;
            final date = DateTime(_currentMonth.year, _currentMonth.month, day);
            final isToday = date.year == now.year &&
                date.month == now.month &&
                date.day == now.day;
            final eventInfo = widget.eventDates[date];

            return Center(
              child: Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: isToday ? colors.primary : null,
                  shape: BoxShape.circle,
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Text(
                      '$day',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: isToday ? colors.onPrimary : colors.onSurface,
                        fontWeight: isToday ? FontWeight.w600 : null,
                      ),
                    ),
                    if (eventInfo != null && !isToday)
                      Positioned(
                        bottom: 4,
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

  Widget _buildEventIndicator(Set<Color> distinctColors, int totalCount) {
    final colorList = distinctColors.toList();
    final displayColors = colorList.take(2).toList();
    final extraCount = totalCount - displayColors.length;

    if (extraCount <= 0 && displayColors.length == 1) {
      return Container(
        width: 4,
        height: 4,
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
              right: i < displayColors.length - 1 || extraCount > 0 ? 1.5 : 0,
            ),
            child: Container(
              width: 3,
              height: 3,
              decoration: BoxDecoration(
                color: displayColors[i],
                shape: BoxShape.circle,
              ),
            ),
          ),
        if (extraCount > 0)
          Text(
            '+$extraCount',
            style: const TextStyle(fontSize: 6, fontWeight: FontWeight.w600, height: 1),
          ),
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
}
