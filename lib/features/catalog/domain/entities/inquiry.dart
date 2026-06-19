import 'package:equatable/equatable.dart';
import 'property_category.dart';

enum InquiryCategory { siteVisit, pricing, negotiation, general }
enum InquiryStatus { pending, contacted, resolved }

class Inquiry extends Equatable {
  final String id;
  final String propertyId;
  final String propertyName;
  final PropertyCategory propertyCategory;
  final String userId;
  final String userName;
  final String userEmail;
  final String userPhone;
  final String message;
  final InquiryCategory category;
  final String? preferredDate;
  final InquiryStatus status;
  final String createdAt;

  const Inquiry({
    required this.id,
    required this.propertyId,
    required this.propertyName,
    required this.propertyCategory,
    required this.userId,
    required this.userName,
    required this.userEmail,
    required this.userPhone,
    required this.message,
    this.category = InquiryCategory.general,
    this.preferredDate,
    this.status = InquiryStatus.pending,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [
    id, propertyId, propertyName, propertyCategory, userId,
    userName, userEmail, userPhone, message, category,
    preferredDate, status, createdAt,
  ];
}
