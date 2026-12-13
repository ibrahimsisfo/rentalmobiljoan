import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';
import '../models/car.dart';
import '../widgets/formatters.dart';
import 'car_detail_screen.dart';

class CarListScreen extends StatefulWidget {
  final String? initialCategory;
  final String initialQuery;
  const CarListScreen({super.key, this.initialCategory, this.initialQuery = ''});

  @override
  State<CarListScreen> createState() => _CarListScreenState();
}

class _CarListScreenState extends State<CarListScreen> {
  late TextEditingController _searchController;
  String _category = 'Semua';
  String _sort = 'Populer';
  RangeValues _priceRange = const RangeValues(0, 1000000);

  final _categories = const ['Semua', 'SUV', 'MPV', 'Sedan', 'Hatchback'];
  final _sorts = const ['Populer', 'Harga Terendah', 'Harga Tertinggi', 'Rating'];

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(text: widget.initialQuery);
    if (widget.initialCategory != null && _categories.contains(widget.initialCategory)) {
      _category = widget.initialCategory!;
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Car> _filtered(List<Car> cars) {
    final q = _searchController.text.trim().toLowerCase();
    var list = cars.where((c) {
      final matchQuery = q.isEmpty ||
          c.name.toLowerCase().contains(q) ||
          c.brand.toLowerCase().contains(q) ||
          c.type.toLowerCase().contains(q);
      final matchCat = _category == 'Semua' || c.type == _category;
      final matchPrice = c.pricePerDay >= _priceRange.start && c.pricePerDay <= _priceRange.end;
      return matchQuery && matchCat && matchPrice;
    }).toList();

    switch (_sort) {
      case 'Harga Terendah':
        list.sort((a, b) => a.pricePerDay.compareTo(b.pricePerDay));
        break;
      case 'Harga Tertinggi':
        list.sort((a, b) => b.pricePerDay.compareTo(a.pricePerDay));
        break;
      case 'Rating':
        list.sort((a, b) => b.rating.compareTo(a.rating));
        break;
      default:
        list.sort((a, b) => b.reviewCount.compareTo(a.reviewCount));
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final cars = _filtered(app.cars);

    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
            child: Row(
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Daftar Mobil', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.navy)),
                      SizedBox(height: 2),
                      Text('Temukan mobil yang sesuai kebutuhan Anda', style: TextStyle(fontSize: 12, color: AppColors.textMuted)),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(color: AppColors.navy.withValues(alpha: 0.06), borderRadius: BorderRadius.circular(10)),
                  child: Text('${cars.length} mobil', style: const TextStyle(color: AppColors.navy, fontWeight: FontWeight.w700, fontSize: 12)),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: TextField(
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Cari nama atau merek mobil...',
                prefixIcon: const Icon(Icons.search_rounded, color: AppColors.textMuted),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.close, size: 18),
                        onPressed: () {
                          _searchController.clear();
                          setState(() {});
                        },
                      )
                    : null,
              ),
            ),
          ),
          SizedBox(
            height: 42,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemBuilder: (context, i) {
                final c = _categories[i];
                final selected = c == _category;
                return ChoiceChip(
                  label: Text(c),
                  selected: selected,
                  onSelected: (_) => setState(() => _category = c),
                  selectedColor: AppColors.navy,
                  labelStyle: TextStyle(color: selected ? Colors.white : AppColors.navy, fontWeight: FontWeight.w600, fontSize: 12),
                  backgroundColor: Colors.white,
                  side: BorderSide(color: selected ? AppColors.navy : AppColors.midGrey),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  showCheckmark: false,
                );
              },
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemCount: _categories.length,
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
            child: Row(
              children: [
                const Icon(Icons.tune_rounded, size: 18, color: AppColors.textMuted),
                const SizedBox(width: 6),
                const Text('Urutkan:', style: TextStyle(fontSize: 12, color: AppColors.textMuted)),
                const SizedBox(width: 8),
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: _sorts.map((s) {
                        final active = s == _sort;
                        return Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: GestureDetector(
                            onTap: () => setState(() => _sort = s),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(
                                color: active ? AppColors.navy.withValues(alpha: 0.08) : Colors.transparent,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(s, style: TextStyle(fontSize: 12, fontWeight: active ? FontWeight.w700 : FontWeight.w500, color: active ? AppColors.navy : AppColors.textMuted)),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
                IconButton(
                  onPressed: _openFilter,
                  icon: const Icon(Icons.filter_list_rounded, color: AppColors.navy),
                  tooltip: 'Filter harga',
                ),
              ],
            ),
          ),
          Expanded(
            child: cars.isEmpty
                ? _emptyState()
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 16),
                    itemCount: cars.length,
                    itemBuilder: (context, i) => _CarListCard(car: cars[i]),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _emptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(color: AppColors.midGrey, shape: BoxShape.circle),
              child: const Icon(Icons.search_off_rounded, size: 42, color: AppColors.textMuted),
            ),
            const SizedBox(height: 16),
            const Text('Mobil tidak ditemukan', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.navy)),
            const SizedBox(height: 6),
            const Text('Coba ubah kata kunci atau filter pencarian Anda.', textAlign: TextAlign.center, style: TextStyle(color: AppColors.textMuted)),
          ],
        ),
      ),
    );
  }

  void _openFilter() {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) {
        var temp = _priceRange;
        return StatefulBuilder(builder: (context, setModal) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Filter Harga per Hari', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.navy)),
                const SizedBox(height: 6),
                Text('${formatRupiah(temp.start.round())} - ${formatRupiah(temp.end.round())}',
                    style: const TextStyle(color: AppColors.textMuted, fontWeight: FontWeight.w600)),
                RangeSlider(
                  values: temp,
                  min: 0,
                  max: 1000000,
                  divisions: 20,
                  activeColor: AppColors.navy,
                  labels: RangeLabels(formatRupiah(temp.start.round()), formatRupiah(temp.end.round())),
                  onChanged: (v) => setModal(() => temp = v),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          setState(() => _priceRange = const RangeValues(0, 1000000));
                          Navigator.pop(context);
                        },
                        child: const Text('Reset'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          setState(() => _priceRange = temp);
                          Navigator.pop(context);
                        },
                        child: const Text('Terapkan'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        });
      },
    );
  }
}

class _CarListCard extends StatelessWidget {
  final Car car;
  const _CarListCard({required this.car});

  @override
  Widget build(BuildContext context) {
    final fav = context.watch<AppState>().isFavorite(car.id);
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.midGrey),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => CarDetailScreen(carId: car.id))),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Image.network(
                  car.imageUrl,
                  width: 120,
                  height: 110,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => Container(
                    width: 120, height: 110, color: AppColors.midGrey,
                    child: const Icon(Icons.directions_car, color: AppColors.textMuted, size: 36),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(car.name, maxLines: 1, overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: AppColors.navy)),
                        ),
                        GestureDetector(
                          onTap: () => context.read<AppState>().toggleFavorite(car.id),
                          child: Icon(fav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                              color: fav ? Colors.redAccent : AppColors.textMuted, size: 20),
                        ),
                      ],
                    ),
                    Text('${car.brand} • ${car.type}', style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        _spec(Icons.event_seat_rounded, '${car.seats} kursi'),
                        _spec(Icons.settings_rounded, car.transmission),
                        _spec(Icons.inventory_2_rounded, 'Stok ${car.stock}'),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.star_rounded, size: 15, color: Color(0xFFFFB800)),
                        const SizedBox(width: 3),
                        Text('${car.rating}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.navy)),
                        const SizedBox(width: 8),
                        _statusBadge(car.available),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: RichText(
                            text: TextSpan(
                              children: [
                                TextSpan(text: formatRupiah(car.pricePerDay),
                                    style: const TextStyle(color: AppColors.accent, fontWeight: FontWeight.w800, fontSize: 13)),
                                const TextSpan(text: '/hari', style: TextStyle(color: AppColors.textMuted, fontSize: 11)),
                              ],
                            ),
                          ),
                        ),
                        SizedBox(
                          height: 34,
                          child: ElevatedButton(
                            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => CarDetailScreen(carId: car.id))),
                            style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 12), textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                            child: const Text('Lihat Detail'),
                          ),
                        ),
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
  }

  Widget _spec(IconData icon, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: AppColors.textMuted),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
      ],
    );
  }

  Widget _statusBadge(bool available) {
    final color = available ? AppColors.success : Colors.redAccent;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
      child: Text(available ? 'Tersedia' : 'Tidak tersedia',
          style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w700)),
    );
  }
}


