import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';
import '../models/car.dart';
import '../widgets/formatters.dart';
import 'payment_screen.dart';

class BookingScreen extends StatefulWidget {
  final String carId;
  const BookingScreen({super.key, required this.carId});

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();

  DateTime? _startDate;
  DateTime? _endDate;
  bool _withDriver = false;
  late String _selectedCarId;

  @override
  void initState() {
    super.initState();
    _selectedCarId = widget.carId;
    final app = context.read<AppState>();
    _nameController.text = app.userName;
    _phoneController.text = app.userPhone;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  int get _duration {
    if (_startDate == null || _endDate == null) return 0;
    final d = _endDate!.difference(_startDate!).inDays;
    return d <= 0 ? 1 : d;
  }

  int _total(Car car) {
    final days = _duration == 0 ? 1 : _duration;
    final driverFee = _withDriver ? 150000 * days : 0;
    return (car.pricePerDay * days) + driverFee;
  }

  Future<void> _pickStart() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate ?? now,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: DateTime(now.year + 2),
      helpText: 'Pilih Tanggal Mulai',
    );
    if (picked != null) {
      setState(() {
        _startDate = picked;
        if (_endDate != null && !_endDate!.isAfter(_startDate!)) {
          _endDate = null;
        }
      });
    }
  }

  Future<void> _pickEnd() async {
    final base = _startDate ?? DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _endDate ?? base.add(const Duration(days: 1)),
      firstDate: base.add(const Duration(days: 1)),
      lastDate: DateTime(base.year + 2),
      helpText: 'Pilih Tanggal Pengembalian',
    );
    if (picked != null) {
      setState(() => _endDate = picked);
    }
  }

  void _submit(List<Car> cars) {
    if (!_formKey.currentState!.validate()) return;
    if (_startDate == null || _endDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Silakan pilih tanggal mulai dan pengembalian.')),
      );
      return;
    }
    final car = cars.firstWhere((c) => c.id == _selectedCarId);
    if (!car.available) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Mobil ini sedang tidak tersedia.')),
      );
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PaymentScreen(
          car: car,
          customerName: _nameController.text.trim(),
          phone: _phoneController.text.trim(),
          address: _addressController.text.trim(),
          startDate: _startDate!,
          endDate: _endDate!,
          withDriver: _withDriver,
          totalPrice: _total(car),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final cars = app.cars;
    final selectedCar = cars.firstWhere((c) => c.id == _selectedCarId);
    final duration = _duration;
    final driverFee = _withDriver ? 150000 * (duration == 0 ? 1 : duration) : 0;
    final total = _total(selectedCar);

    return Scaffold(
      appBar: AppBar(title: const Text('Form Pemesanan')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _sectionCard(
                title: 'Data Penyewa',
                icon: Icons.person_rounded,
                child: Column(
                  children: [
                    TextFormField(
                      controller: _nameController,
                      decoration: const InputDecoration(labelText: 'Nama Lengkap', prefixIcon: Icon(Icons.badge_outlined)),
                      validator: (v) => (v == null || v.trim().isEmpty) ? 'Nama wajib diisi' : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(labelText: 'Nomor Telepon', prefixIcon: Icon(Icons.phone_outlined)),
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) return 'Nomor telepon wajib diisi';
                        if (v.trim().length < 10) return 'Nomor telepon tidak valid';
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _addressController,
                      maxLines: 2,
                      decoration: const InputDecoration(labelText: 'Alamat', prefixIcon: Icon(Icons.location_on_outlined), alignLabelWithHint: true),
                      validator: (v) => (v == null || v.trim().isEmpty) ? 'Alamat wajib diisi' : null,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              _sectionCard(
                title: 'Detail Rental',
                icon: Icons.directions_car_rounded,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    DropdownButtonFormField<String>(
                      initialValue: _selectedCarId,
                      decoration: const InputDecoration(labelText: 'Pilih Mobil', prefixIcon: Icon(Icons.car_rental_rounded)),
                      items: cars.map((c) => DropdownMenuItem(
                        value: c.id,
                        child: Text('${c.name} (${formatRupiah(c.pricePerDay)}/hari)', overflow: TextOverflow.ellipsis),
                      )).toList(),
                      onChanged: (v) { if (v != null) setState(() => _selectedCarId = v); },
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(child: _dateField('Tanggal Mulai', _startDate, _pickStart)),
                        const SizedBox(width: 10),
                        Expanded(child: _dateField('Tanggal Kembali', _endDate, _pickEnd)),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(color: AppColors.softGrey, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.midGrey)),
                      child: Row(
                        children: [
                          const Icon(Icons.schedule_rounded, color: AppColors.navy),
                          const SizedBox(width: 10),
                          const Text('Durasi Sewa', style: TextStyle(color: AppColors.textMuted)),
                          const Spacer(),
                          Text(duration == 0 ? '- (pilih tanggal)' : '$duration hari',
                              style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.navy)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text('Layanan', style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.navy)),
                    const SizedBox(height: 6),
                    _driverOption(false, 'Lepas Kunci (Tanpa Sopir)', 'Anda mengemudi sendiri', 0),
                    const SizedBox(height: 8),
                    _driverOption(true, 'Dengan Sopir', 'Sopir profesional siap mengantar', 150000),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              _sectionCard(
                title: 'Ringkasan Biaya',
                icon: Icons.receipt_long_rounded,
                child: Column(
                  children: [
                    _costRow('Harga sewa (${duration == 0 ? 1 : duration} hari)', formatRupiah(selectedCar.pricePerDay * (duration == 0 ? 1 : duration))),
                    const SizedBox(height: 8),
                    _costRow('Biaya sopir', _withDriver ? formatRupiah(driverFee) : 'Rp 0'),
                    const Padding(padding: EdgeInsets.symmetric(vertical: 10), child: Divider(height: 1)),
                    _costRow('Total', formatRupiah(total), bold: true, valueColor: AppColors.accent),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => _submit(cars),
                  style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
                  child: const Text('Lanjut ke Pembayaran'),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionCard({required String title, required IconData icon, required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: AppColors.midGrey)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppColors.navy, size: 20),
              const SizedBox(width: 8),
              Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.navy)),
            ],
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }

  Widget _dateField(String label, DateTime? value, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: const Icon(Icons.calendar_today_rounded, size: 18),
        ),
        child: Text(
          value == null ? 'Pilih tanggal' : formatDateShort(value),
          style: TextStyle(color: value == null ? AppColors.textMuted : AppColors.navy, fontSize: 14),
        ),
      ),
    );
  }

  Widget _driverOption(bool value, String title, String subtitle, int feePerDay) {
    final selected = _withDriver == value;
    return InkWell(
      onTap: () => setState(() => _withDriver = value),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: selected ? AppColors.navy.withValues(alpha: 0.04) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: selected ? AppColors.navy : AppColors.midGrey, width: selected ? 1.4 : 1),
        ),
        child: Row(
          children: [
            Icon(selected ? Icons.radio_button_checked : Icons.radio_button_off, color: selected ? AppColors.navy : AppColors.textMuted),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.navy, fontSize: 13)),
                  const SizedBox(height: 2),
                  Text(subtitle, style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
                ],
              ),
            ),
            if (feePerDay > 0)
              Text('+${formatRupiah(feePerDay)}/hr', style: const TextStyle(fontSize: 11, color: AppColors.accent, fontWeight: FontWeight.w700)),
          ],
        ),
      ),
    );
  }

  Widget _costRow(String label, String value, {bool bold = false, Color? valueColor}) {
    return Row(
      children: [
        Expanded(child: Text(label, style: TextStyle(color: bold ? AppColors.navy : AppColors.textMuted, fontWeight: bold ? FontWeight.w700 : FontWeight.w500))),
        Text(value, style: TextStyle(fontWeight: bold ? FontWeight.w800 : FontWeight.w700, color: valueColor ?? AppColors.navy, fontSize: bold ? 16 : 14)),
      ],
    );
  }
}


