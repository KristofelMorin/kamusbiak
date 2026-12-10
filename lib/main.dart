import 'package:flutter/material.dart';
import 'models/word_entry.dart';
import 'services/database_service.dart';
import 'services/cloud_sync_service.dart';
import 'package:url_launcher/url_launcher.dart';
import 'dart:io';
import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:confetti/confetti.dart';
import 'package:flutter_tts/flutter_tts.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  final dbService = DatabaseService();
  try {
    await dbService.init();
  } catch (e) {
    debugPrint('Database init error: $e');
  }

  runApp(KamusBiakApp(dbService: dbService));
}

class KamusBiakApp extends StatelessWidget {
  final DatabaseService dbService;
  const KamusBiakApp({super.key, required this.dbService});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'WosByak',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFD32F2F),
          primary: const Color(0xFFD32F2F),
          secondary: const Color(0xFFFFC107),
        ),
        useMaterial3: true,
      ),
      home: LandingPage(dbService: dbService),
    );
  }
}

/// Halaman Landing/Splash dengan animasi.
class LandingPage extends StatefulWidget {
  final DatabaseService dbService;
  const LandingPage({super.key, required this.dbService});

  @override
  State<LandingPage> createState() => _LandingPageState();
}

class _LandingPageState extends State<LandingPage> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: const Interval(0.0, 0.5, curve: Curves.easeIn)),
    );

    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: const Interval(0.0, 0.5, curve: Curves.easeInOut)),
    );

    _controller.forward();
    _navigateToHome();
  }

  Future<void> _navigateToHome() async {
    await Future.wait([
      widget.dbService.init(),
      Future.delayed(const Duration(seconds: 7)),
    ]);

    if (mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => MainScaffold(dbService: widget.dbService)),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: const Color(0xFFD32F2F),
      body: Center(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return FadeTransition(
              opacity: _fadeAnimation,
              child: ScaleTransition(
                scale: _scaleAnimation,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        Container(
                          width: 280,
                          height: 280,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withAlpha(50),
                                blurRadius: 40,
                                spreadRadius: 2,
                              ),
                            ],
                          ),
                          child: ClipOval(
                            child: Image.asset(
                              'assets/launcher_icon.jpg',
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),
                    const Text(
                      'WOSBYAK',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 42,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 8,
                        shadows: [
                          Shadow(offset: Offset(0, 4), blurRadius: 10, color: Colors.black26),
                        ],
                      ),
                    ),
                    const Text(
                      'KAMUS BIAK',
                      style: TextStyle(
                        color: Color(0xFFFFC107),
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 4,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.white30),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        "Menjaga Kata, Melestarikan Budaya",
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),
                    const SizedBox(height: 64),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class MainScaffold extends StatefulWidget {
  final DatabaseService dbService;
  const MainScaffold({super.key, required this.dbService});

  @override
  State<MainScaffold> createState() => _MainScaffoldState();
}

class _MainScaffoldState extends State<MainScaffold> {
  int _selectedIndex = 2; // Default ke menu 'Cari' (Indeks 2)
  late List<Widget> _pages;
  late FocusNode _searchFocusNode;
  int _gameSessionId = 0; // Untuk mereset GamePage
  bool _isGameInProgress = false;

  @override
  void initState() {
    super.initState();
    _searchFocusNode = FocusNode();
    _pages = [
      const SizedBox.shrink(), // Placeholder for GamePage
      FavoritesPage(dbService: widget.dbService),
      SearchPage(dbService: widget.dbService, focusNode: _searchFocusNode),
      SettingsPage(dbService: widget.dbService),
      const AboutPage(),
    ];
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkCloudUpdate());
  }

  Future<void> _checkCloudUpdate() async {
    final cloudService = CloudSyncService();
    final cloudInfo = await cloudService.fetchCloudVersion();
    if (cloudInfo == null || !mounted) return;

    // 1. Cek Pembaruan APK Aplikasi (Frontend/Fitur Baru)
    const currentAppVersion = '1.0.0';
    if (cloudService.isVersionHigher(cloudInfo.appVersion, currentAppVersion) && cloudInfo.apkDownloadUrl.isNotEmpty) {
      final download = await showDialog<bool>(
        context: context,
        barrierDismissible: !cloudInfo.forceUpdate,
        builder: (context) => AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.system_update_sharp, color: Color(0xFFD32F2F)),
              SizedBox(width: 8),
              Text('Pembaruan Aplikasi'),
            ],
          ),
          content: Text(
            'Terdapat versi baru aplikasi Kamus WosByak (v${cloudInfo.appVersion}).\n\n'
            'Pembaruan mencakup fitur baru, perbaikan bug, dan optimasi performa.\n'
            'Silakan unduh file APK pembaruan dari Google Drive.'
          ),
          actions: [
            if (!cloudInfo.forceUpdate)
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Nanti Saja'),
              ),
            ElevatedButton.icon(
              onPressed: () => Navigator.pop(context, true),
              icon: const Icon(Icons.download),
              label: const Text('Unduh APK Terbaru'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.primary,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      );

      if (download == true) {
        final directUrl = cloudService.getDirectDownloadUrl(cloudInfo.apkDownloadUrl);
        final uri = Uri.parse(directUrl);
        if (await canLaunchUrl(uri)) {
          await launchUrl(uri, mode: LaunchMode.externalApplication);
        } else {
          final fallbackUri = Uri.parse(cloudInfo.apkDownloadUrl);
          await launchUrl(fallbackUri, mode: LaunchMode.externalApplication);
        }
      }
    }

    // 2. Cek Pembaruan Data Kosakata (Backend/Data Baru)
    final localDataVersion = await cloudService.getLocalVersion();
    if (cloudInfo.version > localDataVersion && mounted) {
      final confirmData = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.cloud_download, color: Colors.blue),
              SizedBox(width: 8),
              Text('Pembaruan Kosakata'),
            ],
          ),
          content: Text(
            'Terdapat pembaruan kosakata dari administrator (Versi ${cloudInfo.version} - ${cloudInfo.totalWords} kata).\n\nApakah Anda ingin mengunduh pembaruan data sekarang?'
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Nanti Saja'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.primary,
                foregroundColor: Colors.white,
              ),
              child: const Text('Perbarui Sekarang'),
            ),
          ],
        ),
      );

      if (confirmData == true && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Mengunduh pembaruan kosakata dari cloud...')),
        );

        final cloudEntries = await cloudService.fetchEntriesFromCloud();
        if (cloudEntries != null && cloudEntries.isNotEmpty && mounted) {
          await widget.dbService.clearAllData();
          for (var entry in cloudEntries) {
            await widget.dbService.saveWordEntry(entry);
          }
          await cloudService.setLocalVersion(cloudInfo.version);

          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Berhasil memperbarui ${cloudEntries.length} kosakata!')),
            );
            setState(() {});
          }
        }
      }
    }
  }

  @override
  void dispose() {
    _searchFocusNode.dispose();
    super.dispose();
  }

  Future<void> _onItemTapped(int index) async {
    if (_selectedIndex == index) {
      if (index == 2) _searchFocusNode.requestFocus();
      return;
    }

    // Proteksi jika sedang di menu Game (Index 0)
    if (_selectedIndex == 0 && _isGameInProgress) {
      final confirm = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Tinggalkan Game?'),
          content: const Text('Progres permainan saat ini akan hilang.'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
            TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Ya')),
          ],
        ),
      );
      if (confirm != true) return;
    }

    setState(() {
      _selectedIndex = index;
      if (index == 0) {
        _gameSessionId++; // Update ID untuk memicu pembuatan GamePage baru
        _isGameInProgress = false; // Reset status saat masuk kembali ke panduan
      }
    });

    if (index == 2) {
      Future.delayed(const Duration(milliseconds: 100), () {
        _searchFocusNode.requestFocus();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        
        final confirm = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Keluar Aplikasi?'),
            content: const Text('Apakah Anda yakin ingin menutup aplikasi?'),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Tidak')),
              TextButton(onPressed: () => exit(0), child: const Text('Ya')),
            ],
          ),
        );
        if (confirm == true) exit(0);
      },
      child: Scaffold(
        extendBody: true, 
        body: IndexedStack(
          index: _selectedIndex,
          children: [
            _selectedIndex == 0 
                ? GamePage(
                    key: ValueKey('game_$_gameSessionId'), 
                    dbService: widget.dbService,
                    onStatusChanged: (inProgress) {
                      setState(() => _isGameInProgress = inProgress);
                    },
                  )
                : const SizedBox.shrink(),
            FavoritesPage(key: UniqueKey(), dbService: widget.dbService),
            _pages[2], // Search
            _pages[3], // Settings
            _pages[4], // About
          ],
        ),
        bottomNavigationBar: BottomAppBar(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          height: 70,
          color: const Color(0xFFFFEBEE), // Warna Merah Pucat (Softer)
          elevation: 10,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(0, Icons.videogame_asset, 'Game'),
              _buildNavItem(1, Icons.favorite, 'Favorit'),
              _buildSearchItem(),
              _buildNavItem(3, Icons.settings, 'Atur'),
              _buildNavItem(4, Icons.info_outline, 'Info'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSearchItem() {
    final isSelected = _selectedIndex == 2;
    final theme = Theme.of(context);
    final color = isSelected ? theme.colorScheme.primary : Colors.grey.shade600;
    
    return InkWell(
      onTap: () => _onItemTapped(2),
      borderRadius: BorderRadius.circular(35),
      child: Container(
        width: 60,
        height: 60,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          border: Border.all(color: color, width: isSelected ? 1.5 : 1), 
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(isSelected ? 40 : 15),
              blurRadius: 12,
              spreadRadius: 1,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Center(
          child: Icon(
            Icons.search, 
            size: 30, 
            color: color, 
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, IconData icon, String label) {
    final isSelected = _selectedIndex == index;
    final theme = Theme.of(context);
    
    final activeColor = theme.colorScheme.primary;
    final inactiveColor = Colors.grey.shade700;
    final itemColor = isSelected ? activeColor : inactiveColor;
    
    return InkWell(
      onTap: () => _onItemTapped(index),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        width: MediaQuery.of(context).size.width * 0.18,
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon, 
              color: itemColor,
              size: 24,
            ),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                color: itemColor,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class SearchPage extends StatefulWidget {
  final DatabaseService dbService;
  final FocusNode? focusNode;
  const SearchPage({super.key, required this.dbService, this.focusNode});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final TextEditingController _searchController = TextEditingController();
  List<WordEntry> _searchResults = [];
  bool _isLoading = false;
  String _selectedDialect = 'Semua';
  final List<String> _dialects = [
    'Semua',
    'Umum',
    'Korido',
    'Manwor',
    'Meos War',
    'Numfor',
    'Samber',
    'Sopen',
    'Sor',
    'Urembori',
  ];
  final FlutterTts _flutterTts = FlutterTts();
  int? _speakingWordId;

  @override
  void initState() {
    super.initState();
    _flutterTts.setCompletionHandler(() {
      if (mounted) setState(() => _speakingWordId = null);
    });
    _flutterTts.setErrorHandler((msg) {
      if (mounted) setState(() => _speakingWordId = null);
    });
  }

  Future<void> _speak(WordEntry word) async {
    setState(() => _speakingWordId = word.id);
    await _flutterTts.setLanguage("id-ID");
    await _flutterTts.setPitch(1.0);
    // Konversi ke lowercase agar TTS tidak mengeja per huruf (initialism)
    await _flutterTts.speak(word.entri.toLowerCase());
  }

  void _onSearchChanged(String query) async {
    if (query.isEmpty) {
      setState(() {
        _searchResults = [];
        _isLoading = false;
      });
      return;
    }

    setState(() => _isLoading = true);

    try {
      List<WordEntry> results = await widget.dbService.searchWords(query);
      if (_selectedDialect != 'Semua') {
        results = results.where((word) {
          return word.dialek.toLowerCase().contains(_selectedDialect.toLowerCase());
        }).toList();
      }

      setState(() {
        _searchResults = results;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kamus Bahasa Biak', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: theme.colorScheme.primary,
        centerTitle: true,
      ),
      body: Column(
        children: [
          Container(
            color: theme.colorScheme.primary,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: TextField(
              controller: _searchController,
              focusNode: widget.focusNode,
              onChanged: _onSearchChanged,
              decoration: InputDecoration(
                hintText: 'Cari kata Biak atau Indonesia...',
                prefixIcon: Icon(Icons.search, color: theme.colorScheme.primary),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          _onSearchChanged('');
                        },
                      )
                    : null,
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          Container(
            height: 50,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _dialects.length,
              itemBuilder: (context, index) {
                final d = _dialects[index];
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4.0),
                  child: ChoiceChip(
                    label: Text(d),
                    selected: _selectedDialect == d,
                    onSelected: (bool selected) {
                      setState(() {
                        _selectedDialect = d;
                      });
                      _onSearchChanged(_searchController.text);
                    },
                  ),
                );
              },
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _searchController.text.isEmpty
                    ? const Center(child: Icon(Icons.translate, size: 80, color: Colors.grey))
                    : _searchResults.isEmpty
                        ? const Center(child: Text('Kata tidak ditemukan'))
                        : ListView.separated(
                            padding: const EdgeInsets.all(8),
                            itemCount: _searchResults.length,
                            separatorBuilder: (context, index) => const Divider(),
                            itemBuilder: (context, index) {
                              final word = _searchResults[index];
                              final isSpeaking = _speakingWordId == word.id;
                              return ListTile(
                                title: Text(word.entri.toUpperCase(), style: TextStyle(fontWeight: FontWeight.bold, color: theme.colorScheme.primary)),
                                subtitle: Text(word.definisi.map((d) => _formatSentence(d.arti)).join('; ')),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      icon: Icon(Icons.volume_up, color: isSpeaking ? Colors.blue : Colors.grey),
                                      onPressed: () => _speak(word),
                                    ),
                                    IconButton(
                                      icon: Icon(
                                        word.isFavorite ? Icons.favorite : Icons.favorite_border,
                                        color: word.isFavorite ? Colors.red : null,
                                      ),
                                      onPressed: () async {
                                        await widget.dbService.toggleFavorite(word);
                                        setState(() {});
                                      },
                                    ),
                                  ],
                                ),
                                onTap: () => _showDetailDialog(word),
                              );
                            },
                          ),
          ),
        ],
      ),
    );
  }

  String _formatSentence(String? text) {
    if (text == null || text.isEmpty) return "-";
    final trimmed = text.trim();
    if (trimmed.length <= 1) return trimmed.toUpperCase();
    return trimmed[0].toUpperCase() + trimmed.substring(1).toLowerCase();
  }

  void _showDetailDialog(WordEntry word) {
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          final isSpeaking = _speakingWordId == word.id;
          return AlertDialog(
            title: Row(
              children: [
                IconButton(
                  icon: Icon(Icons.volume_up, color: isSpeaking ? Colors.blue : Colors.grey),
                  onPressed: () async {
                    await _speak(word);
                    setDialogState(() {});
                  },
                ),
                Expanded(child: Text('${word.entri.toUpperCase()} ${word.homonimKe ?? ''}')),
                IconButton(
                  icon: Icon(
                    word.isFavorite ? Icons.favorite : Icons.favorite_border,
                    color: word.isFavorite ? Colors.red : null,
                  ),
                  onPressed: () async {
                    await widget.dbService.toggleFavorite(word);
                    setDialogState(() {});
                    setState(() {}); // Update search list background
                  },
                ),
              ],
            ),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Dialek: ${word.dialek}', style: const TextStyle(color: Colors.grey)),
                const SizedBox(height: 4),
                Text('Kelas Kata: ${_formatSentence(word.kelasKata)}', style: const TextStyle(fontStyle: FontStyle.italic, color: Colors.grey)),
                const Divider(),
                const Text('Definisi:', style: TextStyle(fontWeight: FontWeight.bold)),
                ...word.definisi.map((d) => Padding(
                      padding: const EdgeInsets.only(top: 8.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          RichText(
                            text: TextSpan(
                              style: const TextStyle(color: Colors.black87, fontSize: 14),
                              children: [
                                const TextSpan(text: '• '),
                                TextSpan(
                                  text: _formatSentence(d.arti),
                                  style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blueGrey),
                                ),
                              ],
                            ),
                          ),
                          if (d.contohPenggunaan?.kalimatBiak != null && d.contohPenggunaan!.kalimatBiak!.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(left: 12.0),
                              child: Text('Contoh: ${d.contohPenggunaan!.kalimatBiak}', style: const TextStyle(color: Colors.grey, fontSize: 13, fontStyle: FontStyle.italic)),
                            ),
                          if (d.contohPenggunaan?.terjemahanIndonesia != null && d.contohPenggunaan!.terjemahanIndonesia!.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(left: 12.0),
                              child: Text('Artinya: ${_formatSentence(d.contohPenggunaan!.terjemahanIndonesia)}', style: const TextStyle(color: Colors.grey, fontSize: 13, fontStyle: FontStyle.italic)),
                            ),
                        ],
                      ),
                    )),
                if (word.subEntri.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  const Text('Sub-Entri:', style: TextStyle(fontWeight: FontWeight.bold)),
                  ...word.subEntri.map((s) => Padding(
                        padding: const EdgeInsets.only(top: 8.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            RichText(
                              text: TextSpan(
                                style: const TextStyle(color: Colors.black87, fontSize: 14),
                                children: [
                                  const TextSpan(text: '• '),
                                  TextSpan(
                                    text: '${s.frasa.toUpperCase()}: ',
                                    style: const TextStyle(fontWeight: FontWeight.w500),
                                  ),
                                  TextSpan(
                                    text: _formatSentence(s.arti),
                                    style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blueGrey),
                                  ),
                                ],
                              ),
                            ),
                            if (s.contohPenggunaan?.kalimatBiak != null && s.contohPenggunaan!.kalimatBiak!.isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(left: 12.0),
                                child: Text('Contoh: ${s.contohPenggunaan!.kalimatBiak}', 
                                     style: const TextStyle(color: Colors.grey, fontSize: 13, fontStyle: FontStyle.italic)),
                              ),
                            if (s.contohPenggunaan?.terjemahanIndonesia != null && s.contohPenggunaan!.terjemahanIndonesia!.isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(left: 12.0),
                                child: Text('Artinya: ${_formatSentence(s.contohPenggunaan!.terjemahanIndonesia)}', 
                                     style: const TextStyle(color: Colors.grey, fontSize: 13, fontStyle: FontStyle.italic)),
                              ),
                          ],
                        ),
                      )),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Tutup')),
          ],
        );
      },
    ),
  );
}
}

class GamePage extends StatefulWidget {
  final DatabaseService dbService;
  final Function(bool)? onStatusChanged;
  const GamePage({super.key, required this.dbService, this.onStatusChanged});

  @override
  State<GamePage> createState() => _GamePageState();
}

class _GamePageState extends State<GamePage> {
  List<WordEntry> _allPool = []; // Seluruh data dari DB
  List<WordEntry> _allEntries = []; // 10 Soal yang dipilih
  bool _isLoading = true;
  bool _hasGameStarted = false; // Flag untuk halaman panduan
  int _currentQuestionIndex = 0;
  int _score = 0;
  bool _isGameOver = false;
  List<String> _options = [];
  String _correctAnswer = "";
  bool _showAnswerKey = false;
  final List<Map<String, String>> _gameResults = [];
  
  Timer? _timer;
  int _secondsRemaining = 15;
  
  // Inisialisasi AudioPlayer
  late AudioPlayer _audioPlayer;
  late AudioPlayer _bgmPlayer;
  late ConfettiController _confettiController;

  bool get isGameOver => _isGameOver;

  @override
  void initState() {
    super.initState();
    _audioPlayer = AudioPlayer();
    _bgmPlayer = AudioPlayer();
    _confettiController = ConfettiController(duration: const Duration(seconds: 3));
    
    _loadData();
    
    // Konfigurasi konteks audio global agar BGM tidak terpotong oleh SFX
    AudioPlayer.global.setAudioContext(AudioContext(
      android: AudioContextAndroid(
        contentType: AndroidContentType.music,
        usageType: AndroidUsageType.game,
        audioFocus: AndroidAudioFocus.gainTransientMayDuck,
      ),
      iOS: AudioContextIOS(
        category: AVAudioSessionCategory.ambient,
      ),
    ));

    _setupAndPlayBGM();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _audioPlayer.stop();
    _audioPlayer.dispose();
    _bgmPlayer.stop();
    _bgmPlayer.dispose();
    _confettiController.dispose();
    super.dispose();
  }

  Future<void> _setupAndPlayBGM() async {
    try {
      // Pastikan mode loop diatur sebelum play
      await _bgmPlayer.setReleaseMode(ReleaseMode.loop);
      await _bgmPlayer.setPlayerMode(PlayerMode.mediaPlayer); // Mode untuk file panjang
      await _bgmPlayer.setVolume(0.3);
      
      // Cek status, jika belum play baru mulai
      if (_bgmPlayer.state != PlayerState.playing) {
        await _bgmPlayer.play(AssetSource('sounds/bgm.mp3'));
      }
    } catch (e) {
      debugPrint('Gagal memutar BGM: $e');
    }
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final entries = await widget.dbService.getAllEntries();
    if (mounted) {
      setState(() {
        _allPool = List.from(entries);
        _generateSessionQuestions();
        _isLoading = false;
      });
    }
  }

  void _generateSessionQuestions() {
    if (_allPool.isEmpty) return;
    _allEntries = List.from(_allPool)..shuffle();
    if (_allEntries.length > 10) {
      _allEntries = _allEntries.take(10).toList();
    }
  }

  void _startTimer() {
    _timer?.cancel();
    setState(() {
      _secondsRemaining = 15;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsRemaining > 0) {
        setState(() {
          _secondsRemaining--;
        });
        // Mulai suara "menyambung" tepat di 5 detik terakhir
        if (_secondsRemaining == 5) {
          _playSound('tick.mp3', loop: true);
        }
      } else {
        _checkAnswer(""); // Waktu habis
      }
    });
  }

  Future<void> _playSound(String fileName, {bool loop = false}) async {
    try {
      await _audioPlayer.stop();
      // Set mode loop jika diminta (untuk suara detik agar menyambung)
      await _audioPlayer.setReleaseMode(loop ? ReleaseMode.loop : ReleaseMode.release);
      await _audioPlayer.setVolume(0.8);
      await _audioPlayer.play(AssetSource('sounds/$fileName'));
    } catch (e) {
      debugPrint('SFX error: $e');
    }
  }

  void _startNewGame() {
    _setupAndPlayBGM(); // Pastikan musik tetap/mulai berputar
    _generateSessionQuestions(); // Acak ulang dan pilih 10 soal baru dari pool
    setState(() {
      _currentQuestionIndex = 0;
      _score = 0;
      _isGameOver = false;
      _hasGameStarted = true;
      _showAnswerKey = false;
      _gameResults.clear();
      _generateOptions();
    });
    widget.onStatusChanged?.call(true);
    _startTimer();
  }

  void _generateOptions() {
    if (_allEntries.isEmpty) return;
    final currentWord = _allEntries[_currentQuestionIndex];
    _correctAnswer = currentWord.definisi.isNotEmpty ? currentWord.definisi.first.arti : "Tanpa Arti";
    
    List<String> decoys = [];
    final tempEntries = List<WordEntry>.from(_allEntries)..shuffle();
    for (var e in tempEntries) {
      if (e.entri != currentWord.entri && e.definisi.isNotEmpty) {
        decoys.add(e.definisi.first.arti);
        if (decoys.length >= 3) break;
      }
    }
    _options = [ _correctAnswer, ...decoys ]..shuffle();
  }

  void _checkAnswer(String selected) {
    _timer?.cancel();
    _audioPlayer.stop(); // Hentikan detik jam seketika

    final currentWord = _allEntries[_currentQuestionIndex];
    final bool isCorrect = selected == _correctAnswer;
    
    if (isCorrect) {
      _score++;
    }
    
    _gameResults.add({
      'kata': currentWord.entri,
      'jawabanUser': selected.isEmpty ? "(Waktu Habis)" : selected,
      'jawabanBenar': _correctAnswer,
      'status': isCorrect ? 'Benar' : 'Salah'
    });

    setState(() {
      if (_currentQuestionIndex < _allEntries.length - 1) {
        _currentQuestionIndex++;
        _generateOptions();
        _startTimer();
      } else {
        _isGameOver = true;
        widget.onStatusChanged?.call(false);
        // Musik BGM tetap berputar di skor akhir (jangan di-stop)
        
        // Mainkan suara hasil di Skor Akhir
        if (_score >= 6) {
          _playSound('celebrate.mp3'); // Suara sahutan meriah
          _confettiController.play(); 
        } else {
          _playSound('fail.mp3'); // Suara gemuruh kekecewaan
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (_isLoading) return const Center(child: CircularProgressIndicator());
    
    if (_allEntries.length < 4) {
      return const Center(child: Padding(
        padding: EdgeInsets.all(32.0),
        child: Text('Masukkan minimal 4 kosakata di Kelola Data untuk bermain game!', textAlign: TextAlign.center),
      ));
    }

    // TAMPILAN DINAMIS DALAM SATU SCAFFOLD
    Widget currentView;
    String title = "GAME";

    if (!_hasGameStarted) {
      currentView = _buildGuideView(theme);
    } else if (_isGameOver) {
      currentView = _buildGameOverView(theme);
      title = "HASIL PERMAINAN";
    } else {
      currentView = _buildQuizView(theme);
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 2)),
        backgroundColor: theme.colorScheme.primary,
        centerTitle: true,
      ),
      body: currentView,
    );
  }

  Widget _buildGuideView(ThemeData theme) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const Text('TEBAK KATA', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, letterSpacing: 4, color: Colors.black54)),
            const SizedBox(height: 24),
            Stack(
              alignment: Alignment.center,
              children: [
                const Icon(Icons.psychology_alt, size: 140, color: Color(0xFFFFC107)),
                Positioned(top: 0, right: 0, child: Icon(Icons.star, size: 24, color: theme.colorScheme.primary.withAlpha(150))),
                Positioned(bottom: 10, left: -10, child: Icon(Icons.lightbulb, size: 28, color: Colors.orange.withAlpha(150))),
                Positioned(top: 20, left: 10, child: Icon(Icons.auto_awesome, size: 20, color: Colors.blue.withAlpha(150))),
              ],
            ),
            const SizedBox(height: 16),
            const Text('Panduan Bermain', textAlign: TextAlign.center, style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
            const SizedBox(height: 32),
            // Centering the items using a constrained container
            Container(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  _buildGuideItem(Icons.timer, 'Waktu Anda hanya 15 detik per soal.'),
                  _buildGuideItem(Icons.quiz, 'Terdapat ${_allEntries.length} soal pilihan ganda.'),
                  _buildGuideItem(Icons.stars, 'Dapatkan skor minimal 6 untuk lulus!'),
                  _buildGuideItem(Icons.music_note, 'Musik latar akan menemanimu bermain.'),
                ],
              ),
            ),
            const SizedBox(height: 48),
            Center(
              child: ElevatedButton.icon(
                onPressed: _startNewGame, 
                icon: const Icon(Icons.play_circle_filled, size: 28),
                label: const Text('MULAI', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 32),
                  backgroundColor: theme.colorScheme.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  elevation: 8,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuizView(ThemeData theme) {
    final currentWord = _allEntries[_currentQuestionIndex];
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: _secondsRemaining / 15,
              minHeight: 10,
              backgroundColor: Colors.grey.shade200,
              valueColor: AlwaysStoppedAnimation<Color>(_secondsRemaining > 5 ? Colors.green : Colors.red),
            ),
          ),
          const SizedBox(height: 8),
          Text('Waktu: $_secondsRemaining detik', textAlign: TextAlign.right, style: TextStyle(fontWeight: FontWeight.bold, color: _secondsRemaining > 5 ? Colors.black54 : Colors.red)),
          const SizedBox(height: 16),
          Text('Soal ${_currentQuestionIndex + 1} dari ${_allEntries.length}', textAlign: TextAlign.center),
          const Spacer(),
          const Text('Apa arti dari kata:', textAlign: TextAlign.center, style: TextStyle(fontSize: 16)),
          Text(currentWord.entri.toUpperCase(), textAlign: TextAlign.center, style: TextStyle(fontSize: 42, fontWeight: FontWeight.bold, color: theme.colorScheme.primary)),
          const Spacer(),
          ..._options.map((opt) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: ElevatedButton(
              onPressed: () {
                _playSound('click.mp3');
                _checkAnswer(opt);
              },
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: Text(opt, style: const TextStyle(fontSize: 18), textAlign: TextAlign.center),
            ),
          )),
          const Spacer(),
        ],
      ),
    );
  }

  Widget _buildGameOverView(ThemeData theme) {
    final bool isSuccess = _score >= 6;
    return Stack(
      alignment: Alignment.topCenter,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight - 48),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(isSuccess ? Icons.emoji_events : Icons.menu_book_rounded, size: 120, color: isSuccess ? Colors.amber : Colors.blueGrey),
                    const SizedBox(height: 24),
                    Text(isSuccess ? 'Kerja Bagus, Tingkatkan!' : 'Belajar Lagi Yaa!', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
                    const SizedBox(height: 8),
                    Text('Skor Kamu: $_score / ${_allEntries.length}', style: const TextStyle(fontSize: 18)),
                    const SizedBox(height: 32),
                    OutlinedButton.icon(
                      onPressed: () => setState(() => _showAnswerKey = !_showAnswerKey),
                      icon: Icon(_showAnswerKey ? Icons.expand_less : Icons.visibility),
                      label: Text(_showAnswerKey ? 'Tutup Kunci Jawaban' : 'Lihat Kunci Jawaban'),
                    ),
                    if (_showAnswerKey) ...[
                      const SizedBox(height: 16),
                      ..._gameResults.map((res) => Card(
                        color: res['status'] == 'Benar' ? Colors.green.shade50 : Colors.red.shade50,
                        child: ListTile(
                          title: Text('${res['kata']} = ${res['jawabanBenar']}', style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text('Jawabanmu: ${res['jawabanUser']}'),
                          trailing: Icon(res['status'] == 'Benar' ? Icons.check_circle : Icons.cancel, color: res['status'] == 'Benar' ? Colors.green : Colors.red),
                        ),
                      )),
                    ],
                    const SizedBox(height: 32),
                    Center(
                      child: ElevatedButton.icon(
                        onPressed: _startNewGame, 
                        icon: const Icon(Icons.play_arrow, size: 35), 
                        label: const Text('Main Lagi', style: TextStyle(fontSize: 18)),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                          backgroundColor: theme.colorScheme.primary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ),
                    const SizedBox(height: 100), // Memberi ruang ekstra agar tidak tertutup navigasi
                  ],
                ),
              ),
            );
          }
        ),
        ConfettiWidget(
          confettiController: _confettiController,
          blastDirectionality: BlastDirectionality.explosive,
          shouldLoop: false,
          colors: const [Colors.green, Colors.blue, Colors.pink, Colors.orange, Colors.purple],
        ),
      ],
    );
  }

  Widget _buildGuideItem(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Row(
        mainAxisSize: MainAxisSize.min, // Menyesuaikan dengan konten agar bisa ditengah
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: Colors.blueGrey, size: 28),
          const SizedBox(width: 16),
          Text(text, style: const TextStyle(fontSize: 16)),
        ],
      ),
    );
  }
}

class FavoritesPage extends StatefulWidget {
  final DatabaseService dbService;
  const FavoritesPage({super.key, required this.dbService});

  @override
  State<FavoritesPage> createState() => _FavoritesPageState();
}

class _FavoritesPageState extends State<FavoritesPage> {
  List<WordEntry> _favorites = [];
  bool _isLoading = true;
  final FlutterTts _flutterTts = FlutterTts();
  int? _speakingWordId;

  @override
  void initState() {
    super.initState();
    _flutterTts.setCompletionHandler(() {
      if (mounted) setState(() => _speakingWordId = null);
    });
    _flutterTts.setErrorHandler((msg) {
      if (mounted) setState(() => _speakingWordId = null);
    });
    _loadFavorites();
  }

  Future<void> _speak(WordEntry word) async {
    setState(() => _speakingWordId = word.id);
    await _flutterTts.setLanguage("id-ID");
    await _flutterTts.setPitch(1.0);
    // Konversi ke lowercase agar TTS tidak mengeja per huruf (initialism)
    await _flutterTts.speak(word.entri.toLowerCase());
  }

  Future<void> _loadFavorites() async {
    setState(() => _isLoading = true);
    final favs = await widget.dbService.getFavoriteEntries();
    if (mounted) {
      setState(() {
        _favorites = favs;
        _isLoading = false;
      });
    }
  }

  String _formatSentence(String? text) {
    if (text == null || text.isEmpty) return "-";
    final trimmed = text.trim();
    if (trimmed.length <= 1) return trimmed.toUpperCase();
    return trimmed[0].toUpperCase() + trimmed.substring(1).toLowerCase();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('KATA FAVORIT', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: theme.colorScheme.primary,
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _favorites.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.favorite_border, size: 80, color: Colors.grey.shade400),
                      const SizedBox(height: 16),
                      const Text('Belum ada kata favorit.', style: TextStyle(color: Colors.grey)),
                    ],
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(8),
                  itemCount: _favorites.length,
                  separatorBuilder: (context, index) => const Divider(),
                  itemBuilder: (context, index) {
                    final word = _favorites[index];
                    final isSpeaking = _speakingWordId == word.id;
                    return ListTile(
                      title: Text(word.entri.toUpperCase(), style: TextStyle(fontWeight: FontWeight.bold, color: theme.colorScheme.primary)),
                      subtitle: Text(word.definisi.map((d) => _formatSentence(d.arti)).join('; ')),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: Icon(Icons.volume_up, color: isSpeaking ? Colors.blue : Colors.grey),
                            onPressed: () => _speak(word),
                          ),
                          IconButton(
                            icon: const Icon(Icons.favorite, color: Colors.red),
                            onPressed: () async {
                              await widget.dbService.toggleFavorite(word);
                              _loadFavorites();
                            },
                          ),
                        ],
                      ),
                      onTap: () => _showDetailDialog(word),
                    );
                  },
                ),
    );
  }

  void _showDetailDialog(WordEntry word) {
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          final isSpeaking = _speakingWordId == word.id;
          return AlertDialog(
            title: Row(
              children: [
                IconButton(
                  icon: Icon(Icons.volume_up, color: isSpeaking ? Colors.blue : Colors.grey),
                  onPressed: () async {
                    await _speak(word);
                    setDialogState(() {});
                  },
                ),
                Expanded(child: Text('${word.entri.toUpperCase()} ${word.homonimKe ?? ''}')),
                IconButton(
                  icon: Icon(
                    word.isFavorite ? Icons.favorite : Icons.favorite_border,
                    color: word.isFavorite ? Colors.red : null,
                  ),
                  onPressed: () async {
                    await widget.dbService.toggleFavorite(word);
                    setDialogState(() {});
                    _loadFavorites();
                  },
                ),
              ],
            ),
            content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Dialek: ${word.dialek}', style: const TextStyle(color: Colors.grey)),
                const SizedBox(height: 4),
                Text('Kelas Kata: ${_formatSentence(word.kelasKata)}', style: const TextStyle(fontStyle: FontStyle.italic, color: Colors.grey)),
                const Divider(),
                const Text('Definisi:', style: TextStyle(fontWeight: FontWeight.bold)),
                ...word.definisi.map((d) => Padding(
                      padding: const EdgeInsets.only(top: 8.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          RichText(
                            text: TextSpan(
                              style: const TextStyle(color: Colors.black87, fontSize: 14),
                              children: [
                                const TextSpan(text: '• '),
                                TextSpan(
                                  text: _formatSentence(d.arti),
                                  style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blueGrey),
                                ),
                              ],
                            ),
                          ),
                          if (d.contohPenggunaan?.kalimatBiak != null && d.contohPenggunaan!.kalimatBiak!.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(left: 12.0),
                              child: Text('Contoh: ${d.contohPenggunaan!.kalimatBiak}', style: const TextStyle(color: Colors.grey, fontSize: 13, fontStyle: FontStyle.italic)),
                            ),
                          if (d.contohPenggunaan?.terjemahanIndonesia != null && d.contohPenggunaan!.terjemahanIndonesia!.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(left: 12.0),
                              child: Text('Artinya: ${_formatSentence(d.contohPenggunaan!.terjemahanIndonesia)}', style: const TextStyle(color: Colors.grey, fontSize: 13, fontStyle: FontStyle.italic)),
                            ),
                        ],
                      ),
                    )),
                if (word.subEntri.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  const Text('Sub-Entri:', style: TextStyle(fontWeight: FontWeight.bold)),
                  ...word.subEntri.map((s) => Padding(
                        padding: const EdgeInsets.only(top: 8.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            RichText(
                              text: TextSpan(
                                style: const TextStyle(color: Colors.black87, fontSize: 14),
                                children: [
                                  const TextSpan(text: '• '),
                                  TextSpan(
                                    text: '${s.frasa.toUpperCase()}: ',
                                    style: const TextStyle(fontWeight: FontWeight.w500),
                                  ),
                                  TextSpan(
                                    text: _formatSentence(s.arti),
                                    style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blueGrey),
                                  ),
                                ],
                              ),
                            ),
                            if (s.contohPenggunaan?.kalimatBiak != null && s.contohPenggunaan!.kalimatBiak!.isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(left: 12.0),
                                child: Text('Contoh: ${s.contohPenggunaan!.kalimatBiak}', 
                                     style: const TextStyle(color: Colors.grey, fontSize: 13, fontStyle: FontStyle.italic)),
                              ),
                            if (s.contohPenggunaan?.terjemahanIndonesia != null && s.contohPenggunaan!.terjemahanIndonesia!.isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(left: 12.0),
                                child: Text('Artinya: ${_formatSentence(s.contohPenggunaan!.terjemahanIndonesia)}', 
                                     style: const TextStyle(color: Colors.grey, fontSize: 13, fontStyle: FontStyle.italic)),
                              ),
                          ],
                        ),
                      )),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Tutup')),
          ],
        );
      },
    ),
  );
}
}

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('INFO APLIKASI', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: theme.colorScheme.primary,
        centerTitle: true,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withAlpha(20),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: ClipOval(
                child: Image.asset('assets/launcher_icon.jpg', fit: BoxFit.cover),
              ),
            ),
            const SizedBox(height: 16),
            const Text('WosByak v1.0.0', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const Padding(
              padding: EdgeInsets.all(32.0),
              child: Text('Kamus Bahasa Biak - Indonesia digital untuk pelestarian budaya Papua.', textAlign: TextAlign.center),
            ),
          ],
        ),
      ),
    );
  }
}

class SettingsPage extends StatefulWidget {
  final DatabaseService dbService;
  const SettingsPage({super.key, required this.dbService});
  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  int _count = 0;
  bool _isSyncing = false;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  void _refresh() async {
    final c = await widget.dbService.getDataCount();
    if (mounted) {
      setState(() {
        _count = c;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('PENGATURAN', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: theme.colorScheme.primary,
        centerTitle: true,
      ),
      body: ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.edit_note, color: Colors.green),
            title: const Text('Kelola Daftar Kata'),
            subtitle: const Text('Tambah, edit, atau hapus entri'),
            onTap: () async {
              await Navigator.push(context, MaterialPageRoute(builder: (_) => ManageEntriesPage(dbService: widget.dbService)));
              _refresh();
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.storage),
            title: const Text('Status Data'),
            subtitle: Text('$_count kosakata terdaftar'),
            trailing: IconButton(icon: const Icon(Icons.refresh), onPressed: _refresh),
          ),
          ListTile(
            leading: const Icon(Icons.sync, color: Colors.blue),
            title: const Text('Sinkronisasi Ulang'),
            subtitle: const Text('Impor dari file data-kamus.json'),
            onTap: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Sinkronisasi Ulang?'),
                  content: const Text('Tindakan ini akan memuat ulang seluruh data dari file data-kamus.json ke database. Lanjutkan?'),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
                    TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Ya, Sinkronkan')),
                  ],
                ),
              );

              if (confirm == true) {
                setState(() => _isSyncing = true);
                final res = await widget.dbService.importFromJson();
                _refresh();
                setState(() => _isSyncing = false);
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res)));
              }
            },
          ),
          ListTile(
            leading: const Icon(Icons.save_as, color: Colors.purple),
            title: const Text('Update JSON Proyek (Dev Only)'),
            onTap: () async {
              final res = await widget.dbService.syncToProjectSource();
              if (!mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res)));
            },
          ),
          ListTile(
            leading: const Icon(Icons.code, color: Colors.orange),
            title: const Text('Ekspor ke JSON'),
            onTap: () => widget.dbService.exportData('json'),
          ),
          if (_isSyncing) const LinearProgressIndicator(),
        ],
      ),
    );
  }
}

class ManageEntriesPage extends StatefulWidget {
  final DatabaseService dbService;
  const ManageEntriesPage({super.key, required this.dbService});

  @override
  State<ManageEntriesPage> createState() => _ManageEntriesPageState();
}

class _ManageEntriesPageState extends State<ManageEntriesPage> {
  List<WordEntry> _allEntries = [];
  final Set<int> _selectedIds = {};
  bool _isLoading = true;
  bool _isSelectionMode = false;
  String _searchQuery = "";
  
  String _selectedDialect = 'Semua';
  String _selectedKelasKata = 'Semua';

  @override
  void initState() {
    super.initState();
    _loadEntries();
  }

  Future<void> _loadEntries() async {
    setState(() => _isLoading = true);
    final entries = await widget.dbService.getAllEntries();
    entries.sort((a, b) {
      final comp = a.entri.toLowerCase().compareTo(b.entri.toLowerCase());
      if (comp != 0) return comp;
      return (a.homonimKe ?? 0).compareTo(b.homonimKe ?? 0);
    });
    if (mounted) {
      setState(() {
        _allEntries = entries;
        _isLoading = false;
      });
    }
  }

  void _toggleSelection(int id) {
    setState(() {
      if (_selectedIds.contains(id)) {
        _selectedIds.remove(id);
        if (_selectedIds.isEmpty) _isSelectionMode = false;
      } else {
        _selectedIds.add(id);
        _isSelectionMode = true;
      }
    });
  }

  Future<void> _deleteSelected() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Sekaligus?'),
        content: Text('Hapus ${_selectedIds.length} entri yang dipilih?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Hapus Semua'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      setState(() => _isLoading = true);
      for (var id in _selectedIds) {
        await widget.dbService.deleteWordEntry(id);
      }
      _selectedIds.clear();
      _isSelectionMode = false;
      await _loadEntries();
    }
  }

  String _formatSentence(String? text) {
    if (text == null || text.isEmpty) return "-";
    final trimmed = text.trim();
    if (trimmed.length <= 1) return trimmed.toUpperCase();
    return trimmed[0].toUpperCase() + trimmed.substring(1).toLowerCase();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    final uniqueDialectsSet = <String>{'Semua', 'Umum'};
    for (var e in _allEntries) {
      if (e.dialek.isNotEmpty) {
        final parts = e.dialek.split(',').map((d) => d.trim()).where((d) => d.isNotEmpty);
        uniqueDialectsSet.addAll(parts);
      }
    }
    final dialects = uniqueDialectsSet.toList()
      ..sort((a, b) {
        if (a == 'Semua') return -1;
        if (b == 'Semua') return 1;
        if (a == 'Umum') return -1;
        if (b == 'Umum') return 1;
        return a.toLowerCase().compareTo(b.toLowerCase());
      });

    final uniqueKelasSet = <String>{'Semua'};
    for (var e in _allEntries) {
      if (e.kelasKata.isNotEmpty && e.kelasKata != '-') {
        uniqueKelasSet.add(e.kelasKata.trim());
      }
    }
    final kelasKatas = uniqueKelasSet.toList()
      ..sort((a, b) {
        if (a == 'Semua') return -1;
        if (b == 'Semua') return 1;
        return a.toLowerCase().compareTo(b.toLowerCase());
      });

    final filtered = _allEntries.where((e) {
      final matchSearch = e.entri.toLowerCase().contains(_searchQuery.toLowerCase());
      final matchDialect = _selectedDialect == 'Semua' || e.dialek.toLowerCase().contains(_selectedDialect.toLowerCase());
      final matchKelas = _selectedKelasKata == 'Semua' || e.kelasKata == _selectedKelasKata;
      return matchSearch && matchDialect && matchKelas;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(_isSelectionMode ? '${_selectedIds.length} Terpilih' : 'KELOLA DATA', 
          style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: theme.colorScheme.primary,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          if (_isSelectionMode)
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.white),
              onPressed: _deleteSelected,
            ),
          if (_isSelectionMode)
            IconButton(
              icon: const Icon(Icons.close, color: Colors.white),
              onPressed: () => setState(() {
                _isSelectionMode = false;
                _selectedIds.clear();
              }),
            ),
        ],
      ),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator())
        : Column(
            children: [
              Container(
                color: theme.colorScheme.primary,
                padding: const EdgeInsets.all(12),
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'Cari kata...',
                    prefixIcon: const Icon(Icons.search),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                    contentPadding: const EdgeInsets.symmetric(vertical: 0),
                  ),
                  onChanged: (val) => setState(() => _searchQuery = val),
                ),
              ),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                child: Row(
                  children: [
                    _buildFilterChip('Dialek:', dialects, _selectedDialect, (v) => setState(() => _selectedDialect = v)),
                    const SizedBox(width: 16),
                    _buildFilterChip('Kelas:', kelasKatas, _selectedKelasKata, (v) => setState(() => _selectedKelasKata = v)),
                  ],
                ),
              ),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                color: Colors.grey.shade100,
                child: Text(
                  'Total: ${_allEntries.length} | Hasil Filter: ${filtered.length}',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                ),
              ),
              Expanded(
                child: ListView.separated(
                  itemCount: filtered.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final entry = filtered[index];
                    final isSelected = _selectedIds.contains(entry.id);
                    return ListTile(
                      selected: isSelected,
                      leading: _isSelectionMode 
                        ? Checkbox(value: isSelected, onChanged: (_) => _toggleSelection(entry.id))
                        : CircleAvatar(child: Text(entry.entri.isNotEmpty ? entry.entri[0].toUpperCase() : '?')),
                      title: Text(entry.entri.toUpperCase(), style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text(entry.definisi.isNotEmpty ? _formatSentence(entry.definisi.first.arti) : '-', maxLines: 1),
                      onLongPress: () => _toggleSelection(entry.id),
                      onTap: () async {
                        if (_isSelectionMode) {
                          _toggleSelection(entry.id);
                        } else {
                          final res = await Navigator.push(context, MaterialPageRoute(
                            builder: (_) => WordEntryFormPage(dbService: widget.dbService, entry: entry),
                          ));
                          if (res == true) _loadEntries();
                        }
                      },
                      trailing: _isSelectionMode ? null : const Icon(Icons.chevron_right),
                    );
                  },
                ),
              ),
            ],
          ),
      floatingActionButton: _isSelectionMode ? null : FloatingActionButton(
        onPressed: () async {
          final res = await Navigator.push(context, MaterialPageRoute(
            builder: (_) => WordEntryFormPage(dbService: widget.dbService),
          ));
          if (res == true) _loadEntries();
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildFilterChip(String label, List<String> items, String selected, Function(String) onSelected) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
        const SizedBox(width: 8),
        ...items.map((item) => Padding(
          padding: const EdgeInsets.only(right: 4),
          child: ChoiceChip(
            label: Text(item, style: const TextStyle(fontSize: 11)),
            selected: selected == item,
            onSelected: (_) => onSelected(item),
          ),
        )),
      ],
    );
  }
}

class WordEntryFormPage extends StatefulWidget {
  final DatabaseService dbService;
  final WordEntry? entry;
  const WordEntryFormPage({super.key, required this.dbService, this.entry});

  @override
  State<WordEntryFormPage> createState() => _WordEntryFormPageState();
}

class _WordEntryFormPageState extends State<WordEntryFormPage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _idKamusController;
  late TextEditingController _entriController;
  late TextEditingController _homonimController;
  String? _selectedKelasKata;
  
  final List<String> _availableDialects = ['Umum', 'Korido', 'Manwor', 'Meos War', 'Numfor', 'Samber', 'Sopen', 'Sor', 'Urembori'];
  final List<String> _availableKelasKata = ['Benda', 'Kerja', 'Sifat', 'Keterangan', 'Ganti', 'Depan', 'Sambung', 'Bilangan', 'Seru'];
  late List<String> _selectedDialects;
  
  late List<Definisi> _definisiList;
  late List<SubEntri> _subEntriList;

  @override
  void initState() {
    super.initState();
    _idKamusController = TextEditingController(text: widget.entry?.idKamus ?? 'Memuat ID...');
    _entriController = TextEditingController(text: widget.entry?.entri ?? '');
    _homonimController = TextEditingController(text: widget.entry?.homonimKe?.toString() ?? '');
    
    _selectedKelasKata = widget.entry?.kelasKata;
    if (_selectedKelasKata != null && !_availableKelasKata.contains(_selectedKelasKata)) {
      _selectedKelasKata = null; // Reset if invalid value in DB
    }
    
    _selectedDialects = (widget.entry?.dialek ?? 'Umum')
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
    
    if (widget.entry == null) {
      _loadAutoId();
    }

    _definisiList = widget.entry != null 
        ? List.from(widget.entry!.definisi.map((d) => Definisi()
            ..arti = d.arti
            ..contohPenggunaan = d.contohPenggunaan != null 
                ? (ContohPenggunaan()
                    ..kalimatBiak = d.contohPenggunaan!.kalimatBiak
                    ..terjemahanIndonesia = d.contohPenggunaan!.terjemahanIndonesia)
                : ContohPenggunaan()))
        : [Definisi()..arti = ''..contohPenggunaan = ContohPenggunaan()];

    _subEntriList = widget.entry != null 
        ? List.from(widget.entry!.subEntri.map((s) => SubEntri()
            ..frasa = s.frasa
            ..kelasKata = s.kelasKata
            ..arti = s.arti
            ..contohPenggunaan = s.contohPenggunaan != null 
                ? (ContohPenggunaan()
                    ..kalimatBiak = s.contohPenggunaan!.kalimatBiak
                    ..terjemahanIndonesia = s.contohPenggunaan!.terjemahanIndonesia)
                : ContohPenggunaan()))
        : [];
  }

  Future<void> _loadAutoId() async {
    final nextId = await widget.dbService.generateAutoIdKamus();
    if (mounted) {
      setState(() {
        _idKamusController.text = nextId;
      });
    }
  }

  String _formatSentence(String? text) {
    if (text == null || text.isEmpty) return "";
    final trimmed = text.trim();
    if (trimmed.length <= 1) return trimmed.toUpperCase();
    return trimmed[0].toUpperCase() + trimmed.substring(1).toLowerCase();
  }

  void _clearForm() {
    _entriController.clear();
    _homonimController.clear();
    _selectedDialects = ['Umum'];
    _selectedKelasKata = null;
    _definisiList = [Definisi()..arti = ''..contohPenggunaan = ContohPenggunaan()];
    _subEntriList = [];
    _loadAutoId(); // Muat ID baru
    setState(() {});
  }

  void _save() async {
    if (!_formKey.currentState!.validate()) return;

    // Normalisasi Entri: UPPERCASE & Trim
    final normalizedEntri = _entriController.text.trim().toUpperCase();

    final isDup = await widget.dbService.checkDuplicate(
      normalizedEntri, 
      int.tryParse(_homonimController.text), 
      _selectedDialects.join(', '),
      excludeId: widget.entry?.id
    );

    if (isDup && mounted) {
      final confirm = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Data Duplikat'),
          content: const Text('Kata dengan entri, homonim, dan dialek yang sama sudah ada. Tetap simpan?'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
            TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Tetap Simpan')),
          ],
        ),
      );
      if (confirm != true) return;
    }

    String finalIdKamus = _idKamusController.text;
    if (finalIdKamus.isEmpty || finalIdKamus == 'Memuat ID...') {
      finalIdKamus = await widget.dbService.generateAutoIdKamus();
    }

    // Normalisasi Kolom Lain: Sentence Case & Trim
    final id = widget.entry?.id ?? widget.dbService.getNextId();
    final newEntry = WordEntry(id: id)
      ..idKamus = finalIdKamus
      ..entri = normalizedEntri
      ..homonimKe = int.tryParse(_homonimController.text)
      ..dialek = _selectedDialects.isEmpty ? "Umum" : _selectedDialects.join(', ')
      ..kelasKata = _selectedKelasKata ?? ""
      ..definisi = _definisiList.map((d) {
        d.arti = _formatSentence(d.arti);
        if (d.contohPenggunaan != null) {
          d.contohPenggunaan!.terjemahanIndonesia = _formatSentence(d.contohPenggunaan!.terjemahanIndonesia);
        }
        return d;
      }).toList()
      ..subEntri = _subEntriList.map((s) {
        s.frasa = s.frasa.trim().toUpperCase();
        s.arti = _formatSentence(s.arti);
        if (s.contohPenggunaan != null) {
          s.contohPenggunaan!.terjemahanIndonesia = _formatSentence(s.contohPenggunaan!.terjemahanIndonesia);
        }
        return s;
      }).toList();

    await widget.dbService.saveWordEntry(newEntry);
    
    if (mounted) {
      // Jika ini adalah mode EDIT, kita langsung keluar saja
      if (widget.entry != null) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Perubahan berhasil disimpan!')));
        Navigator.pop(context, true);
        return;
      }

      // Jika TAMBAH BARU, tampilkan opsi
      final theme = Theme.of(context);
      final choice = await showDialog<String>(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.check_circle, color: Colors.green),
              SizedBox(width: 10),
              Text('Berhasil Simpan'),
            ],
          ),
          content: Text('Kata "$normalizedEntri" telah ditambahkan ke database.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, 'done'),
              child: const Text('SELESAI'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, 'more'),
              style: ElevatedButton.styleFrom(backgroundColor: theme.colorScheme.primary, foregroundColor: Colors.white),
              child: const Text('TAMBAH LAGI'),
            ),
          ],
        ),
      );

      if (choice == 'more') {
        _clearForm();
      } else {
        Navigator.pop(context, true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.entry == null ? 'Tambah Kata' : 'Edit Kata'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _idKamusController,
                    readOnly: true,
                    decoration: const InputDecoration(
                      labelText: 'ID Kamus (Otomatis)', 
                      border: OutlineInputBorder(),
                      fillColor: Color(0xFFF5F5F5),
                      filled: true,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                SizedBox(
                  width: 80,
                  child: TextFormField(
                    controller: _homonimController,
                    decoration: const InputDecoration(labelText: 'Homonim', border: OutlineInputBorder()),
                    keyboardType: TextInputType.number,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _entriController,
              decoration: const InputDecoration(labelText: 'Entri (Kata Biak)', border: OutlineInputBorder()),
              validator: (v) => v!.isEmpty ? 'Wajib diisi' : null,
            ),
            const SizedBox(height: 16),
            InputDecorator(
              decoration: const InputDecoration(
                labelText: 'Dialek',
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
              child: Wrap(
                spacing: 8,
                runSpacing: 0,
                children: _availableDialects.map((d) {
                  final isSelected = _selectedDialects.contains(d);
                  return FilterChip(
                    label: Text(d, style: TextStyle(fontSize: 12, color: isSelected ? Colors.white : Colors.black)),
                    selected: isSelected,
                    selectedColor: theme.colorScheme.primary,
                    checkmarkColor: Colors.white,
                    onSelected: (bool selected) {
                      setState(() {
                        if (selected) {
                          _selectedDialects.add(d);
                        } else {
                          _selectedDialects.remove(d);
                        }
                      });
                    },
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _selectedKelasKata,
              decoration: const InputDecoration(
                labelText: 'Kelas Kata',
                border: OutlineInputBorder(),
              ),
              items: _availableKelasKata.map((String value) {
                return DropdownMenuItem<String>(
                  value: value,
                  child: Text(value),
                );
              }).toList(),
              onChanged: (newValue) {
                setState(() {
                  _selectedKelasKata = newValue;
                });
              },
            ),
            const SizedBox(height: 24),
            
            const Text('DEFINISI & CONTOH', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const Divider(),
            ..._definisiList.asMap().entries.map((item) {
              int idx = item.key;
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              initialValue: _definisiList[idx].arti,
                              decoration: const InputDecoration(labelText: 'Arti Indonesia'),
                              onChanged: (v) => _definisiList[idx].arti = v,
                            ),
                          ),
                          IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => setState(() => _definisiList.removeAt(idx))),
                        ],
                      ),
                      TextFormField(
                        initialValue: _definisiList[idx].contohPenggunaan?.kalimatBiak,
                        decoration: const InputDecoration(labelText: 'Contoh Kalimat (Biak)'),
                        onChanged: (v) {
                          _definisiList[idx].contohPenggunaan ??= ContohPenggunaan();
                          _definisiList[idx].contohPenggunaan!.kalimatBiak = v;
                        },
                      ),
                      TextFormField(
                        initialValue: _definisiList[idx].contohPenggunaan?.terjemahanIndonesia,
                        decoration: const InputDecoration(labelText: 'Terjemahan (Indonesia)'),
                        onChanged: (v) {
                          _definisiList[idx].contohPenggunaan ??= ContohPenggunaan();
                          _definisiList[idx].contohPenggunaan!.terjemahanIndonesia = v;
                        },
                      ),
                    ],
                  ),
                ),
              );
            }),
            TextButton.icon(onPressed: () => setState(() => _definisiList.add(Definisi()..arti = ''..contohPenggunaan = ContohPenggunaan())), 
              icon: const Icon(Icons.add), label: const Text('Tambah Definisi')),

            const SizedBox(height: 24),
            const Text('SUB-ENTRI / FRASA', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const Divider(),
            ..._subEntriList.asMap().entries.map((item) {
              int idx = item.key;
              return Card(
                color: Colors.blueGrey.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              initialValue: _subEntriList[idx].frasa,
                              decoration: const InputDecoration(labelText: 'Frasa Biak'),
                              onChanged: (v) => _subEntriList[idx].frasa = v,
                            ),
                          ),
                          IconButton(icon: const Icon(Icons.delete), onPressed: () => setState(() => _subEntriList.removeAt(idx))),
                        ],
                      ),
                      TextFormField(
                        initialValue: _subEntriList[idx].arti,
                        decoration: const InputDecoration(labelText: 'Arti Frasa'),
                        onChanged: (v) => _subEntriList[idx].arti = v,
                      ),
                      TextFormField(
                        initialValue: _subEntriList[idx].contohPenggunaan?.kalimatBiak,
                        decoration: const InputDecoration(labelText: 'Contoh Kalimat (Biak)'),
                        onChanged: (v) {
                          _subEntriList[idx].contohPenggunaan ??= ContohPenggunaan();
                          _subEntriList[idx].contohPenggunaan!.kalimatBiak = v;
                        },
                      ),
                      TextFormField(
                        initialValue: _subEntriList[idx].contohPenggunaan?.terjemahanIndonesia,
                        decoration: const InputDecoration(labelText: 'Terjemahan (Indonesia)'),
                        onChanged: (v) {
                          _subEntriList[idx].contohPenggunaan ??= ContohPenggunaan();
                          _subEntriList[idx].contohPenggunaan!.terjemahanIndonesia = v;
                        },
                      ),
                    ],
                  ),
                ),
              );
            }),
            TextButton.icon(onPressed: () => setState(() => _subEntriList.add(SubEntri()..frasa = ''..arti = ''..contohPenggunaan = ContohPenggunaan())), 
              icon: const Icon(Icons.add), label: const Text('Tambah Sub-Entri')),
            
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: _save,
              style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(55), backgroundColor: theme.colorScheme.primary, foregroundColor: Colors.white),
              child: const Text('SIMPAN PERUBAHAN', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}
