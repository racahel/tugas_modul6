class BookingModel {
  final String carName;
  final String customerName;
  final DateTime startDate;
  final DateTime endDate;
  final double totalPrice;
  String status;
  String paymentStatus;

  BookingModel({
    required this.carName,
    required this.customerName,
    required this.startDate,
    required this.endDate,
    required this.totalPrice,
    this.status = 'Pending',
    this.paymentStatus = 'Waiting',
  });
}