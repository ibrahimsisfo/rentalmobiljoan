import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';
import '../widgets/formatters.dart';
import 'car_detail_screen.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final favs = app.favoriteCars;

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 14, 16, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Favorit', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.navy)),
                SizedBox(height: 2),
                Text('Mobil yang Anda simpan untuk nanti', style: TextStyle(fontSize: 12, color: AppColors.textMuted)),
              ],
            ),
          ),
          Expanded(
            child: favs.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(22),
                            decoration: const BoxDecoration(color: AppColors.midGrey, shape: BoxShape.circle),
                            child: const Icon(Icons.favorite_border_rounded, size: 40, color: AppColors.textMuted),
                          ),
                          const SizedBox(height: 16),
                          const Text('Belum ada favorit', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.navy)),
                          const SizedBox(height: 6),
                          const Text('Ketuk ikon hati pada mobil untuk menyimpannya di sini.', textAlign: TextAlign.center, style: TextStyle(color: AppColors.textMuted)),
                        ],
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    itemCount: favs.length,
                    itemBuilder: (context, i) {
                      final car = favs[i];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 14),
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: AppColors.midGrey)),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(18),
                          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => CarDetailScreen(carId: car.id))),
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Row(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(14),
                                  child: Image.network(car.imageUrl, width: 110, height: 96, fit: BoxFit.cover,
                                      errorBuilder: (_, _, _) => Container(width: 110, height: 96, color: AppColors.midGrey)),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(child: Text(car.name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: AppColors.navy))),
                                          IconButton(
                                            onPressed: () => context.read<AppState>().toggleFavorite(car.id),
                                            icon: const Icon(Icons.favorite_rounded, color: Colors.redAccent),
                                            padding: EdgeInsets.zero,
                                            constraints: const BoxConstraints(),
                                          ),
                                        ],
                                      ),
                                      Text('${car.brand} • ${car.type}', style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
                                      const SizedBox(height: 8),
                                      Row(
                                        children: [
                                          const Icon(Icons.star_rounded, size: 15, color: Color(0xFFFFB800)),
                                          const SizedBox(width: 4),
                                          Text('${car.rating}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                                          const Spacer(),
                                          Text(formatRupiah(car.pricePerDay), style: const TextStyle(color: AppColors.accent, fontWeight: FontWeight.w800, fontSize: 13)),
                                          const Text('/hari', style: TextStyle(color: AppColors.textMuted, fontSize: 11)),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}


