import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';
import '../widgets/formatters.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const SizedBox(height: 8),
            const Text('Profil', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.navy)),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.midGrey),
              ),
              child: Column(
                children: [
                  const CircleAvatar(
                    radius: 44,
                    backgroundImage: NetworkImage('https://images.unsplash.com/photo-1500648767791-00dcc994a43e?auto=format&fit=crop&w=300&q=80'),
                  ),
                  const SizedBox(height: 14),
                  Text(app.userName, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.navy)),
                  const SizedBox(height: 4),
                  Text(app.userEmail, style: const TextStyle(color: AppColors.textMuted)),
                  const SizedBox(height: 4),
                  Text(app.userPhone, style: const TextStyle(color: AppColors.textMuted)),
                  const SizedBox(height: 14),
                  OutlinedButton.icon(
                    onPressed: () => _showEditProfile(context, app),
                    icon: const Icon(Icons.edit_outlined, size: 18),
                    label: const Text('Edit Profil'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _menuTile(
              context,
              icon: Icons.receipt_long_rounded,
              title: 'Riwayat Pesanan',
              subtitle: 'Lihat semua pesanan rental Anda',
              onTap: () => _showInfo(context, 'Riwayat Pesanan', 'Buka tab "Pesanan Saya" pada menu bawah untuk melihat riwayat lengkap.'),
            ),
            _menuTile(
              context,
              icon: Icons.settings_rounded,
              title: 'Pengaturan',
              subtitle: 'Notifikasi, bahasa, dan preferensi',
              onTap: () => _showSettings(context),
            ),
            _menuTile(
              context,
              icon: Icons.help_outline_rounded,
              title: 'Bantuan',
              subtitle: 'Pusat bantuan dan kontak kami',
              onTap: () => _showHelp(context),
            ),
            _menuTile(
              context,
              icon: Icons.info_outline_rounded,
              title: 'Tentang RentCar',
              subtitle: 'Versi 1.0.0',
              onTap: () => _showInfo(context, 'Tentang RentCar', 'RentCar adalah aplikasi rental mobil yang memudahkan Anda menemukan dan menyewa mobil dengan cepat, aman, dan nyaman.'),
            ),
            const SizedBox(height: 8),
            _menuTile(
              context,
              icon: Icons.logout_rounded,
              title: 'Logout',
              subtitle: 'Keluar dari akun Anda',
              iconColor: Colors.redAccent,
              onTap: () => _confirmLogout(context),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _menuTile(BuildContext context,
      {required IconData icon, required String title, required String subtitle, required VoidCallback onTap, Color? iconColor}) {
    final color = iconColor ?? AppColors.navy;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.midGrey)),
      child: ListTile(
        onTap: onTap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: color.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(12)),
          child: Icon(icon, color: color, size: 22),
        ),
        title: Text(title, style: TextStyle(fontWeight: FontWeight.w700, color: iconColor ?? AppColors.navy)),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
        trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
      ),
    );
  }

  void _showEditProfile(BuildContext context, AppState app) {
    final nameC = TextEditingController(text: app.userName);
    final emailC = TextEditingController(text: app.userEmail);
    final phoneC = TextEditingController(text: app.userPhone);
    final formKey = GlobalKey<FormState>();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.fromLTRB(20, 0, 20, MediaQuery.of(context).viewInsets.bottom + 24),
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Edit Profil', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.navy)),
                const SizedBox(height: 16),
                TextFormField(
                  controller: nameC,
                  decoration: const InputDecoration(labelText: 'Nama Lengkap', prefixIcon: Icon(Icons.person_outline)),
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Nama wajib diisi' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: emailC,
                  decoration: const InputDecoration(labelText: 'Email', prefixIcon: Icon(Icons.email_outlined)),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return 'Email wajib diisi';
                    if (!v.contains('@')) return 'Email tidak valid';
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: phoneC,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(labelText: 'Nomor Telepon', prefixIcon: Icon(Icons.phone_outlined)),
                  validator: (v) => (v == null || v.trim().length < 10) ? 'Nomor telepon tidak valid' : null,
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      if (!formKey.currentState!.validate()) return;
                      app.updateProfile(name: nameC.text.trim(), email: emailC.text.trim(), phone: phoneC.text.trim());
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profil berhasil diperbarui.')));
                    },
                    child: const Text('Simpan Perubahan'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showSettings(BuildContext context) {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) {
        bool notif = true;
        bool promo = true;
        return StatefulBuilder(builder: (context, setModal) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Pengaturan', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.navy)),
                const SizedBox(height: 8),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Notifikasi Pesanan', style: TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: const Text('Terima update status pesanan', style: TextStyle(fontSize: 12)),
                  value: notif,
                  activeThumbColor: AppColors.navy,
                  onChanged: (v) => setModal(() => notif = v),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Promo & Penawaran', style: TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: const Text('Info diskon dan promo terbaru', style: TextStyle(fontSize: 12)),
                  value: promo,
                  activeThumbColor: AppColors.navy,
                  onChanged: (v) => setModal(() => promo = v),
                ),
              ],
            ),
          );
        });
      },
    );
  }

  void _showHelp(BuildContext context) {
    _showInfo(context, 'Bantuan', 'Butuh bantuan?\n\nEmail: support@rentcar.id\nTelepon: 0800-123-RENT\nJam layanan: 08.00 - 21.00 WIB\n\nTim RentCar siap membantu Anda.');
  }

  void _showInfo(BuildContext context, String title, String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.navy)),
        content: Text(message, style: const TextStyle(color: AppColors.textMuted, height: 1.5)),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Tutup'))],
      ),
    );
  }

  void _confirmLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text('Logout', style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.navy)),
        content: const Text('Anda yakin ingin keluar dari akun?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Anda telah keluar (simulasi).')));
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }
}


