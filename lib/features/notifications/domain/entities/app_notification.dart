import 'package:equatable/equatable.dart';

enum NotificationType {
  bookingConfirmed, bookingCancelled, propertyApproved,
  propertyRejected, newInquiry, priceDrop, promo,
}

class AppNotification extends Equatable {
  final String id;
  final String title;
  final String message;
  final NotificationType type;
  final String createdAt;
  final bool read;

  const AppNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.type,
    required this.createdAt,
    this.read = false,
  });

  @override
  List<Object?> get props => [id, title, message, type, createdAt, read];
}
