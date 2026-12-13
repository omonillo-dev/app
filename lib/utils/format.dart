const List<String> _months = ['yan', 'fev', 'mar', 'apr', 'may', 'iyn', 'iyl', 'avg', 'sen', 'okt', 'noy', 'dek'];

/// Monday first, matching [DateTime.weekday] (1 = Monday).
const List<String> weekdayShort = ['Du', 'Se', 'Ch', 'Pa', 'Ju', 'Sh', 'Ya'];

String _group(int value) => value.toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ' ');

/// "49.00" USD → "$49", "12.50" EUR → "€12.50".
String formatMoney(String amount, String currency) {
  final value = double.tryParse(amount) ?? 0;
  final number = value == value.roundToDouble() ? _group(value.round()) : value.toStringAsFixed(2);

  switch (currency.toUpperCase()) {
    case 'USD':
      return '\$$number';
    case 'EUR':
      return '€$number';
    case 'UZS':
      return '$number so‘m';
    default:
      return '$number ${currency.toUpperCase()}';
  }
}

String formatSum(int sum) => '${_group(sum)} so‘m';

String formatMinutes(int minutes) {
  if (minutes < 60) return '$minutes daq';
  final rest = minutes % 60;
  return rest == 0 ? '${minutes ~/ 60} soat' : '${minutes ~/ 60} soat $rest daq';
}

String formatDate(DateTime date) => '${date.day}-${_months[date.month - 1]}, ${date.year}';

String formatDateTime(DateTime date) {
  final hh = date.hour.toString().padLeft(2, '0');
  final mm = date.minute.toString().padLeft(2, '0');
  return '${formatDate(date)} · $hh:$mm';
}

String percent(double value) => '${(value * 100).round()}%';

const List<String> _weekdaysLong = ['Dushanba', 'Seshanba', 'Chorshanba', 'Payshanba', 'Juma', 'Shanba', 'Yakshanba'];
const List<String> _monthsLong = [
  'yanvar', 'fevral', 'mart', 'aprel', 'may', 'iyun', 'iyul', 'avgust', 'sentabr', 'oktabr', 'noyabr', 'dekabr'
];

/// "Seshanba, 14-dekabr" — the eyebrow above large screen titles.
String formatToday(DateTime date) => '${_weekdaysLong[date.weekday - 1]}, ${date.day}-${_monthsLong[date.month - 1]}';
