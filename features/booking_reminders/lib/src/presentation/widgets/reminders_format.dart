/// ٣ تذكيرات / ٢ تذكير style label (design b9).
String remindersCountLabel(int count) {
  const digits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
  final n = '$count'.split('').map((c) => digits[int.parse(c)]).join();
  return count >= 3 ? '$n تذكيرات' : '$n تذكير';
}
