import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';
import '../widgets/formatters.dart';
import 'booking_screen.dart';

class CarDetailScreen extends StatelessWidget {
  final String carId;
  const CarDetailScreen({super.key, required this.carId});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final car = app.getCarById(carId);
    final fav = app.isFavorite(car.id);

    return Scaffold(
      backgroundColor: Colors.white,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 300,
            pinned: true,
            backgroundColor: AppColors.navy,
            foregroundColor: Colors.white,
            leading: Padding(
              padding: const EdgeInsets.all(8),
              child: CircleAvatar(
                backgroundColor: Colors.white,
                child: IconButton(
                  icon: const Icon(Icons.arrow_back_rounded, color: AppColors.navy),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: CircleAvatar(
                  backgroundColor: Colors.white,
                  child: IconButton(
                    icon: Icon(fav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                        color: fav ? Colors.redAccent : AppColors.navy),
                    onPressed: () => context.read<AppState>().toggleFavorite(car.id),
                  ),
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
                    car.imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => Container(
                      color: AppColors.midGrey,
                      child: const Icon(Icons.directions_car, size: 80, color: AppColors.textMuted),
                    ),
                  ),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.black26, Colors.transparent, Colors.black26],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 120),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(car.name, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: AppColors.navy)),
                            const SizedBox(height: 4),
                            Text('${car.brand} • ${car.type}', style: const TextStyle(color: AppColors.textMuted, fontSize: 14)),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(formatRupiah(car.pricePerDay),
                              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.accent)),
                          const Text('/hari', style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _statusPill(car.available),
                      const SizedBox(width: 10),
                      _stockPill(car.stock),
                      const Spacer(),
                      const Icon(Icons.star_rounded, color: Color(0xFFFFB800), size: 20),
                      const SizedBox(width: 4),
                      Text('${car.rating}', style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.navy)),
                      Text(' (${car.reviewCount})', style: const TextStyle(color: AppColors.textMuted, fontSize: 13)),
                    ],
                  ),
                  const SizedBox(height: 20),
                  const Text('Spesifikasi', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.navy)),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(child: _specCard(Icons.event_seat_rounded, 'Kapasitas', '${car.seats} Orang')),
                      const SizedBox(width: 10),
                      Expanded(child: _specCard(Icons.settings_rounded, 'Transmisi', car.transmission)),
                      const SizedBox(width: 10),
                      Expanded(child: _specCard(Icons.local_gas_station_rounded, 'Bahan Bakar', car.fuel)),
                    ],
                  ),
                  const SizedBox(height: 20),
                  const Text('Deskripsi', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.navy)),
                  const SizedBox(height: 8),
                  Text(car.description, style: const TextStyle(color: AppColors.textMuted, height: 1.6, fontSize: 14)),
                  const SizedBox(height: 20),
                  const Text('Fasilitas', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.navy)),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: car.facilities.map((f) => Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: AppColors.softGrey,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.midGrey),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.check_circle_rounded, size: 16, color: AppColors.success),
                          const SizedBox(width: 6),
                          Text(f, style: const TextStyle(fontSize: 12, color: AppColors.navy, fontWeight: FontWeight.w600)),
                        ],
                      ),
                    )).toList(),
                  ),
                  const SizedBox(height: 20),
                  const Text('Ulasan Pengguna', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.navy)),
                  const SizedBox(height: 12),
                  _reviewTile('Andi Pratama', 'Mobil bersih dan nyaman. Proses sewa cepat, sangat memuaskan!', 5),
                  const SizedBox(height: 10),
                  _reviewTile('Siti Rahma', 'Kondisi mobil prima, sesuai deskripsi. Recommended.', 4),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: AppColors.midGrey)),
        ),
        child: SafeArea(
          top: false,
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Harga Sewa', style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
                    const SizedBox(height: 2),
                    RichText(
                      text: TextSpan(
                        children: [
                          TextSpan(text: formatRupiah(car.pricePerDay), style: const TextStyle(color: AppColors.navy, fontWeight: FontWeight.w800, fontSize: 18)),
                          const TextSpan(text: ' /hari', style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: car.available
                      ? () => Navigator.push(context, MaterialPageRoute(builder: (_) => BookingScreen(carId: car.id)))
                      : null,
                  style: ElevatedButton.styleFrom(
                    disabledBackgroundColor: AppColors.midGrey,
                    disabledForegroundColor: AppColors.textMuted,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: Text(car.available ? 'Sewa Sekarang' : 'Tidak Tersedia'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _statusPill(bool available) {
    final color = available ? AppColors.success : Colors.redAccent;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(20)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.circle, size: 8, color: color),
          const SizedBox(width: 6),
          Text(available ? 'Tersedia' : 'Tidak Tersedia', style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _stockPill(int stock) {
    final color = stock > 0 ? AppColors.navy : Colors.redAccent;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(20)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.inventory_2_rounded, size: 13, color: color),
          const SizedBox(width: 6),
          Text('Stok: $stock', style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _specCard(IconData icon, String label, String value) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.softGrey,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.midGrey),
      ),
      child: Column(
        children: [
          Icon(icon, color: AppColors.navy, size: 22),
          const SizedBox(height: 8),
          Text(label, style: const TextStyle(fontSize: 10, color: AppColors.textMuted)),
          const SizedBox(height: 2),
          Text(value, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.navy)),
        ],
      ),
    );
  }

  Widget _reviewTile(String name, String text, int stars) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.softGrey,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.midGrey),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: AppColors.navy.withValues(alpha: 0.1),
                child: Text(name[0], style: const TextStyle(color: AppColors.navy, fontWeight: FontWeight.w700)),
              ),
              const SizedBox(width: 10),
              Expanded(child: Text(name, style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.navy))),
              Row(children: List.generate(5, (i) => Icon(Icons.star_rounded, size: 14, color: i < stars ? const Color(0xFFFFB800) : AppColors.midGrey))),
            ],
          ),
          const SizedBox(height: 8),
          Text(text, style: const TextStyle(color: AppColors.textMuted, fontSize: 13, height: 1.4)),
        ],
      ),
    );
  }
}


