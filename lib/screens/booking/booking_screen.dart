import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:tugas_modul6/models/booking_model.dart';
import 'package:tugas_modul6/models/car_model.dart';
import 'package:tugas_modul6/screens/booking/payment_screen.dart';
import 'package:tugas_modul6/services/booking_service.dart';

class BookingScreen extends StatefulWidget {
  final CarModel car;

  const BookingScreen({
    super.key,
    required this.car,
  });

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  DateTime? startDate;
  DateTime? endDate;

  double totalPrice = 0;

  Future<void> pickDate(bool isStart) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2030),
    );

    if (picked != null) {
      setState(() {
        if (isStart) {
          startDate = picked;
        } else {
          endDate = picked;
        }

        calculatePrice();
      });
    }
  }

  void calculatePrice() {
    if (startDate != null && endDate != null) {
      int days = endDate!.difference(startDate!).inDays + 1;

      totalPrice = days * widget.car.pricePerDay;
    }
  }

  void createBooking() {
    if (startDate == null || endDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pilih tanggal booking'),
        ),
      );
      return;
    }

    final booking = BookingModel(
      carName: widget.car.name,
      customerName: 'User',
      startDate: startDate!,
      endDate: endDate!,
      totalPrice: totalPrice,
    );

    BookingService.addBooking(booking);

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PaymentScreen(
          booking: booking,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Booking Mobil'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Text(
              widget.car.name,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 20),

            ListTile(
              title: Text(
                startDate == null
                    ? 'Pilih Tanggal Mulai'
                    : DateFormat('dd MMM yyyy').format(startDate!),
              ),
              trailing: const Icon(Icons.calendar_month),
              onTap: () => pickDate(true),
            ),

            ListTile(
              title: Text(
                endDate == null
                    ? 'Pilih Tanggal Selesai'
                    : DateFormat('dd MMM yyyy').format(endDate!),
              ),
              trailing: const Icon(Icons.calendar_month),
              onTap: () => pickDate(false),
            ),

            const SizedBox(height: 20),

            Text(
              'Total Harga: Rp ${totalPrice.toStringAsFixed(0)}',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const Spacer(),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: createBooking,
                child: const Text('Lanjut Pembayaran'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}