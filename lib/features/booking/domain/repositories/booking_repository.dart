import '../../domain/entities/booking.dart';

abstract class BookingRepository {
  List<Booking> getBookings({String? userId});
  Booking? getBookingById(String id);
  Booking createBooking(Booking booking);
  Booking cancelBooking(String id);
  Booking rescheduleBooking(String id, String newDate, String newSlot);
  Booking updateBookingStatus(String id, BookingStatus status);
}
