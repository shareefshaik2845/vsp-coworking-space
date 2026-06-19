part of 'booking_bloc.dart';

class BookingState extends Equatable {
  final List<Booking> bookings;
  final bool isLoading;
  final String? successMessage;
  final String? errorMessage;

  const BookingState({
    this.bookings = const [],
    this.isLoading = false,
    this.successMessage,
    this.errorMessage,
  });

  BookingState copyWith({
    List<Booking>? bookings,
    bool? isLoading,
    String? successMessage,
    String? errorMessage,
  }) {
    return BookingState(
      bookings: bookings ?? this.bookings,
      isLoading: isLoading ?? this.isLoading,
      successMessage: successMessage,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [bookings, isLoading, successMessage, errorMessage];
}
