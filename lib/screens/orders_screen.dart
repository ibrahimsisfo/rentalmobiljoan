import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';
import '../models/booking.dart';
import '../widgets/formatters.dart';
import 'car_detail_screen.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> with SingleTickerProviderStateMixin {
  late TabController _tab;

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bookings = context.watch<AppState>().bookings;
    final active = bookings.where((b) => b.status != 'Selesai').toList();
    final history = bookings.where((b) => b.status == 'Selesai').toList();

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 14, 16, 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Pesanan Saya', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.navy)),
                SizedBox(height: 2),
                Text('Pantau status dan riwayat rental Anda', style: TextStyle(fontSize: 12, color: AppColors.textMuted)),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Container(
              decoration: BoxDecoration(color: AppColors.midGrey.withValues(alpha: 0.5), borderRadius: BorderRadius.circular(12)),
              child: TabBar(
                controller: _tab,
                indicatorSize: TabBarIndicatorSize.tab,
                dividerColor: Colors.transparent,
                indicator: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10), boxShadow: [
                  BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 4, offset: const Offset(0, 1)),
                ]),
                labelColor: AppColors.navy,
                unselectedLabelColor: AppColors.textMuted,
                labelStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                padding: const EdgeInsets.all(4),
                tabs: [
                  Tab(text: 'Aktif (${active.length})'),
                  Tab(text: 'Riwayat (${history.length})'),
                ],
              ),
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tab,
              children: [
                _OrderList(bookings: active, emptyTitle: 'Belum ada pesanan aktif', emptySubtitle: 'Pesanan yang sedang berjalan akan muncul di sini.'),
                _OrderList(bookings: history, emptyTitle: 'Belum ada riwayat', emptySubtitle: 'Riwayat rental selesai akan tampil di sini.'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _OrderList extends StatelessWidget {
  final List<Booking> bookings;
  final String emptyTitle;
  final String emptySubtitle;
  const _OrderList({required this.bookings, required this.emptyTitle, required this.emptySubtitle});

  @override
  Widget build(BuildContext context) {
    if (bookings.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(22),
                decoration: const BoxDecoration(color: AppColors.midGrey, shape: BoxShape.circle),
                child: const Icon(Icons.receipt_long_rounded, size: 40, color: AppColors.textMuted),
              ),
              const SizedBox(height: 16),
              Text(emptyTitle, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.navy)),
              const SizedBox(height: 6),
              Text(emptySubtitle, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.textMuted)),
            ],
          ),
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 16),
      itemCount: bookings.length,
      itemBuilder: (context, i) => _OrderCard(booking: bookings[i]),
    );
  }
}

class _OrderCard extends StatelessWidget {
  final Booking booking;
  const _OrderCard({required this.booking});

  Color _statusColor(String status) {
    switch (status) {
      case 'Menunggu': return AppColors.warning;
      case 'Diproses': return Colors.orange;
      case 'Dikonfirmasi': return AppColors.accent;
      case 'Selesai': return AppColors.success;
      default: return AppColors.textMuted;
    }
  }

  @override
  Widget build(BuildContext context) {
    final statusColor = _statusColor(booking.status);
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: AppColors.midGrey)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(booking.id, style: const TextStyle(fontSize: 12, color: AppColors.textMuted, fontWeight: FontWeight.w600)),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(color: statusColor.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(20)),
                child: Text(booking.status, style: TextStyle(color: statusColor, fontSize: 11, fontWeight: FontWeight.w700)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(booking.car.imageUrl, width: 90, height: 72, fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => Container(width: 90, height: 72, color: AppColors.midGrey, child: const Icon(Icons.directions_car, color: AppColors.textMuted))),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(booking.car.name, style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.navy, fontSize: 15)),
                    const SizedBox(height: 2),
                    Text('${booking.car.brand} • ${booking.car.type}', style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
                    const SizedBox(height: 6),
                    Text(formatRupiah(booking.totalPrice), style: const TextStyle(color: AppColors.accent, fontWeight: FontWeight.w800)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: AppColors.softGrey, borderRadius: BorderRadius.circular(12)),
            child: Column(
              children: [
                _infoRow(Icons.calendar_month_rounded, 'Periode', '${formatDate(booking.startDate)} - ${formatDate(booking.endDate)}'),
                const SizedBox(height: 6),
                _infoRow(Icons.schedule_rounded, 'Durasi', '${booking.durationDays} hari'),
                const SizedBox(height: 6),
                _infoRow(Icons.person_outline_rounded, 'Layanan', booking.withDriver ? 'Dengan Sopir' : 'Tanpa Sopir'),
                const SizedBox(height: 6),
                _infoRow(Icons.payments_outlined, 'Pembayaran', '${booking.paymentMethod} • ${booking.paymentStatus}'),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => CarDetailScreen(carId: booking.car.id))),
                  style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 10)),
                  child: const Text('Lihat Mobil'),
                ),
              ),
              if (booking.status != 'Selesai') ...[
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => _showDetail(context, booking),
                    style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 10)),
                    child: const Text('Detail Pesanan'),
                  ),
                ),
              ] else ...[
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => _showDetail(context, booking),
                    style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 10), backgroundColor: AppColors.success),
                    child: const Text('Lihat Detail'),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 15, color: AppColors.textMuted),
        const SizedBox(width: 8),
        SizedBox(width: 74, child: Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textMuted))),
        Expanded(child: Text(value, style: const TextStyle(fontSize: 12, color: AppColors.navy, fontWeight: FontWeight.w600))),
      ],
    );
  }

  void _showDetail(BuildContext context, Booking b) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Detail Pesanan', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.navy)),
              const SizedBox(height: 14),
              _detail('ID Pesanan', b.id),
              _detail('Nama Penyewa', b.customerName),
              _detail('Telepon', b.phone),
              _detail('Alamat', b.address),
              _detail('Mobil', '${b.car.name} (${b.car.brand})'),
              _detail('Periode', '${formatDate(b.startDate)} - ${formatDate(b.endDate)}'),
              _detail('Durasi', '${b.durationDays} hari'),
              _detail('Layanan', b.withDriver ? 'Dengan Sopir' : 'Tanpa Sopir'),
              _detail('Metode Bayar', b.paymentMethod),
              _detail('Status Pembayaran', b.paymentStatus),
              _detail('Status Pesanan', b.status),
              _detail('Total', formatRupiah(b.totalPrice)),
              const SizedBox(height: 10),
              if (b.status != 'Selesai')
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      context.read<AppState>().updateBookingStatus(b.id, 'Selesai', paymentStatus: 'Lunas');
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Pesanan ditandai selesai.')));
                    },
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.success),
                    child: const Text('Tandai Selesai'),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _detail(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 130, child: Text(label, style: const TextStyle(color: AppColors.textMuted))),
          Expanded(child: Text(value, style: const TextStyle(color: AppColors.navy, fontWeight: FontWeight.w600))),
        ],
      ),
    );
  }
}


