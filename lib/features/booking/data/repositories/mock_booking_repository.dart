import '../../domain/entities/booking.dart';
import '../../domain/repositories/booking_repository.dart';
import '../datasources/mock_bookings.dart';

class MockBookingRepository implements BookingRepository {
  final List<Booking> _bookings = List.from(MockBookings.bookings);

  @override
  List<Booking> getBookings({String? userId}) {
    var results = List<Booking>.from(_bookings);
    if (userId != null) {
      results = results.where((b) => b.userId == userId).toList();
    }
    return results;
  }

  @override
  Booking? getBookingById(String id) {
    try {
      return _bookings.firstWhere((b) => b.id == id);
    } catch (_) {
      return null;
    }
  }

  @override
  Booking createBooking(Booking booking) {
    _bookings.insert(0, booking);
    return booking;
  }

  @override
  Booking cancelBooking(String id) {
    final index = _bookings.indexWhere((b) => b.id == id);
    if (index == -1) throw Exception('Booking not found');
    _bookings[index] = _bookings[index].copyWith(
      status: BookingStatus.cancelled,
      paymentStatus: PaymentStatus.refunded,
    );
    return _bookings[index];
  }

  @override
  Booking rescheduleBooking(String id, String newDate, String newSlot) {
    final index = _bookings.indexWhere((b) => b.id == id);
    if (index == -1) throw Exception('Booking not found');
    _bookings[index] = _bookings[index].copyWith(
      date: newDate,
      timeSlot: newSlot,
    );
    return _bookings[index];
  }

  @override
  Booking updateBookingStatus(String id, BookingStatus status) {
    final index = _bookings.indexWhere((b) => b.id == id);
    if (index == -1) throw Exception('Booking not found');
    _bookings[index] = _bookings[index].copyWith(status: status);
    return _bookings[index];
  }
}
