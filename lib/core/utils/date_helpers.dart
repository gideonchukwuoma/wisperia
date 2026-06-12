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

/// Number of days in the month containing [date].
int daysInMonth(DateTime date) => DateTime(date.year, date.month + 1, 0).day;
