import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class AdminBookingScreen extends StatefulWidget {
  const AdminBookingScreen({super.key});

  @override
  State<AdminBookingScreen> createState() =>
      _AdminBookingScreenState();
}

class _AdminBookingScreenState
    extends State<AdminBookingScreen> {
  List bookings = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchBookings();
  }

  Future<void> fetchBookings() async {
    try {
      final response = await http.get(
        Uri.parse(
          'https://car-rental-api-silk.vercel.app/api/bookings',
        ),
      );

      final data = jsonDecode(response.body);

      setState(() {
        bookings = data['data']['bookings'];
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> verifyBooking(String id) async {
    try {
      await http.put(
        Uri.parse(
          'https://car-rental-api-silk.vercel.app/api/bookings/$id/verify',
        ),
      );

      fetchBookings();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Booking berhasil diverifikasi'),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Verifikasi Booking'),
        backgroundColor: const Color(0xFF1A1A2E),
        foregroundColor: Colors.white,
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : ListView.builder(
              itemCount: bookings.length,
              itemBuilder: (context, index) {
                final booking = bookings[index];

                return Card(
                  margin: const EdgeInsets.all(12),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        Text(
                          booking['car']['name'],
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 8),

                        Text(
                          'User : ${booking['user']['name']}',
                        ),

                        Text(
                          'Total : Rp ${booking['totalPrice']}',
                        ),

                        Text(
                          'Status : ${booking['status']}',
                        ),

                        const SizedBox(height: 12),

                        booking['status'] == 'verified'
                            ? Container(
                                padding:
                                    const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.green,
                                  borderRadius:
                                      BorderRadius.circular(8),
                                ),
                                child: const Text(
                                  'SUDAH VERIFIED',
                                  style: TextStyle(
                                    color: Colors.white,
                                  ),
                                ),
                              )
                            : ElevatedButton(
                                onPressed: () {
                                  verifyBooking(
                                    booking['id'],
                                  );
                                },
                                child: const Text(
                                  'VERIFIKASI',
                                ),
                              ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}