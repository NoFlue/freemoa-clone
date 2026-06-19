String formatNumber(int value) {
  final text = value.toString();
  final buffer = StringBuffer();
  for (var index = 0; index < text.length; index += 1) {
    final rest = text.length - index;
    buffer.write(text[index]);
    if (rest > 1 && rest % 3 == 1) {
      buffer.write(',');
    }
  }
  return buffer.toString();
}

String formatManwon(int value) {
  if (value >= 10000) {
    final hundredMillion = value ~/ 10000;
    final remainder = value % 10000;
    if (remainder == 0) {
      return '$hundredMillion억원';
    }
    return '$hundredMillion억 ${formatNumber(remainder)}만원';
  }
  return '${formatNumber(value)}만원';
}

String formatDate(DateTime date) {
  return '${date.year}-${_twoDigits(date.month)}-${_twoDigits(date.day)}';
}

String formatDday(DateTime deadline) {
  final today = DateTime.now();
  final todayOnly = DateTime(today.year, today.month, today.day);
  final deadlineOnly = DateTime(deadline.year, deadline.month, deadline.day);
  final days = deadlineOnly.difference(todayOnly).inDays;
  if (days < 0) {
    return '마감';
  }
  return 'D-$days일';
}

String _twoDigits(int value) => value.toString().padLeft(2, '0');
