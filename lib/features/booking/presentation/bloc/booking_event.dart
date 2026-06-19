part of 'booking_bloc.dart';

abstract class BookingEvent extends Equatable {
  const BookingEvent();

  @override
  List<Object?> get props => [];
}

class BookingLoadAll extends BookingEvent {
  final String? userId;

  const BookingLoadAll({this.userId});

  @override
  List<Object?> get props => [userId];
}

class BookingCreate extends BookingEvent {
  final Booking booking;

  const BookingCreate({required this.booking});

  @override
  List<Object?> get props => [booking];
}

class BookingCancel extends BookingEvent {
  final String bookingId;

  const BookingCancel({required this.bookingId});

  @override
  List<Object?> get props => [bookingId];
}

class BookingReschedule extends BookingEvent {
  final String bookingId;
  final String newDate;
  final String newSlot;

  const BookingReschedule({
    required this.bookingId,
    required this.newDate,
    required this.newSlot,
  });

  @override
  List<Object?> get props => [bookingId, newDate, newSlot];
}

class BookingUpdateStatus extends BookingEvent {
  final String bookingId;
  final BookingStatus status;

  const BookingUpdateStatus({
    required this.bookingId,
    required this.status,
  });

  @override
  List<Object?> get props => [bookingId, status];
}
