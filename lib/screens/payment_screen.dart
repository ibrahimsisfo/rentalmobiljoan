import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../models/booking.dart';
import '../models/car.dart';
import '../state/app_state.dart';
import '../widgets/formatters.dart';

class PaymentScreen extends StatefulWidget {
  final Car car;
  final String customerName;
  final String phone;
  final String address;
  final DateTime startDate;
  final DateTime endDate;
  final bool withDriver;
  final int totalPrice;

  const PaymentScreen({
    super.key,
    required this.car,
    required this.customerName,
    required this.phone,
    required this.address,
    required this.startDate,
    required this.endDate,
    required this.withDriver,
    required this.totalPrice,
  });

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  String _method = 'Transfer Bank';
  bool _processing = false;

  int get _duration {
    final d = widget.endDate.difference(widget.startDate).inDays;
    return d <= 0 ? 1 : d;
  }

  int get _driverFee => widget.withDriver ? 150000 * _duration : 0;

  Future<void> _confirm() async {
    setState(() => _processing = true);
    await Future.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;
    final app = context.read<AppState>();
    final booking = Booking(
      id: 'RC${DateTime.now().millisecondsSinceEpoch}',
      car: widget.car,
      customerName: widget.customerName,
      phone: widget.phone,
      address: widget.address,
      startDate: widget.startDate,
      endDate: widget.endDate,
      withDriver: widget.withDriver,
      paymentMethod: _method,
      totalPrice: widget.totalPrice,
      status: 'Dikonfirmasi',
      paymentStatus: 'Lunas',
      createdAt: DateTime.now(),
    );
    app.addBooking(booking);
    setState(() => _processing = false);
    if (!mounted) return;
    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          contentPadding: const EdgeInsets.fromLTRB(24, 28, 24, 12),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: AppColors.success.withValues(alpha: 0.12), shape: BoxShape.circle),
                child: const Icon(Icons.check_circle_rounded, color: AppColors.success, size: 48),
              ),
              const SizedBox(height: 16),
              const Text('Pemesanan Berhasil!', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.navy)),
              const SizedBox(height: 8),
              Text(
                'Pesanan ${booking.id} telah dikonfirmasi. Detail dapat dilihat di menu Pesanan Saya.',
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.textMuted, height: 1.4),
              ),
            ],
          ),
          actions: [
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Lihat Status'),
              ),
            ),
          ],
        );
      },
    );
    if (!mounted) return;
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Pembayaran')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _card(
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(widget.car.imageUrl, width: 96, height: 76, fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => Container(width: 96, height: 76, color: AppColors.midGrey)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(widget.car.name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: AppColors.navy)),
                        const SizedBox(height: 4),
                        Text('${widget.car.brand} • ${widget.car.type}', style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
                        const SizedBox(height: 6),
                        Text('${formatRupiah(widget.car.pricePerDay)}/hari', style: const TextStyle(color: AppColors.accent, fontWeight: FontWeight.w700)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            _card(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Ringkasan Pemesanan', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.navy)),
                  const SizedBox(height: 14),
                  _row('Nama Penyewa', widget.customerName),
                  _row('Nomor Telepon', widget.phone),
                  _row('Alamat', widget.address),
                  const Divider(height: 20),
                  _row('Tanggal Pengambilan', formatDate(widget.startDate)),
                  _row('Tanggal Pengembalian', formatDate(widget.endDate)),
                  _row('Durasi Rental', '$_duration hari'),
                  _row('Layanan', widget.withDriver ? 'Dengan Sopir' : 'Tanpa Sopir (Lepas Kunci)'),
                ],
              ),
            ),
            const SizedBox(height: 14),
            _card(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Rincian Biaya', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.navy)),
                  const SizedBox(height: 14),
                  _row('Harga per hari', formatRupiah(widget.car.pricePerDay)),
                  _row('Biaya sewa ($_duration hari)', formatRupiah(widget.car.pricePerDay * _duration)),
                  _row('Biaya sopir', _driverFee > 0 ? formatRupiah(_driverFee) : 'Rp 0'),
                  const Divider(height: 20),
                  Row(
                    children: [
                      const Expanded(child: Text('Total Pembayaran', style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.navy, fontSize: 15))),
                      Text(formatRupiah(widget.totalPrice), style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.accent, fontSize: 18)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            _card(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Metode Pembayaran (Simulasi)', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.navy)),
                  const SizedBox(height: 10),
                  _methodTile('Transfer Bank', Icons.account_balance_rounded, 'BCA / BNI / Mandiri'),
                  _methodTile('E-Wallet', Icons.account_balance_wallet_rounded, 'GoPay / OVO / Dana'),
                  _methodTile('Kartu Kredit/Debit', Icons.credit_card_rounded, 'Visa / Mastercard'),
                  _methodTile('Bayar di Tempat', Icons.payments_rounded, 'Bayar saat pengambilan mobil'),
                ],
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _processing ? null : _confirm,
                style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
                child: _processing
                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Text('Konfirmasi Pesanan'),
              ),
            ),
            const SizedBox(height: 10),
            const Center(
              child: Text('Dengan mengonfirmasi, Anda menyetujui syarat & ketentuan RentCar.',
                  textAlign: TextAlign.center, style: TextStyle(color: AppColors.textMuted, fontSize: 11)),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _card({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: AppColors.midGrey)),
      child: child,
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 130, child: Text(label, style: const TextStyle(color: AppColors.textMuted, fontSize: 13))),
          Expanded(child: Text(value, style: const TextStyle(color: AppColors.navy, fontWeight: FontWeight.w600, fontSize: 13))),
        ],
      ),
    );
  }

  Widget _methodTile(String value, IconData icon, String subtitle) {
    final selected = _method == value;
    return InkWell(
      onTap: () => setState(() => _method = value),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: selected ? AppColors.navy.withValues(alpha: 0.04) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: selected ? AppColors.navy : AppColors.midGrey, width: selected ? 1.3 : 1),
        ),
        child: Row(
          children: [
            Icon(icon, color: AppColors.navy),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(value, style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.navy)),
                  Text(subtitle, style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
                ],
              ),
            ),
            Icon(selected ? Icons.radio_button_checked : Icons.radio_button_off, color: selected ? AppColors.navy : AppColors.textMuted),
          ],
        ),
      ),
    );
  }
}


