import 'package:flutter/material.dart';

class MiniCalendarGrid extends StatelessWidget {
  final Set<String> completedDays;
  final String habitTitle;

  const MiniCalendarGrid({
    super.key,
    required this.completedDays,
    required this.habitTitle,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final now = DateTime.now();

    // Get the last day of the current month
    final lastDayOfMonth = DateTime(now.year, now.month + 1, 0);

    // Get the number of days in the current month
    final daysInMonth = lastDayOfMonth.day;

    // Generate list of dates for the current month
    final dateList = List.generate(daysInMonth, (index) {
      return DateTime(now.year, now.month, index + 1);
    });

    final monthName = _getMonthName(now.month);

    return LayoutBuilder(
      builder: (context, constraints) {
        final availableWidth = constraints.maxWidth;
        final isNarrow = availableWidth < 200;

        return Container(
          padding: EdgeInsets.symmetric(
            horizontal: isNarrow ? 1.0 : 2.0,
            vertical: 1.0,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Compact header with title and legend close together
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.grid_view,
                        size: 16, // Bigger icon
                        color: Colors.grey[600],
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Activity Grid',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: Colors.grey[700],
                          fontSize: 15, // Bigger title
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),

                  // Legend right next to title
                  Row(
                    children: [
                      Container(
                        width: 20, // 200% larger legend squares
                        height: 20,
                        decoration: BoxDecoration(
                          color: Colors.grey.withOpacity(0.4),
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'No',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: Colors.grey[500],
                          fontSize: 12, // Bigger text
                        ),
                      ),
                      const SizedBox(width: 12),
                      Container(
                        width: 20, // 200% larger legend squares
                        height: 20,
                        decoration: BoxDecoration(
                          color: Colors.green.withOpacity(0.9),
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Done',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: Colors.grey[500],
                          fontSize: 12, // Bigger text
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 4), // Tighter spacing
              // Day of week headers
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: ['M', 'T', 'W', 'T', 'F', 'S', 'S']
                      .map(
                        (day) => Flexible(
                          child: Container(
                            height: 20, // Back to original size
                            alignment: Alignment.center,
                            child: Text(
                              day,
                              style: theme.textTheme.bodySmall?.copyWith(
                                fontSize: 10, // Back to original font size
                                fontWeight: FontWeight.w600,
                                color: Colors.grey[600],
                              ),
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
              ),

              const SizedBox(height: 2),

              // Centered calendar grid
              Center(child: _buildCalendarGrid(dateList, theme, context)),

              // Footer (removed spacing above)
              Center(
                child: Text(
                  '$monthName ${now.year} (${daysInMonth} days)',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: Colors.grey[500],
                    fontSize: 10, // Slightly smaller footer text
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCalendarGrid(
    List<DateTime> dateList,
    ThemeData theme,
    BuildContext context,
  ) {
    const int daysPerWeek = 7;
    final firstDayOfMonth = dateList.first;

    // Get the day of week for the first day (Monday = 1, Sunday = 7)
    final firstWeekday = firstDayOfMonth.weekday;

    // Calculate how many empty squares we need at the beginning
    final leadingEmptyDays =
        (firstWeekday - 1) % 7; // Convert to 0-6 range (Monday = 0)

    // Total squares needed including empty ones
    final totalSquares = leadingEmptyDays + dateList.length;
    final numRows = (totalSquares / daysPerWeek).ceil();

    return Column(
      children: List.generate(numRows, (rowIndex) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 0.5), // Minimal row spacing
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(daysPerWeek, (colIndex) {
              final squareIndex = rowIndex * daysPerWeek + colIndex;

              if (squareIndex < leadingEmptyDays) {
                // Empty square before month starts
                return _buildEmptySquare(context);
              }

              final dateIndex = squareIndex - leadingEmptyDays;
              if (dateIndex >= dateList.length) {
                // Empty square after month ends
                return _buildEmptySquare(context);
              }

              return _buildDaySquare(dateList[dateIndex], theme, context);
            }),
          ),
        );
      }),
    );
  }

  Widget _buildEmptySquare(BuildContext context) {
    return Flexible(
      child: AspectRatio(
        aspectRatio: 1.0,
        child: Container(
          margin: const EdgeInsets.all(0.3),
          constraints: BoxConstraints(
            minWidth: 4,
            minHeight: 4,
            maxWidth: MediaQuery.of(context).size.width < 600
                ? 10
                : 14, // Match day squares
            maxHeight: MediaQuery.of(context).size.width < 600 ? 10 : 14,
          ),
          decoration: BoxDecoration(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
      ),
    );
  }

  Widget _buildDaySquare(DateTime date, ThemeData theme, BuildContext context) {
    final dateKey = _formatDateKey(date);
    final isCompleted = completedDays.contains(dateKey);
    final isToday = _isToday(date);
    final isPast = date.isBefore(DateTime.now());

    Color backgroundColor;
    if (isCompleted) {
      backgroundColor = Colors.green.withOpacity(0.9); // More solid green
    } else if (isToday) {
      backgroundColor = Colors.blue.withOpacity(0.5); // More visible blue
    } else if (isPast) {
      backgroundColor = Colors.grey.withOpacity(0.4); // More visible gray
    } else {
      backgroundColor = Colors.grey.withOpacity(
        0.25,
      ); // More visible future days
    }

    return Flexible(
      child: AspectRatio(
        aspectRatio: 1.0, // Keep squares square
        child: Container(
          margin: const EdgeInsets.all(0.3), // Smaller margins to save space
          constraints: BoxConstraints(
            minWidth: 4,
            minHeight: 4,
            maxWidth: MediaQuery.of(context).size.width < 600
                ? 10
                : 14, // Smaller on narrow screens
            maxHeight: MediaQuery.of(context).size.width < 600 ? 10 : 14,
          ),
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(2),
            border: isToday
                ? Border.all(color: theme.colorScheme.primary, width: 1.0)
                : null,
          ),
          child: isCompleted
              ? Center(
                  child: Icon(
                    Icons.check,
                    size: 8, // Very small icon for tiny squares
                    color: Colors.white,
                  ),
                )
              : null,
        ),
      ),
    );
  }

  String _formatDateKey(DateTime date) {
    return "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
  }

  bool _isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }

  String _getMonthName(int month) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return months[month - 1];
  }
}
