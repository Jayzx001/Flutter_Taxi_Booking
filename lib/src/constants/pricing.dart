class Pricing {
  static const Map<String, double> baseFare = {
    'sedan': 50,
    'suv': 80,
    'mini': 40,
    'bike': 25,
    'auto': 30,
  };

  static const double perKm = 12.0;
  static const double perHourRental = 200.0;

  static double calculateDaily(String from, String to, String vehicle) {
    final distance = _estimateDistance(from, to);
    return (baseFare[vehicle] ?? 50) + (distance * perKm);
  }

  static double calculateRental(String vehicle, double hours) {
    return (baseFare[vehicle] ?? 50) + (hours * perHourRental);
  }

  static double _estimateDistance(String from, String to) {
    final hash = (from.hashCode + to.hashCode).abs();
    return 5 + (hash % 21); // 5–25 km
  }
}
