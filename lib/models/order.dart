class ProgressNote {
  final String id;
  final String date;
  final String author;
  final String note;

  ProgressNote({
    required this.id,
    required this.date,
    required this.author,
    required this.note,
  });
}

class ActivityItem {
  final String id;
  final String date;
  final String time;
  final String title;
  final String description;

  ActivityItem({
    required this.id,
    required this.date,
    required this.time,
    required this.title,
    required this.description,
  });
}

class Measurements {
  final String? bust;
  final String? waist;
  final String? hips;
  final String? length;

  Measurements({
    this.bust,
    this.waist,
    this.hips,
    this.length,
  });
}

class Order {
  final String id;
  final String clientName;
  final String clientPhone;
  final String clientEmail;
  final String clientAvatar;
  final String title;
  final String description;
  final String type;
  final String size;
  final String status;
  final String statusDate;
  final String expectedDeliveryDate;
  final double totalAmount;
  final double advancePaid;
  final double balanceDue;
  final String shelfAssignment;
  final Measurements measurements;
  final List<ProgressNote> progressNotes;
  final List<ActivityItem> activityHistory;
  final String priority;

  Order({
    required this.id,
    required this.clientName,
    required this.clientPhone,
    required this.clientEmail,
    required this.clientAvatar,
    required this.title,
    required this.description,
    required this.type,
    required this.size,
    required this.status,
    required this.statusDate,
    required this.expectedDeliveryDate,
    required this.totalAmount,
    required this.advancePaid,
    required this.balanceDue,
    required this.shelfAssignment,
    required this.measurements,
    required this.progressNotes,
    required this.activityHistory,
    required this.priority,
  });
}