import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../domain/entities/booking.dart';
import '../../domain/repositories/booking_repository.dart';

part 'booking_event.dart';
part 'booking_state.dart';

class BookingBloc extends Bloc<BookingEvent, BookingState> {
  final BookingRepository _bookingRepository;

  BookingBloc({required BookingRepository bookingRepository})
      : _bookingRepository = bookingRepository,
        super(const BookingState()) {
    on<BookingLoadAll>(_onLoadAll);
    on<BookingCreate>(_onCreate);
    on<BookingCancel>(_onCancel);
    on<BookingReschedule>(_onReschedule);
    on<BookingUpdateStatus>(_onUpdateStatus);
  }

  void _onLoadAll(BookingLoadAll event, Emitter<BookingState> emit) {
    emit(state.copyWith(isLoading: true));
    try {
      final results = _bookingRepository.getBookings(userId: event.userId);
      emit(state.copyWith(bookings: results, isLoading: false));
    } catch (e) {
      emit(state.copyWith(isLoading: false, errorMessage: e.toString()));
    }
  }

  void _onCreate(BookingCreate event, Emitter<BookingState> emit) {
    emit(state.copyWith(isLoading: true));
    try {
      _bookingRepository.createBooking(event.booking);
      final results = _bookingRepository.getBookings();
      emit(state.copyWith(
        bookings: results,
        isLoading: false,
        successMessage: 'Booking created successfully.',
      ));
    } catch (e) {
      emit(state.copyWith(isLoading: false, errorMessage: e.toString()));
    }
  }

  void _onCancel(BookingCancel event, Emitter<BookingState> emit) {
    emit(state.copyWith(isLoading: true));
    try {
      final updatedBooking = _bookingRepository.cancelBooking(event.bookingId);
      final updatedList = state.bookings.map((b) => b.id == event.bookingId ? updatedBooking : b).toList();
      emit(state.copyWith(
        bookings: updatedList,
        isLoading: false,
        successMessage: 'Booking cancelled successfully. Refund initiated.',
      ));
    } catch (e) {
      emit(state.copyWith(isLoading: false, errorMessage: e.toString()));
    }
  }

  void _onReschedule(BookingReschedule event, Emitter<BookingState> emit) {
    emit(state.copyWith(isLoading: true));
    try {
      _bookingRepository.rescheduleBooking(
        event.bookingId,
        event.newDate,
        event.newSlot,
      );
      final results = _bookingRepository.getBookings();
      emit(state.copyWith(
        bookings: results,
        isLoading: false,
        successMessage: 'Booking rescheduled successfully.',
      ));
    } catch (e) {
      emit(state.copyWith(isLoading: false, errorMessage: e.toString()));
    }
  }

  void _onUpdateStatus(BookingUpdateStatus event, Emitter<BookingState> emit) {
    emit(state.copyWith(isLoading: true));
    try {
      final updatedBooking = _bookingRepository.updateBookingStatus(
        event.bookingId,
        event.status,
      );
      final updatedList = state.bookings.map((b) => b.id == event.bookingId ? updatedBooking : b).toList();
      emit(state.copyWith(
        bookings: updatedList,
        isLoading: false,
        successMessage: 'Booking status updated successfully.',
      ));
    } catch (e) {
      emit(state.copyWith(isLoading: false, errorMessage: e.toString()));
    }
  }
}
