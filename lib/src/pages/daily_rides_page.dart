// lib/src/pages/daily_rides_page.dart
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../constants/app_colors.dart';
import '../constants/app_strings.dart';
import '../constants/app_locations.dart';
import '../constants/pricing.dart';
import '../widgets/custom_button.dart';
import '../widgets/vehicle_card.dart';
import 'payment_page.dart';
import '../models/booking_model.dart';
import '../services/firestore_service.dart';

class DailyRidesPage extends StatefulWidget {
  const DailyRidesPage({super.key});
  @override
  _DailyRidesPageState createState() => _DailyRidesPageState();
}

class _DailyRidesPageState extends State<DailyRidesPage> {
  final _firestore = FirestoreService();
  String? _selectedFrom;
  String? _selectedTo;
  String _selectedVehicle = 'sedan';
  DateTime _selectedDate = DateTime.now();
  TimeOfDay _selectedTime = TimeOfDay.now();
  bool _loading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Daily Ride"),
        backgroundColor: AppColors.primary,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // FROM
              const Text(
                "From",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: _selectedFrom,
                hint: const Text("Select From"),
                items: AppLocations.areas
                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                onChanged: (v) => setState(() => _selectedFrom = v),
                decoration: _inputDecoration(Icons.location_on),
                validator: (v) => v == null ? "Required" : null,
              ),

              const SizedBox(height: 16),

              // TO
              const Text(
                "To",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: _selectedTo,
                hint: const Text("Select To"),
                items: AppLocations.areas
                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                onChanged: (v) => setState(() => _selectedTo = v),
                decoration: _inputDecoration(Icons.location_on_outlined),
                validator: (v) => v == null ? "Required" : null,
              ),

              const SizedBox(height: 24),

              // DATE
              const Text(
                "Date",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              InkWell(
                onTap: _pickDate,
                child: InputDecorator(
                  decoration: _inputDecoration(Icons.calendar_today),
                  child: Text(
                    "${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}",
                    style: const TextStyle(fontSize: 16),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // TIME
              const Text(
                "Time",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              InkWell(
                onTap: _pickTime,
                child: InputDecorator(
                  decoration: _inputDecoration(Icons.access_time),
                  child: Text(
                    _selectedTime.format(context),
                    style: const TextStyle(fontSize: 16),
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // VEHICLE
              const Text(
                "Select Vehicle",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              _buildVehicleGrid(),

              const SizedBox(height: 30),

              // BOOK BUTTON
              CustomButton(
                text: AppStrings.bookNow,
                loading: _loading,
                onPressed: _book,
              ),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(IconData icon) {
    return InputDecoration(
      prefixIcon: Icon(icon),
      filled: true,
      fillColor: AppColors.surface,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    );
  }

  Widget _buildVehicleGrid() {
    final vehicles = [
      {'type': 'sedan', 'icon': Icons.directions_car, 'label': 'Sedan'},
      {'type': 'suv', 'icon': Icons.car_rental, 'label': 'SUV'},
      {'type': 'mini', 'icon': Icons.local_taxi, 'label': 'Mini'},
      {'type': 'bike', 'icon': Icons.two_wheeler, 'label': 'Bike'},
      {'type': 'auto', 'icon': Icons.electric_rickshaw, 'label': 'Auto'},
    ];
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        childAspectRatio: 1.2,
      ),
      itemCount: vehicles.length,
      itemBuilder: (ctx, i) {
        final v = vehicles[i];
        return VehicleCard(
          icon: v['icon'] as IconData,
          label: v['label'] as String,
          selected: _selectedVehicle == v['type'],
          onTap: () => setState(() => _selectedVehicle = v['type'] as String),
        );
      },
    );
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 30)),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (picked != null) setState(() => _selectedTime = picked);
  }

  Future<void> _book() async {
    if (_selectedFrom == null || _selectedTo == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Select From & To")));
      return;
    }
    setState(() => _loading = true);

    final price = Pricing.calculateDaily(
      _selectedFrom!,
      _selectedTo!,
      _selectedVehicle,
    );
    final booking = BookingModel(
      userId: FirebaseAuth.instance.currentUser!.uid,
      type: 'daily',
      vehicleType: _selectedVehicle,
      fromLocation: _selectedFrom!,
      toLocation: _selectedTo!,
      date: _selectedDate,
      time: _selectedTime.format(context),
      paymentMethod: 'cash',
      totalAmount: price,
    );

    final id = await _firestore.saveBooking(booking);
    booking.id = id;

    if (!mounted) return;
    setState(() => _loading = false);

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => PaymentPage(booking: booking)),
    );
  }
}
