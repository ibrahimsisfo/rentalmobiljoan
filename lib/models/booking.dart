import 'car.dart';

class Booking {
  final String id;
  final Car car;
  final String customerName;
  final String phone;
  final String address;
  final DateTime startDate;
  final DateTime endDate;
  final bool withDriver;
  final String paymentMethod;
  final int totalPrice;
  final String status; // Menunggu, Diproses, Dikonfirmasi, Selesai
  final String paymentStatus; // Belum Dibayar, Lunas
  final DateTime createdAt;

  Booking({
    required this.id,
    required this.car,
    required this.customerName,
    required this.phone,
    required this.address,
    required this.startDate,
    required this.endDate,
    required this.withDriver,
    required this.paymentMethod,
    required this.totalPrice,
    required this.status,
    required this.paymentStatus,
    required this.createdAt,
  });

  int get durationDays {
    final d = endDate.difference(startDate).inDays;
    return d <= 0 ? 1 : d;
  }
}


