import 'package:equatable/equatable.dart';

enum BookingStatus { pending, accepted, rejected, cancelled }
enum PaymentMethod { upi, creditCard, debitCard, netBanking }
enum PaymentStatus { paid, pending, refunded }

class Booking extends Equatable {
  final String id;
  final String propertyId;
  final String propertyName;
  final String propertyImage;
  final String propertyAddress;
  final String userId;
  final String userName;
  final String userPhone;
  final String userEmail;
  final String date;
  final String timeSlot;
  final String duration;
  final int quantity;
  final double subtotal;
  final double taxes;
  final double totalAmount;
  final BookingStatus status;
  final PaymentMethod paymentMethod;
  final PaymentStatus paymentStatus;
  final String bookingDate;
  final String qrCodeValue;

  const Booking({
    required this.id,
    required this.propertyId,
    required this.propertyName,
    required this.propertyImage,
    required this.propertyAddress,
    required this.userId,
    required this.userName,
    required this.userPhone,
    required this.userEmail,
    required this.date,
    required this.timeSlot,
    required this.duration,
    this.quantity = 1,
    required this.subtotal,
    required this.taxes,
    required this.totalAmount,
    this.status = BookingStatus.pending,
    this.paymentMethod = PaymentMethod.upi,
    this.paymentStatus = PaymentStatus.pending,
    required this.bookingDate,
    required this.qrCodeValue,
  });

  Booking copyWith({
    String? id,
    String? propertyId,
    String? propertyName,
    String? propertyImage,
    String? propertyAddress,
    String? userId,
    String? userName,
    String? userPhone,
    String? userEmail,
    String? date,
    String? timeSlot,
    String? duration,
    int? quantity,
    double? subtotal,
    double? taxes,
    double? totalAmount,
    BookingStatus? status,
    PaymentMethod? paymentMethod,
    PaymentStatus? paymentStatus,
    String? bookingDate,
    String? qrCodeValue,
  }) {
    return Booking(
      id: id ?? this.id,
      propertyId: propertyId ?? this.propertyId,
      propertyName: propertyName ?? this.propertyName,
      propertyImage: propertyImage ?? this.propertyImage,
      propertyAddress: propertyAddress ?? this.propertyAddress,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      userPhone: userPhone ?? this.userPhone,
      userEmail: userEmail ?? this.userEmail,
      date: date ?? this.date,
      timeSlot: timeSlot ?? this.timeSlot,
      duration: duration ?? this.duration,
      quantity: quantity ?? this.quantity,
      subtotal: subtotal ?? this.subtotal,
      taxes: taxes ?? this.taxes,
      totalAmount: totalAmount ?? this.totalAmount,
      status: status ?? this.status,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      bookingDate: bookingDate ?? this.bookingDate,
      qrCodeValue: qrCodeValue ?? this.qrCodeValue,
    );
  }

  @override
  List<Object?> get props => [
    id, propertyId, propertyName, propertyImage, propertyAddress,
    userId, userName, userPhone, userEmail, date, timeSlot, duration,
    quantity, subtotal, taxes, totalAmount, status, paymentMethod,
    paymentStatus, bookingDate, qrCodeValue,
  ];
}
