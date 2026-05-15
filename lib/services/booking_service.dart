import 'package:tugas_modul6/models/booking_model.dart';

class BookingService {
  static final List<BookingModel> bookings = [];

  static void addBooking(BookingModel booking) {
    bookings.add(booking);
  }

  static List<BookingModel> getBookings() {
    return bookings;
  }
}