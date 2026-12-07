import 'package:flutter/material.dart';
import '../services/database_service.dart';
import '../services/cloud_sync_service.dart';
import '../services/admin_auth_service.dart';
import '../main.dart';
import 'cloud_settings_page.dart';
import 'admin_login_page.dart';
import 'admin_settings_page.dart';
import 'admin_about_page.dart';

class AdminDashboardScreen extends StatefulWidget {
  final DatabaseService dbService;
  final CloudSyncService cloudService;
  final AdminAuthService authService;

  const AdminDashboardScreen({
    super.key,
    required this.dbService,
    required this.cloudService,
    required this.authService,
  });

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  int _localCount = 0;
  int _localVersion = 1;
  CloudVersionInfo? _cloudInfo;
  bool _isLoading = true;
  bool _isSyncing = false;
  String? _cloudUrl;
  String _adminUsername = 'admin';

  @override
  void initState() {
    super.initState();
    _refreshStats();
  }

  Future<void> _refreshStats() async {
    setState(() => _isLoading = true);
    final count = await widget.dbService.getDataCount();
    final localVer = await widget.cloudService.getLocalVersion();
    final url = await widget.cloudService.getApiUrl();
    final username = await widget.authService.getUsername();
    CloudVersionInfo? cloudInfo;

    if (url.isNotEmpty) {
      cloudInfo = await widget.cloudService.fetchCloudVersion();
    }

    if (mounted) {
      setState(() {
        _localCount = count;
        _localVersion = localVer;
        _cloudUrl = url;
        _cloudInfo = cloudInfo;
        _adminUsername = username;
        _isLoading = false;
      });
    }
  }

  Future<void> _syncToCloud() async {
    if (_cloudUrl == null || _cloudUrl!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Silakan atur URL API Cloud terlebih dahulu di Pengaturan.')),
      );
      return;
    }

    final theme = Theme.of(context);
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Unggah Data ke Cloud?'),
        content: Text(
          'Seluruh data lokal ($_localCount kosakata) akan diunggah ke Cloud. Versi data cloud akan dinaikkan sehingga pengguna Kamus WosByak dapat menerima notifikasi pembaruan.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: theme.colorScheme.primary, foregroundColor: Colors.white),
            child: const Text('Unggah Sekarang'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() => _isSyncing = true);
    final entries = await widget.dbService.getAllEntries();
    final success = await widget.cloudService.pushAllEntriesToCloud(entries);
    setState(() => _isSyncing = false);

    if (mounted) {
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Berhasil mengunggah data ke Cloud! Versi terbitan baru telah aktif.')),
        );
        _refreshStats();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal mengunggah data ke Cloud. Periksa koneksi atau URL API.')),
        );
      }
    }
  }

  Future<void> _pullFromCloud() async {
    if (_cloudUrl == null || _cloudUrl!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Silakan atur URL API Cloud terlebih dahulu.')),
      );
      return;
    }

    final theme = Theme.of(context);
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Unduh Data dari Cloud?'),
        content: const Text(
          'Tindakan ini akan mengganti seluruh data di database lokal dengan data dari Cloud. Lanjutkan?',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: theme.colorScheme.primary, foregroundColor: Colors.white),
            child: const Text('Unduh & Timpa'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() => _isSyncing = true);
    final cloudEntries = await widget.cloudService.fetchEntriesFromCloud();

    if (cloudEntries != null && mounted) {
      await widget.dbService.clearAllData();
      for (var entry in cloudEntries) {
        await widget.dbService.saveWordEntry(entry);
      }
      if (_cloudInfo != null) {
        await widget.cloudService.setLocalVersion(_cloudInfo!.version);
      }
      setState(() => _isSyncing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Berhasil mengunduh ${cloudEntries.length} data dari Cloud!')),
      );
      _refreshStats();
    } else {
      setState(() => _isSyncing = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal mengunduh data dari Cloud.')),
        );
      }
    }
  }

  Future<void> _logout() async {
    final theme = Theme.of(context);
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Keluar dari Admin?'),
        content: const Text('Apakah Anda yakin ingin keluar dari Panel Administrator?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: theme.colorScheme.primary,
              foregroundColor: Colors.white,
            ),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      await widget.authService.logout();
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (_) => AdminLoginPage(
              dbService: widget.dbService,
              cloudService: widget.cloudService,
              authService: widget.authService,
            ),
          ),
        );
      }
    }
  }

  Widget _buildAdminDrawer() {
    final theme = Theme.of(context);
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFFB71C1C), Color(0xFFD32F2F)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 6)],
                  ),
                  child: ClipOval(
                    child: Image.asset('assets/launcher_icon.jpg', fit: BoxFit.cover),
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'WosByak Admin Panel',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
                ),
                Text(
                  'Pengelola: $_adminUsername',
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.settings_outlined, color: Color(0xFFD32F2F)),
            title: const Text('Pengaturan', style: TextStyle(fontWeight: FontWeight.bold)),
            subtitle: const Text('Pengaturan API Cloud & Ganti Password'),
            onTap: () async {
              Navigator.pop(context);
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => AdminSettingsPage(
                    cloudService: widget.cloudService,
                    authService: widget.authService,
                  ),
                ),
              );
              _refreshStats();
            },
          ),
          ListTile(
            leading: const Icon(Icons.info_outline, color: Colors.indigo),
            title: const Text('Tentang', style: TextStyle(fontWeight: FontWeight.bold)),
            subtitle: const Text('Informasi Aplikasi Admin & Pengembang'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AdminAboutPage()),
              );
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text('Logout', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
            onTap: () {
              Navigator.pop(context);
              _logout();
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('WosByak Admin Panel', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: theme.colorScheme.primary,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: _refreshStats,
            tooltip: 'Segarkan Stats',
          ),
          IconButton(
            icon: const Icon(Icons.settings, color: Colors.white),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => CloudSettingsPage(cloudService: widget.cloudService)),
              );
              _refreshStats();
            },
            tooltip: 'Pengaturan API Cloud',
          ),
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: _logout,
            tooltip: 'Logout',
          ),
        ],
      ),
      drawer: _buildAdminDrawer(),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _refreshStats,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  if (_isSyncing) const LinearProgressIndicator(),
                  const SizedBox(height: 8),

                  // Header Status Banner (Merah Kamus WosByak)
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFB71C1C), Color(0xFFD32F2F)],
                      ),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 4))],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.admin_panel_settings, color: Colors.amber, size: 28),
                            SizedBox(width: 10),
                            Text('Panel Administrator Kamus WosByak', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _cloudUrl != null && _cloudUrl!.isNotEmpty
                              ? 'Terhubung dengan Google Cloud'
                              : '⚠️ Belum terhubung dengan API Cloud (Klik ikon ⚙️ untuk konfigurasi)',
                          style: TextStyle(
                            color: _cloudUrl != null && _cloudUrl!.isNotEmpty ? Colors.greenAccent : Colors.amberAccent,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Grid Stat Cards
                  Row(
                    children: [
                      Expanded(
                        child: _buildStatCard(
                          title: 'Data Lokal',
                          value: '$_localCount Kata',
                          subtitle: 'Versi Lokal: v$_localVersion',
                          icon: Icons.storage,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildStatCard(
                          title: 'Cloud Database',
                          value: _cloudInfo != null ? '${_cloudInfo!.totalWords} Kata' : '-',
                          subtitle: _cloudInfo != null ? 'Versi Cloud: v${_cloudInfo!.version}' : 'Belum Sinkron',
                          icon: Icons.cloud_done,
                          color: Colors.purple.shade700,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),
                  const Text('Tindakan Administrasi', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 12),

                  Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: Column(
                      children: [
                        ListTile(
                          leading: CircleAvatar(backgroundColor: theme.colorScheme.primary, child: const Icon(Icons.add, color: Colors.white)),
                          title: const Text('Input Kosakata Baru', style: TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: const Text('Tambah kata baru ke database lokal & opsi push ke cloud'),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () async {
                            final res = await Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => WordEntryFormPage(dbService: widget.dbService)),
                            );
                            if (res == true) _refreshStats();
                          },
                        ),
                        const Divider(height: 1),
                        ListTile(
                          leading: CircleAvatar(backgroundColor: theme.colorScheme.primary, child: const Icon(Icons.edit_note, color: Colors.white)),
                          title: const Text('Kelola & Filter Daftar Kata', style: TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: const Text('Cari, edit, atau hapus kosakata terdaftar'),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => ManageEntriesPage(dbService: widget.dbService)),
                            );
                            _refreshStats();
                          },
                        ),
                        const Divider(height: 1),
                        ListTile(
                          leading: const CircleAvatar(backgroundColor: Colors.orange, child: Icon(Icons.cloud_upload, color: Colors.white)),
                          title: const Text('Unggah Seluruh Data ke Cloud', style: TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: const Text('Terbitkan seluruh kosakata lokal ke Google Cloud & naikkan versi'),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: _syncToCloud,
                        ),
                        const Divider(height: 1),
                        ListTile(
                          leading: const CircleAvatar(backgroundColor: Colors.teal, child: Icon(Icons.cloud_download, color: Colors.white)),
                          title: const Text('Unduh Data Terbaru dari Cloud', style: TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: const Text('Tarik data kosakata dari Cloud dan perbarui database lokal'),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: _pullFromCloud,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),
                  Card(
                    color: Colors.grey.shade100,
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('💡 Alur Kerja Admin & Aplikasi User:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                          const SizedBox(height: 4),
                          const Text(
                            '1. Admin menginput kata baru di aplikasi ini.\n'
                            '2. Admin menekan "Unggah Seluruh Data ke Cloud". Versi Cloud otomatis dinaikkan.\n'
                            '3. Saat pengguna umum membuka aplikasi Kamus WosByak, aplikasi otomatis mendeteksi versi baru di Cloud dan memunculkan notifikasi pembaruan!',
                            style: TextStyle(fontSize: 11, color: Colors.black87),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
    required Color color,
  }) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(title, style: const TextStyle(fontSize: 12, color: Colors.black54, fontWeight: FontWeight.bold)),
                Icon(icon, color: color, size: 20),
              ],
            ),
            const SizedBox(height: 8),
            Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color)),
            const SizedBox(height: 4),
            Text(subtitle, style: const TextStyle(fontSize: 11, color: Colors.black45)),
          ],
        ),
      ),
    );
  }
}
