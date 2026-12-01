import 'package:cloud_firestore/cloud_firestore.dart';

class SupportTicketModel {
  final String id;
  final String ticketId;
  final String userId;
  final String fullName;
  final String email;
  final String subject;
  final String message;
  final String status;
  final DateTime? createdAt;

  const SupportTicketModel({
    required this.id,
    required this.ticketId,
    required this.userId,
    required this.fullName,
    required this.email,
    required this.subject,
    required this.message,
    required this.status,
    this.createdAt,
  });

  factory SupportTicketModel.fromSnapshot(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? {};

    DateTime? parsedDate;
    final rawCreatedAt = data['createdAt'];
    if (rawCreatedAt is Timestamp) {
      parsedDate = rawCreatedAt.toDate();
    } else if (rawCreatedAt is String) {
      parsedDate = DateTime.tryParse(rawCreatedAt);
    }

    return SupportTicketModel(
      id: doc.id,
      ticketId: (data['ticketId'] ?? doc.id).toString(),
      userId: (data['userId'] ?? '').toString(),
      fullName: (data['fullName'] ?? 'User').toString(),
      email: (data['email'] ?? '').toString(),
      subject: (data['subject'] ?? 'Support Request').toString(),
      message: (data['message'] ?? '').toString(),
      status: (data['status'] ?? 'open').toString().toLowerCase(),
      createdAt: parsedDate,
    );
  }

  bool get isResolved => status == 'resolved';
}
