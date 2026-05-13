enum ComplaintStatus { open, inProgress, resolved }

class Complaint {
  final int id;
  final String customerName;
  final String? customerAvatar;
  final String subject;
  final String description;
  final ComplaintStatus status;
  final String date;
  final String time;
  final String category;
  final int priority; // 1=Low, 2=Medium, 3=High

  const Complaint({
    required this.id,
    required this.customerName,
    this.customerAvatar,
    required this.subject,
    required this.description,
    required this.status,
    required this.date,
    required this.time,
    required this.category,
    required this.priority,
  });

  factory Complaint.fromJson(Map<String, dynamic> json) {
    ComplaintStatus status;
    switch ((json['status'] ?? '').toString().toLowerCase()) {
      case 'in_progress':
      case 'in progress':
        status = ComplaintStatus.inProgress;
        break;
      case 'resolved':
        status = ComplaintStatus.resolved;
        break;
      default:
        status = ComplaintStatus.open;
    }

    return Complaint(
      id: json['id'] ?? 0,
      customerName: json['customer_name'] ?? 'Unknown',
      customerAvatar: json['customer_avatar'],
      subject: json['subject'] ?? '',
      description: json['description'] ?? '',
      status: status,
      date: json['date'] ?? '',
      time: json['time'] ?? '',
      category: json['category'] ?? 'General',
      priority: json['priority'] ?? 1,
    );
  }
}