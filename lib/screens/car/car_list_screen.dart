import 'package:flutter/material.dart';
import 'package:tugas_modul6/models/car_model.dart';
import 'package:tugas_modul6/services/car_service.dart';
import 'package:tugas_modul6/widgets/car_card.dart';
import 'package:tugas_modul6/widgets/loading_indicator.dart';
import 'package:tugas_modul6/screens/car/car_form_screen.dart';
import 'package:tugas_modul6/services/auth_service.dart';
import 'package:tugas_modul6/screens/auth/login_screen.dart';
import 'package:tugas_modul6/screens/booking/booking_screen.dart';
import 'package:tugas_modul6/screens/admin/admin_booking_screen.dart';

class CarListScreen extends StatefulWidget {
  const CarListScreen({super.key});

  @override
  State<CarListScreen> createState() => _CarListScreenState();
}

class _CarListScreenState extends State<CarListScreen> {
  List<CarModel> _cars = [];
  bool _isLoading = true;
  String _errorMessage = '';
  String _role = 'user';

  final TextEditingController _searchController =
      TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadRole();
    _fetchCars();
  }

  Future<void> _loadRole() async {
    final role = await AuthService.getRole();

    if (mounted) {
      setState(() {
        _role = role ?? 'user';
      });
    }
  }

  Future<void> _fetchCars([String? search]) async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      final result = await CarService.getCars(
        search: search,
      );

      if (mounted) {
        setState(() {
          _cars = result['cars'] as List<CarModel>;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e
              .toString()
              .replaceAll('Exception: ', '');
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _deleteCar(CarModel car) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Mobil'),
        content: Text(
          'Yakin ingin menghapus ${car.name}?',
        ),
        actions: [
          TextButton(
            onPressed: () =>
                Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () =>
                Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text(
              'Hapus',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await CarService.deleteCar(car.id!);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content:
                  Text('Mobil berhasil dihapus'),
              backgroundColor: Colors.green,
            ),
          );

          _fetchCars();
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              e.toString().replaceAll(
                    'Exception: ',
                    '',
                  ),
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text(
          'Apakah Anda yakin ingin logout?',
        ),
        actions: [
          TextButton(
            onPressed: () =>
                Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () =>
                Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text(
              'Logout',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await AuthService.logout();

      if (mounted) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (_) => const LoginScreen(),
          ),
          (route) => false,
        );
      }
    }
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: TextField(
        controller: _searchController,
        decoration: InputDecoration(
          hintText: 'Cari mobil...',
          prefixIcon: const Icon(Icons.search),
          suffixIcon: IconButton(
            icon: const Icon(Icons.clear),
            onPressed: () {
              _searchController.clear();
              _fetchCars();
            },
          ),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius:
                BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
        ),
        onSubmitted: (value) {
          _fetchCars(value);
        },
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: Color(0xFF1A1A2E),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
      ),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Text(
            _role == 'admin'
                ? 'Dashboard Admin'
                : 'Rental Mobil',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 6),

          Text(
            _role == 'admin'
                ? 'Kelola mobil dan verifikasi pesanan'
                : 'Pilih mobil terbaik untuk perjalanan Anda',
            style: const TextStyle(
              color: Colors.white70,
            ),
          ),

          if (_role == 'admin') ...[
            const SizedBox(height: 16),

            ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        const AdminBookingScreen(),
                  ),
                );
              },
              icon: const Icon(Icons.assignment),
              label:
                  const Text('Verifikasi Booking'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor:
                    const Color(0xFF1A1A2E),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Text(
        'Data mobil tidak tersedia',
        style: TextStyle(fontSize: 16),
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisAlignment:
            MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.error_outline,
            size: 70,
            color: Colors.red,
          ),

          const SizedBox(height: 16),

          Text(
            _errorMessage,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.red,
            ),
          ),

          const SizedBox(height: 20),

          ElevatedButton(
            onPressed: () => _fetchCars(),
            child: const Text('Coba Lagi'),
          ),
        ],
      ),
    );
  }

  Widget _buildCarList() {
    return RefreshIndicator(
      onRefresh: () => _fetchCars(),
      child: ListView.builder(
        padding: const EdgeInsets.only(
          left: 12,
          right: 12,
          bottom: 100,
        ),
        itemCount: _cars.length,
        itemBuilder: (context, index) {
          final car = _cars[index];

          return CarCard(
            car: car,

            onTap: () {
              if (_role == 'admin') {
                ScaffoldMessenger.of(context)
                    .showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Admin tidak dapat melakukan booking',
                    ),
                  ),
                );
                return;
              }

              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => BookingScreen(
                    car: car,
                  ),
                ),
              );
            },

            onEdit: _role == 'admin'
                ? () async {
                    final result =
                        await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            CarFormScreen(
                          car: car,
                        ),
                      ),
                    );

                    if (result == true) {
                      _fetchCars();
                    }
                  }
                : null,

            onDelete: _role == 'admin'
                ? () => _deleteCar(car)
                : null,
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
          const Color(0xFFF5F6FA),

      appBar: AppBar(
        backgroundColor:
            const Color(0xFF1A1A2E),
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text(
          _role == 'admin'
              ? 'Admin Panel'
              : 'Car Rental',
        ),
        actions: [
          IconButton(
            onPressed: _logout,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),

      body: Column(
        children: [
          _buildHeader(),

          _buildSearchBar(),

          Expanded(
            child: _isLoading
                ? const LoadingIndicator(
                    message:
                        'Memuat data mobil...',
                  )
                : _errorMessage.isNotEmpty
                    ? _buildErrorState()
                    : _cars.isEmpty
                        ? _buildEmptyState()
                        : _buildCarList(),
          ),
        ],
      ),

      floatingActionButton: _role == 'admin'
          ? FloatingActionButton(
              backgroundColor:
                  const Color(0xFF1A1A2E),
              onPressed: () async {
                final result =
                    await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        const CarFormScreen(),
                  ),
                );

                if (result == true) {
                  _fetchCars();
                }
              },
              child: const Icon(
                Icons.add,
                color: Colors.white,
              ),
            )
          : null,
    );
  }
}