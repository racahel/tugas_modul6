import 'package:flutter/material.dart';
import 'package:tugas_modul6/services/booking_service.dart';

class AdminBookingScreen extends StatefulWidget {
  const AdminBookingScreen({super.key});

  @override
  State<AdminBookingScreen> createState() => _AdminBookingScreenState();
}

class _AdminBookingScreenState extends State<AdminBookingScreen> {

  @override
  Widget build(BuildContext context) {
    final bookings = BookingService.getBookings();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Verifikasi Booking'),
      ),
      body: ListView.builder(
        itemCount: bookings.length,
        itemBuilder: (context, index) {
          final booking = bookings[index];

          return Card(
            child: ListTile(
              title: Text(booking.carName),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Customer: ${booking.customerName}'),
                  Text('Payment: ${booking.paymentStatus}'),
                  Text('Status: ${booking.status}'),
                ],
              ),
              trailing: ElevatedButton(
                onPressed: () {
                  setState(() {
                    booking.status = 'Verified';
                    booking.paymentStatus = 'Verified';
                  });
                },
                child: const Text('Verifikasi'),
              ),
            ),
          );
        },
      ),
    );
  }
}