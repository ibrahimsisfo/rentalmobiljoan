import 'package:material_ui/material_ui.dart';
import '../models/booking.dart';
import '../models/car.dart';
import '../data/car_data.dart';

class AppState extends ChangeNotifier {
  final List<Car> _cars = List<Car>.from(demoCars);
  final List<Booking> _bookings = [];
  final Set<String> _favoriteIds = {};

  String _userName = 'Budi Santoso';
  String _userEmail = 'budi.santoso@email.com';
  String _userPhone = '0812-3456-7890';

  List<Car> get cars => List.unmodifiable(_cars);
  List<Booking> get bookings => List.unmodifiable(_bookings.reversed);
  Set<String> get favoriteIds => _favoriteIds;

  String get userName => _userName;
  String get userEmail => _userEmail;
  String get userPhone => _userPhone;

  Car getCarById(String id) => _cars.firstWhere((c) => c.id == id);

  bool isFavorite(String carId) => _favoriteIds.contains(carId);

  void toggleFavorite(String carId) {
    if (_favoriteIds.contains(carId)) {
      _favoriteIds.remove(carId);
    } else {
      _favoriteIds.add(carId);
    }
    notifyListeners();
  }

  List<Car> get favoriteCars =>
      _cars.where((c) => _favoriteIds.contains(c.id)).toList();

  void addBooking(Booking booking) {
    _bookings.add(booking);
    notifyListeners();
  }

  void updateBookingStatus(String id, String status, {String? paymentStatus}) {
    final idx = _bookings.indexWhere((b) => b.id == id);
    if (idx == -1) return;
    final old = _bookings[idx];
    _bookings[idx] = Booking(
      id: old.id,
      car: old.car,
      customerName: old.customerName,
      phone: old.phone,
      address: old.address,
      startDate: old.startDate,
      endDate: old.endDate,
      withDriver: old.withDriver,
      paymentMethod: old.paymentMethod,
      totalPrice: old.totalPrice,
      status: status,
      paymentStatus: paymentStatus ?? old.paymentStatus,
      createdAt: old.createdAt,
    );
    notifyListeners();
  }

  void updateProfile({required String name, required String email, required String phone}) {
    _userName = name;
    _userEmail = email;
    _userPhone = phone;
    notifyListeners();
  }
}


