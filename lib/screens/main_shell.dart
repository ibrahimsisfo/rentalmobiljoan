import 'package:material_ui/material_ui.dart';
import 'home_screen.dart';
import 'car_list_screen.dart';
import 'orders_screen.dart';
import 'favorites_screen.dart';
import 'profile_screen.dart';
import '../widgets/formatters.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;
  String? _carListCategory;
  String _carListQuery = '';

  void goToCars({String? category, String query = ''}) {
    setState(() {
      _index = 1;
      _carListCategory = category;
      _carListQuery = query;
    });
  }

  void goToTab(int index) {
    setState(() => _index = index);
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeScreen(
        onSeeAll: () => goToCars(),
        onCategoryTap: (c) => goToCars(category: c),
        onSearch: (q) => goToCars(query: q),
        onOpenFavorites: () => goToTab(3),
        onOpenProfile: () => goToTab(4),
        onOpenNotifications: _showNotifications,
      ),
      CarListScreen(
        key: ValueKey('cars-$_carListCategory-$_carListQuery'),
        initialCategory: _carListCategory,
        initialQuery: _carListQuery,
      ),
      const OrdersScreen(),
      const FavoritesScreen(),
      const ProfileScreen(),
    ];

    return Scaffold(
      body: IndexedStack(index: _index, children: pages),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppColors.midGrey)),
        ),
        child: BottomNavigationBar(
          currentIndex: _index,
          onTap: (i) => setState(() => _index = i),
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home_rounded), label: 'Beranda'),
            BottomNavigationBarItem(icon: Icon(Icons.directions_car_rounded), label: 'Daftar Mobil'),
            BottomNavigationBarItem(icon: Icon(Icons.receipt_long_rounded), label: 'Pesanan Saya'),
            BottomNavigationBarItem(icon: Icon(Icons.favorite_rounded), label: 'Favorit'),
            BottomNavigationBarItem(icon: Icon(Icons.person_rounded), label: 'Profil'),
          ],
        ),
      ),
    );
  }

  void _showNotifications() {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Notifikasi', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.navy)),
              const SizedBox(height: 16),
              _notifItem(Icons.local_offer_rounded, 'Promo Akhir Pekan', 'Diskon hingga 20% untuk sewa mobil keluarga.', 'Baru'),
              const SizedBox(height: 10),
              _notifItem(Icons.check_circle_rounded, 'Pesanan Siap', 'Lengkapi data pemesanan untuk konfirmasi lebih cepat.', 'Info'),
              const SizedBox(height: 10),
              _notifItem(Icons.directions_car_filled_rounded, 'Mobil Populer', 'Toyota Avanza kembali tersedia hari ini.', '1j'),
            ],
          ),
        );
      },
    );
  }

  Widget _notifItem(IconData icon, String title, String subtitle, String tag) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.softGrey,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.midGrey),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: AppColors.navy.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(10)),
            child: Icon(icon, color: AppColors.navy, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.navy)),
                const SizedBox(height: 4),
                Text(subtitle, style: const TextStyle(color: AppColors.textMuted, fontSize: 13, height: 1.3)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(tag, style: const TextStyle(color: AppColors.accent, fontSize: 12, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}


