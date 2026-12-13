import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';
import '../models/car.dart';
import '../widgets/formatters.dart';
import 'car_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  final VoidCallback onSeeAll;
  final void Function(String category) onCategoryTap;
  final void Function(String query) onSearch;
  final VoidCallback onOpenFavorites;
  final VoidCallback onOpenProfile;
  final VoidCallback onOpenNotifications;

  const HomeScreen({
    super.key,
    required this.onSeeAll,
    required this.onCategoryTap,
    required this.onSearch,
    required this.onOpenFavorites,
    required this.onOpenProfile,
    required this.onOpenNotifications,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchController = TextEditingController();
  final _pageController = PageController(viewportFraction: 0.92);
  int _bannerIndex = 0;

  final _banners = const [
    _BannerData(
      title: 'Sewa Mobil Nyaman\nUntuk Setiap Perjalanan',
      subtitle: 'Pilihan mobil terbaik, harga transparan.',
      tag: 'Promo Spesial',
      image: 'https://images.unsplash.com/photo-1503376780353-7e6692767b70?auto=format&fit=crop&w=1200&q=80',
    ),
    _BannerData(
      title: 'Diskon 20% Rental\nAkhir Pekan',
      subtitle: 'Nikmati perjalanan keluarga lebih hemat.',
      tag: 'Weekend Deal',
      image: 'https://images.unsplash.com/photo-1494976388531-d1058494cdd8?auto=format&fit=crop&w=1200&q=80',
    ),
    _BannerData(
      title: 'Mobil Premium\nSiap Antar Anda',
      subtitle: 'Layanan dengan sopir profesional tersedia.',
      tag: 'Premium',
      image: 'https://images.unsplash.com/photo-1617469767053-d3b523a0b982?auto=format&fit=crop&w=1200&q=80',
    ),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final popular = app.cars.take(4).toList();

    return SafeArea(
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(child: _buildHeader(context)),
          SliverToBoxAdapter(child: _buildSearch()),
          SliverToBoxAdapter(child: _buildBanner()),
          SliverToBoxAdapter(child: _buildCategories()),
          SliverToBoxAdapter(
            child: _sectionTitle('Mobil Populer', action: 'Lihat Semua', onTap: widget.onSeeAll),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverGrid(
              delegate: SliverChildBuilderDelegate(
                (context, i) => _PopularCarCard(car: popular[i]),
                childCount: popular.length,
              ),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 0.72,
              ),
            ),
          ),
          SliverToBoxAdapter(child: _buildPromoSection()),
          const SliverToBoxAdapter(child: SizedBox(height: 24)),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.navy,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.directions_car_filled_rounded, color: Colors.white, size: 24),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('RentCar', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.navy, letterSpacing: -0.3)),
                Text('Sewa mobil mudah & cepat', style: TextStyle(fontSize: 12, color: AppColors.textMuted)),
              ],
            ),
          ),
          _circleIcon(Icons.notifications_none_rounded, widget.onOpenNotifications),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: widget.onOpenProfile,
            child: const CircleAvatar(
              radius: 20,
              backgroundColor: AppColors.midGrey,
              backgroundImage: NetworkImage('https://images.unsplash.com/photo-1500648767791-00dcc994a43e?auto=format&fit=crop&w=200&q=80'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _circleIcon(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.midGrey),
        ),
        child: Icon(icon, color: AppColors.navy),
      ),
    );
  }

  Widget _buildSearch() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _searchController,
              textInputAction: TextInputAction.search,
              onSubmitted: (v) => widget.onSearch(v.trim()),
              decoration: InputDecoration(
                hintText: 'Cari mobil impian Anda...',
                hintStyle: const TextStyle(color: AppColors.textMuted, fontSize: 14),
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
              onChanged: (_) => setState(() {}),
            ),
          ),
          const SizedBox(width: 10),
          SizedBox(
            height: 50,
            width: 50,
            child: ElevatedButton(
              onPressed: () => widget.onSearch(_searchController.text.trim()),
              style: ElevatedButton.styleFrom(padding: EdgeInsets.zero),
              child: const Icon(Icons.tune_rounded),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBanner() {
    return Column(
      children: [
        const SizedBox(height: 10),
        SizedBox(
          height: 170,
          child: PageView.builder(
            controller: _pageController,
            itemCount: _banners.length,
            onPageChanged: (i) => setState(() => _bannerIndex = i),
            itemBuilder: (context, i) => _BannerCard(data: _banners[i]),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(_banners.length, (i) {
            final active = i == _bannerIndex;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              margin: const EdgeInsets.symmetric(horizontal: 3),
              height: 6,
              width: active ? 20 : 6,
              decoration: BoxDecoration(
                color: active ? AppColors.navy : AppColors.midGrey,
                borderRadius: BorderRadius.circular(10),
              ),
            );
          }),
        ),
      ],
    );
  }

  Widget _buildCategories() {
    final items = const [
      _Cat('SUV', Icons.terrain_rounded),
      _Cat('MPV', Icons.airport_shuttle_rounded),
      _Cat('Sedan', Icons.directions_car_rounded),
      _Cat('Hatchback', Icons.electric_car_rounded),
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Kategori Mobil', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.navy)),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: items.map((c) {
              return GestureDetector(
                onTap: () => widget.onCategoryTap(c.label),
                child: Column(
                  children: [
                    Container(
                      width: 68,
                      height: 68,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: AppColors.midGrey),
                      ),
                      child: Icon(c.icon, color: AppColors.navy, size: 30),
                    ),
                    const SizedBox(height: 8),
                    Text(c.label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.navy)),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title, {String? action, VoidCallback? onTap}) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 12),
      child: Row(
        children: [
          Expanded(child: Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.navy))),
          if (action != null)
            GestureDetector(
              onTap: onTap,
              child: Text(action, style: const TextStyle(color: AppColors.accent, fontWeight: FontWeight.w700, fontSize: 13)),
            ),
        ],
      ),
    );
  }

  Widget _buildPromoSection() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppColors.navy, AppColors.navyLight],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(20)),
                    child: const Text('Penawaran Terbatas', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600)),
                  ),
                  const SizedBox(height: 10),
                  const Text('Hemat hingga 25%\nuntuk sewa pertama', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800, height: 1.25)),
                  const SizedBox(height: 8),
                  const Text('Gunakan kode: RENTCAR25', style: TextStyle(color: Color(0xFFB9C7D8), fontSize: 12)),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.12), shape: BoxShape.circle),
              child: const Icon(Icons.percent_rounded, color: Colors.white, size: 36),
            ),
          ],
        ),
      ),
    );
  }
}

class _PopularCarCard extends StatelessWidget {
  final Car car;
  const _PopularCarCard({required this.car});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final fav = app.isFavorite(car.id);
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => CarDetailScreen(carId: car.id))),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.midGrey),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                    child: SizedBox.expand(
                      child: Image.network(
                        car.imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => Container(
                          color: AppColors.midGrey,
                          child: const Icon(Icons.directions_car, color: AppColors.textMuted, size: 40),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: GestureDetector(
                      onTap: () => context.read<AppState>().toggleFavorite(car.id),
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)),
                        child: Icon(fav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                            size: 18, color: fav ? Colors.redAccent : AppColors.textMuted),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 8,
                    left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8)),
                      child: Text(car.type, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.navy)),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(car.name, maxLines: 1, overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.navy, fontSize: 13)),
                  const SizedBox(height: 2),
                  Text(car.brand, style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(Icons.star_rounded, color: Color(0xFFFFB800), size: 15),
                      const SizedBox(width: 3),
                      Text('${car.rating}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.navy)),
                      const Spacer(),
                      Text(formatRupiah(car.pricePerDay),
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: AppColors.accent)),
                    ],
                  ),
                  const SizedBox(height: 2),
                  const Align(
                    alignment: Alignment.centerRight,
                    child: Text('/hari', style: TextStyle(fontSize: 10, color: AppColors.textMuted)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BannerCard extends StatelessWidget {
  final _BannerData data;
  const _BannerCard({required this.data});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(20)),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.network(
            data.image,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => Container(color: AppColors.navyLight),
          ),
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [AppColors.navy.withValues(alpha: 0.88), AppColors.navy.withValues(alpha: 0.15)],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.18), borderRadius: BorderRadius.circular(20)),
                  child: Text(data.tag, style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700)),
                ),
                const SizedBox(height: 10),
                Text(data.title, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800, height: 1.25)),
                const SizedBox(height: 6),
                Text(data.subtitle, style: const TextStyle(color: Color(0xFFD7E2EE), fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BannerData {
  final String title;
  final String subtitle;
  final String tag;
  final String image;
  const _BannerData({required this.title, required this.subtitle, required this.tag, required this.image});
}

class _Cat {
  final String label;
  final IconData icon;
  const _Cat(this.label, this.icon);
}


