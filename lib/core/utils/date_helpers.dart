/// Pure date formatting helpers shared by presentation layers.
library;

const _monthAbbreviations = <String>[
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

/// Three-letter abbreviation for a 1-based [month].
String monthAbbreviation(int month) => _monthAbbreviations[month - 1];

/// Whether [a] and [b] fall on the same calendar day, ignoring time.
bool isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

/// Number of days in the month containing [date].
int daysInMonth(DateTime date) => DateTime(date.year, date.month + 1, 0).day;
