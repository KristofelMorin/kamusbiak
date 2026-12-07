import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/cloud_sync_service.dart';

class CloudSettingsPage extends StatefulWidget {
  final CloudSyncService cloudService;
  const CloudSettingsPage({super.key, required this.cloudService});

  @override
  State<CloudSettingsPage> createState() => _CloudSettingsPageState();
}

class _CloudSettingsPageState extends State<CloudSettingsPage> {
  final _urlController = TextEditingController();
  bool _isLoading = false;
  bool _isTesting = false;
  CloudVersionInfo? _testedInfo;
  String? _testError;

  @override
  void initState() {
    super.initState();
    _loadUrl();
  }

  Future<void> _loadUrl() async {
    setState(() => _isLoading = true);
    final url = await widget.cloudService.getApiUrl();
    _urlController.text = url;
    setState(() => _isLoading = false);
    if (url.isNotEmpty) {
      _testConnection();
    }
  }

  Future<void> _saveUrl() async {
    final url = _urlController.text.trim();
    await widget.cloudService.setApiUrl(url);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('URL API Cloud berhasil disimpan!')),
      );
    }
    _testConnection();
  }

  Future<void> _testConnection() async {
    setState(() {
      _isTesting = true;
      _testError = null;
      _testedInfo = null;
    });

    final info = await widget.cloudService.fetchCloudVersion();
    if (mounted) {
      setState(() {
        _isTesting = false;
        if (info != null) {
          _testedInfo = info;
        } else {
          _testError = 'Gagal terhubung. Pastikan URL Google Apps Script valid dan telah dideploy sebagai Web App (Anyone).';
        }
      });
    }
  }

  void _showScriptModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        final scriptCode = CloudSyncService.getGoogleAppsScriptTemplate();
        return Container(
          height: MediaQuery.of(context).size.height * 0.8,
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Kode Google Apps Script', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                  IconButton(
                    icon: const Icon(Icons.copy, color: Colors.indigo),
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: scriptCode));
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Kode script berhasil disalin!')),
                      );
                    },
                  ),
                ],
              ),
              const Divider(),
              const Text(
                'Langkah Setup:\n1. Buka Google Sheets Anda\n2. Klik menu Ekstensi -> Apps Script\n3. Hapus kode lama, tempelkan kode di bawah ini\n4. Klik Deploy -> New Deployment -> Select Type: Web App\n5. Set "Who has access" ke "Anyone"\n6. Salin URL Web App dan tempelkan pada aplikasi ini.',
                style: TextStyle(fontSize: 12, color: Colors.black87),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade900,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: SingleChildScrollView(
                    child: SelectableText(
                      scriptCode,
                      style: const TextStyle(fontFamily: 'monospace', fontSize: 11, color: Colors.greenAccent),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pengaturan API Cloud'),
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.cloud_outlined, color: Colors.indigo),
                            SizedBox(width: 8),
                            Text('Endpoint Web App Cloud', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                          ],
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Masukkan URL Web App dari Google Apps Script (Google Sheets) atau REST API server Anda.',
                          style: TextStyle(fontSize: 12, color: Colors.black54),
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: _urlController,
                          decoration: InputDecoration(
                            labelText: 'URL Google Apps Script Web App',
                            hintText: 'https://script.google.com/macros/s/.../exec',
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                            suffixIcon: IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () => _urlController.clear(),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: _saveUrl,
                                icon: const Icon(Icons.save),
                                label: const Text('Simpan URL'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: theme.colorScheme.primary,
                                  foregroundColor: Colors.white,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            OutlinedButton.icon(
                              onPressed: _testConnection,
                              icon: const Icon(Icons.sync),
                              label: const Text('Tes Koneksi'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                if (_isTesting)
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Row(
                        children: [
                          CircularProgressIndicator(),
                          SizedBox(width: 16),
                          Text('Menghubungkan ke Cloud...'),
                        ],
                      ),
                    ),
                  ),
                if (_testedInfo != null)
                  Card(
                    color: Colors.green.shade50,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: const BorderSide(color: Colors.green),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Icon(Icons.check_circle, color: Colors.green),
                              SizedBox(width: 8),
                              Text('Koneksi Berhasil!', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.green)),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text('• Versi Data Cloud: Versi ${_testedInfo!.version}'),
                          Text('• Total Kata di Cloud: ${_testedInfo!.totalWords} kosakata'),
                          Text('• Terakhir Diperbarui: ${_testedInfo!.lastUpdated}'),
                        ],
                      ),
                    ),
                  ),
                if (_testError != null)
                  Card(
                    color: Colors.red.shade50,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: const BorderSide(color: Colors.red),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Icon(Icons.error_outline, color: Colors.red),
                              SizedBox(width: 8),
                              Text('Koneksi Gagal', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.red)),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(_testError!, style: const TextStyle(fontSize: 12, color: Colors.red)),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: 24),
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.code, color: Colors.indigo),
                    title: const Text('Panduan & Kode Apps Script'),
                    subtitle: const Text('Dapatkan script gratis untuk Google Sheets'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: _showScriptModal,
                  ),
                ),
              ],
            ),
    );
  }
}
