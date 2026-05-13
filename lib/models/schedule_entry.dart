class ScheduleEntry {
  final String day;
  String startTime;
  String endTime;
  bool isOpen;

  ScheduleEntry({
    required this.day,
    this.startTime = '09:00',
    this.endTime = '18:00',
    this.isOpen = true,
  });
}

class CategoryItem {
  final int id;
  final String label;
  const CategoryItem(this.id, this.label);
}
