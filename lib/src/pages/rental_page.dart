// lib/src/pages/rental_page.dart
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

class RentalPage extends StatefulWidget {
  const RentalPage({super.key});
  @override
  _RentalPageState createState() => _RentalPageState();
}

class _RentalPageState extends State<RentalPage> {
  final _firestore = FirestoreService();
  String? _selectedFrom;
  String _selectedVehicle = 'sedan';
  DateTime _selectedDate = DateTime.now();
  TimeOfDay _selectedTime = TimeOfDay.now();
  double _duration = 4.0;
  bool _loading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Rental Ride"),
        backgroundColor: AppColors.primary,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // FROM LOCATION
              const Text(
                "From Location",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: _selectedFrom,
                hint: const Text("Select From Location"),
                items: AppLocations.areas.map((area) {
                  return DropdownMenuItem(value: area, child: Text(area));
                }).toList(),
                onChanged: (value) => setState(() => _selectedFrom = value),
                decoration: _inputDecoration(Icons.location_on),
                validator: (v) => v == null ? "Required" : null,
              ),

              const SizedBox(height: 24),

              // DATE PICKER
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

              // TIME PICKER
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

              // VEHICLE SELECTION
              const Text(
                "Select Vehicle",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              _buildVehicleGrid(),

              const SizedBox(height: 24),

              // DURATION SLIDER
              const Text(
                "Duration (hours)",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              Slider(
                value: _duration,
                min: 1,
                max: 12,
                divisions: 11,
                label: _duration.toStringAsFixed(0),
                activeColor: AppColors.primary,
                onChanged: (v) => setState(() => _duration = v),
              ),
              Center(
                child: Text(
                  "${_duration.toStringAsFixed(0)} hours",
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),

              const SizedBox(height: 30),

              // BOOK NOW BUTTON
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

  // REUSABLE INPUT DECORATION
  InputDecoration _inputDecoration(IconData icon) {
    return InputDecoration(
      prefixIcon: Icon(icon),
      filled: true,
      fillColor: AppColors.surface,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    );
  }

  // VEHICLE GRID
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

  // DATE PICKER
  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 30)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(primary: AppColors.primary),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  // TIME PICKER
  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(primary: AppColors.primary),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) setState(() => _selectedTime = picked);
  }

  // BOOK RIDE
  Future<void> _book() async {
    if (_selectedFrom == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Select From location")));
      return;
    }
    setState(() => _loading = true);

    final price = Pricing.calculateRental(_selectedVehicle, _duration);
    final booking = BookingModel(
      userId: FirebaseAuth.instance.currentUser!.uid,
      type: 'rental',
      vehicleType: _selectedVehicle,
      fromLocation: _selectedFrom!,
      date: _selectedDate,
      time: _selectedTime.format(context),
      duration: '${_duration.toStringAsFixed(0)} hours',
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
