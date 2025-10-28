// lib/src/pages/payment_page.dart
import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/pricing.dart';
import '../models/booking_model.dart';
import 'success_page.dart';

class PaymentPage extends StatefulWidget {
  final BookingModel booking;
  const PaymentPage({required this.booking, super.key});

  @override
  _PaymentPageState createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  String _paymentMethod = 'cash';

  @override
  Widget build(BuildContext context) {
    final distance = widget.booking.type == 'daily'
        ? _estimateDistance(
            widget.booking.fromLocation,
            widget.booking.toLocation!,
          )
        : 0.0;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Payment"),
        backgroundColor: AppColors.primary,
      ),
      body: SafeArea(
        // ← PREVENT OVERFLOW
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Expanded(
                // ← FLEXIBLE LAYOUT
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildSummaryCard(distance),
                      const SizedBox(height: 20),
                      _buildPaymentMethod(),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              _buildPayButton(), // ← FIXED AT BOTTOM
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryCard(double distance) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Booking Summary",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const Divider(height: 24),
            _row("Type", widget.booking.type.toUpperCase()),
            _row("Vehicle", widget.booking.vehicleType.toUpperCase()),
            _row("From", widget.booking.fromLocation),
            if (widget.booking.toLocation != null)
              _row("To", widget.booking.toLocation!),
            if (widget.booking.duration != null)
              _row("Duration", widget.booking.duration!),
            _row(
              "Date",
              "${widget.booking.date.day}/${widget.booking.date.month}/${widget.booking.date.year}",
            ),
            _row("Time", widget.booking.time),
            const Divider(height: 24),
            _row(
              "Base Fare",
              "₹${Pricing.baseFare[widget.booking.vehicleType] ?? 50}",
            ),
            if (widget.booking.type == 'daily')
              _row("Distance", "${distance.toStringAsFixed(1)} km"),
            if (widget.booking.type == 'daily')
              _row("Rate", "₹${Pricing.perKm}/km"),
            if (widget.booking.type == 'rental')
              _row("Rate", "₹${Pricing.perHourRental}/hr"),
            const Divider(height: 24),
            _row(
              "Total",
              "₹${widget.booking.totalAmount.toStringAsFixed(0)}",
              bold: true,
              large: true,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentMethod() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Payment Method",
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        RadioListTile<String>(
          title: const Text("Cash"),
          value: 'cash',
          groupValue: _paymentMethod,
          onChanged: (v) => setState(() => _paymentMethod = v!),
        ),
        RadioListTile<String>(
          title: const Text("Card"),
          value: 'card',
          groupValue: _paymentMethod,
          onChanged: (v) => setState(() => _paymentMethod = v!),
        ),
      ],
    );
  }

  Widget _buildPayButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _pay,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: const Text(
          "PAY NOW",
          style: TextStyle(fontSize: 18, color: Colors.white),
        ),
      ),
    );
  }

  Widget _row(
    String label,
    String value, {
    bool bold = false,
    bool large = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight: bold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontWeight: bold ? FontWeight.bold : FontWeight.w600,
              fontSize: large ? 18 : 16,
              color: large ? AppColors.primary : null,
            ),
          ),
        ],
      ),
    );
  }

  double _estimateDistance(String from, String to) {
    final hash = (from.hashCode + to.hashCode).abs();
    return 5 + (hash % 21);
  }

  void _pay() {
    widget.booking.paymentMethod = _paymentMethod;
    widget.booking.status = 'confirmed';

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          "Paid ₹${widget.booking.totalAmount} via $_paymentMethod",
        ),
      ),
    );

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => SuccessPage(booking: widget.booking)),
    );
  }
}
