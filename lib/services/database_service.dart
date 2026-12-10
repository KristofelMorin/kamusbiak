import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../models/word_entry.dart';
import 'cloud_sync_service.dart';

class DatabaseService {
  Isar? _isar;
  bool _isInitializing = false;

  /// Memori RAM lokal khusus untuk versi Web App (tanpa menyimpan ke storage browser)
  final List<WordEntry> _webInMemoryEntries = [];

  Isar get isar {
    if (kIsWeb) {
      throw Exception('Database Isar tidak digunakan pada versi Web.');
    }
    if (_isar == null) {
      throw Exception('Database belum diinisialisasi.');
    }
    return _isar!;
  }

  Future<void> init() async {
    if (_isInitializing) return;
    if (!kIsWeb && _isar != null) return;
    if (kIsWeb && _webInMemoryEntries.isNotEmpty) return;
    
    _isInitializing = true;
    
    try {
      if (kIsWeb) {
        // Pada Web App: Langsung ambil data terbaru dari Cloud API ke memori RAM
        final cloudEntries = await CloudSyncService().fetchEntriesFromCloud();
        if (cloudEntries != null && cloudEntries.isNotEmpty) {
          _webInMemoryEntries.clear();
          _webInMemoryEntries.addAll(cloudEntries);
          debugPrint('Web App: Loaded ${cloudEntries.length} entries from Cloud API.');
        } else {
          // Fallback ke data-kamus.json jika Cloud API belum diset/offline
          final String response = await rootBundle.loadString('data-kamus.json');
          final List<dynamic> data = json.decode(response) as List;
          _webInMemoryEntries.clear();
          for (int i = 0; i < data.length; i++) {
            final item = data[i] as Map<String, dynamic>;
            _webInMemoryEntries.add(WordEntry.fromJson(item, i + 1));
          }
          debugPrint('Web App: Loaded ${_webInMemoryEntries.length} entries from bundled JSON.');
        }
      } else {
        final dir = await getApplicationDocumentsDirectory();
        _isar = await Isar.open(
          schemas: [WordEntrySchema],
          directory: dir.path,
        );
        debugPrint('Database Isar opened successfully at: ${dir.path}');
        if (isar.wordEntrys.count() == 0) {
          await importFromJson();
        }
      }
    } catch (e) {
      debugPrint('Error init database: $e');
    } finally {
      _isInitializing = false;
    }
  }

  /// Memuat data dari JSON ke Database (Menghapus data lama)
  Future<String> importFromJson() async {
    try {
      String response;
      final devFile = File('/run/media/kali/Data/Application/kamusbiak/data-kamus.json');
      if (!kIsWeb && Platform.isLinux && await devFile.exists()) {
        response = await devFile.readAsString();
      } else {
        response = await rootBundle.loadString('data-kamus.json');
      }
      final List<dynamic> data = json.decode(response) as List;

      if (kIsWeb) {
        _webInMemoryEntries.clear();
        for (int i = 0; i < data.length; i++) {
          final item = data[i] as Map<String, dynamic>;
          _webInMemoryEntries.add(WordEntry.fromJson(item, i + 1));
        }
        return 'Berhasil memuat ${data.length} entri ke memori Web.';
      }

      if (_isar == null) return 'Database belum siap.';
      await isar.writeAsync((isar) {
        final col = isar.wordEntrys;
        col.clear();
        final List<WordEntry> entries = [];
        for (var item in data) {
          final id = col.autoIncrement();
          entries.add(WordEntry.fromJson(item as Map<String, dynamic>, id));
        }
        col.putAll(entries);
      });
      
      return 'Berhasil memuat ${data.length} entri dari JSON ke Database.';
    } catch (e) {
      debugPrint('Error importFromJson: $e');
      return 'Gagal impor: $e';
    }
  }

  Future<int> getDataCount() async {
    if (kIsWeb) return _webInMemoryEntries.length;
    if (_isar == null) return 0;
    return isar.wordEntrys.count();
  }

  Future<void> clearAllData() async {
    if (kIsWeb) {
      _webInMemoryEntries.clear();
      return;
    }
    if (_isar == null) return;
    await isar.writeAsync((isar) => isar.wordEntrys.clear());
  }

  Future<List<WordEntry>> getAllEntries() async {
    List<WordEntry> entries;
    if (kIsWeb) {
      entries = List.from(_webInMemoryEntries);
    } else {
      if (_isar == null) return [];
      entries = await isar.wordEntrys.where().findAll();
    }

    entries.sort((a, b) {
      final comp = a.entri.toLowerCase().compareTo(b.entri.toLowerCase());
      if (comp != 0) return comp;
      return (a.homonimKe ?? 0).compareTo(b.homonimKe ?? 0);
    });
    return entries;
  }

  Future<String> generateAutoIdKamus() async {
    final entries = await getAllEntries();
    int maxNum = 0;
    final regExp = RegExp(r'BIAK_(\d+)');
    
    for (var entry in entries) {
      if (entry.idKamus != null) {
        final match = regExp.firstMatch(entry.idKamus!);
        if (match != null) {
          int num = int.parse(match.group(1)!);
          if (num > maxNum) maxNum = num;
        }
      }
    }
    return 'BIAK_${(maxNum + 1).toString().padLeft(3, '0')}';
  }

  Future<bool> checkDuplicate(String entri, int? homonim, String dialek, {int? excludeId}) async {
    if (kIsWeb) {
      return _webInMemoryEntries.any((e) =>
        e.entri.toLowerCase() == entri.toLowerCase() &&
        e.dialek.toLowerCase() == dialek.toLowerCase() &&
        e.homonimKe == homonim &&
        e.id != excludeId
      );
    }
    if (_isar == null) return false;
    final results = await isar.wordEntrys.where()
      .entriEqualTo(entri, caseSensitive: false)
      .and()
      .dialekEqualTo(dialek, caseSensitive: false)
      .findAll();
    
    return results.any((e) => e.homonimKe == homonim && e.id != excludeId);
  }

  Future<void> saveWordEntry(WordEntry entry) async {
    if (kIsWeb) {
      final index = _webInMemoryEntries.indexWhere((e) => e.id == entry.id || (e.idKamus != null && e.idKamus == entry.idKamus));
      if (index >= 0) {
        _webInMemoryEntries[index] = entry;
      } else {
        _webInMemoryEntries.add(entry);
      }
      return;
    }
    if (_isar == null) return;
    await isar.writeAsync((isar) => isar.wordEntrys.put(entry));
  }

  Future<void> toggleFavorite(WordEntry entry) async {
    if (kIsWeb) {
      entry.isFavorite = !entry.isFavorite;
      return;
    }
    if (_isar == null) return;
    entry.isFavorite = !entry.isFavorite;
    await isar.writeAsync((isar) {
      isar.wordEntrys.put(entry);
    });
  }

  Future<List<WordEntry>> getFavoriteEntries() async {
    List<WordEntry> entries;
    if (kIsWeb) {
      entries = _webInMemoryEntries.where((e) => e.isFavorite).toList();
    } else {
      if (_isar == null) return [];
      entries = await isar.wordEntrys.where().isFavoriteEqualTo(true).findAll();
    }
    entries.sort((a, b) {
      final comp = a.entri.toLowerCase().compareTo(b.entri.toLowerCase());
      if (comp != 0) return comp;
      return (a.homonimKe ?? 0).compareTo(b.homonimKe ?? 0);
    });
    return entries;
  }

  Future<void> deleteWordEntry(int id) async {
    if (kIsWeb) {
      _webInMemoryEntries.removeWhere((e) => e.id == id);
      return;
    }
    if (_isar == null) return;
    await isar.writeAsync((isar) => isar.wordEntrys.delete(id));
  }

  int getNextId() {
    if (kIsWeb) {
      int maxId = 0;
      for (var e in _webInMemoryEntries) {
        if (e.id > maxId) maxId = e.id;
      }
      return maxId + 1;
    }
    return isar.wordEntrys.autoIncrement();
  }

  Future<List<WordEntry>> searchWords(String query) async {
    if (query.isEmpty) return [];
    final cleanQuery = query.trim().toLowerCase();
    
    final allWords = await getAllEntries();
    
    return allWords.where((word) {
      if (word.entri.toLowerCase().contains(cleanQuery)) return true;
      if (word.definisi.any((d) => d.arti.toLowerCase().contains(cleanQuery))) return true;
      if (word.subEntri.any((s) => 
        s.frasa.toLowerCase().contains(cleanQuery) || 
        s.arti.toLowerCase().contains(cleanQuery)
      )) return true;
      return false;
    }).toList();
  }

  Future<void> exportData(String format) async {
    if (kIsWeb) return;
    final entries = await getAllEntries();
    final directory = await getTemporaryDirectory();
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final filePath = '${directory.path}/kamus_biak_export_$timestamp.$format';
    final file = File(filePath);

    if (format == 'json') {
      final jsonList = _mapToJson(entries);
      const encoder = JsonEncoder.withIndent('  ');
      await file.writeAsString(encoder.convert(jsonList));
    } else {
      StringBuffer csv = StringBuffer();
      csv.writeln('ID,Entri,Homonim,Dialek,Kelas Kata,Definisi Utama,Contoh Biak,Terjemahan Contoh');
      for (var e in entries) {
        final def = e.definisi.isNotEmpty ? e.definisi.first : null;
        csv.writeln('${e.idKamus},"${e.entri}",${e.homonimKe ?? ""},"${e.dialek}","${e.kelasKata}","${def?.arti ?? ""}","${def?.contohPenggunaan?.kalimatBiak ?? ""}","${def?.contohPenggunaan?.terjemahanIndonesia ?? ""}"');
      }
      await file.writeAsString(csv.toString());
    }

    await Share.shareXFiles([XFile(filePath)], text: 'Export Data Kamus Biak ($format)');
  }

  List<Map<String, dynamic>> _mapToJson(List<WordEntry> entries) {
    return entries.map((e) => {
      "id": e.idKamus,
      "entri": e.entri,
      "homonim_ke": e.homonimKe,
      "dialek": e.dialek,
      "kelas_kata": e.kelasKata,
      "definisi": e.definisi.map((d) => {
        "arti": d.arti,
        "contoh_penggunaan": {
          "kalimat_biak": d.contohPenggunaan?.kalimatBiak ?? "",
          "terjemahan_indonesia": d.contohPenggunaan?.terjemahanIndonesia ?? ""
        }
      }).toList(),
      "sub_entri": e.subEntri.map((s) => {
        "frasa": s.frasa,
        "kelas_kata": s.kelasKata,
        "arti": s.arti,
        "contoh_penggunaan": {
          "kalimat_biak": s.contohPenggunaan?.kalimatBiak ?? "",
          "terjemahan_indonesia": s.contohPenggunaan?.terjemahanIndonesia ?? ""
        }
      }).toList()
    }).toList();
  }

  /// MENYIMPAN DATABASE KE FILE PROYEK (LOKAL LINUX)
  Future<String> syncToProjectSource() async {
    if (kIsWeb || !Platform.isLinux) return 'Fitur ini hanya tersedia di lingkungan Dev Linux.';
    
    try {
      final entries = await getAllEntries();
      final jsonList = _mapToJson(entries);
      const encoder = JsonEncoder.withIndent('  ');
      
      final file = File('/run/media/kali/Data/Application/kamusbiak/data-kamus.json');
      await file.writeAsString(encoder.convert(jsonList));
      
      return 'Berhasil memperbarui file data-kamus.json!';
    } catch (e) {
      return 'Gagal menyimpan ke file: $e';
    }
  }
}
