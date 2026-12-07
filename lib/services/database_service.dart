import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../models/word_entry.dart';

class DatabaseService {
  Isar? _isar;
  bool _isInitializing = false;

  Isar get isar {
    if (_isar == null) {
      throw Exception('Database belum diinisialisasi.');
    }
    return _isar!;
  }

  Future<void> init() async {
    if (_isar != null || _isInitializing) return;
    _isInitializing = true;
    
    try {
      final dir = await getApplicationDocumentsDirectory();
      _isar = await Isar.open(
        schemas: [WordEntrySchema],
        directory: dir.path,
      );
      debugPrint('Database Isar opened at: ${dir.path}');
      if (isar.wordEntrys.count() == 0) {
        await importFromJson();
      }
    } catch (e) {
      debugPrint('Error opening database: $e');
    } finally {
      _isInitializing = false;
    }
  }

  /// Memuat data dari JSON ke Database (Menghapus data lama)
  Future<String> importFromJson() async {
    if (_isar == null) return 'Database belum siap.';
    
    try {
      String response;
      final devFile = File('/run/media/kali/Data/Application/kamusbiak/data-kamus.json');
      if (!kIsWeb && Platform.isLinux && await devFile.exists()) {
        response = await devFile.readAsString();
      } else {
        response = await rootBundle.loadString('data-kamus.json');
      }
      final List<dynamic> data = json.decode(response) as List;

      // Gunakan writeAsync dengan benar untuk Isar 4.
      // Pastikan mengakses koleksi dari instance 'isar' lokal yang ada di dalam callback
      // untuk menghindari error "object is unsendable" antar isolate.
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
    if (_isar == null) return 0;
    return isar.wordEntrys.count();
  }

  Future<void> clearAllData() async {
    if (_isar == null) return;
    // Gunakan instance isar lokal di dalam writeAsync
    await isar.writeAsync((isar) => isar.wordEntrys.clear());
  }

  Future<List<WordEntry>> getAllEntries() async {
    if (_isar == null) return [];
    final entries = await isar.wordEntrys.where().findAll();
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
    if (_isar == null) return false;
    final results = await isar.wordEntrys.where()
      .entriEqualTo(entri, caseSensitive: false)
      .and()
      .dialekEqualTo(dialek, caseSensitive: false)
      .findAll();
    
    return results.any((e) => e.homonimKe == homonim && e.id != excludeId);
  }

  Future<void> saveWordEntry(WordEntry entry) async {
    if (_isar == null) return;
    await isar.writeAsync((isar) => isar.wordEntrys.put(entry));
  }

  Future<void> toggleFavorite(WordEntry entry) async {
    if (_isar == null) return;
    entry.isFavorite = !entry.isFavorite;
    // Gunakan instance isar lokal untuk keamanan Isolate
    await isar.writeAsync((isar) {
      isar.wordEntrys.put(entry);
    });
  }

  Future<List<WordEntry>> getFavoriteEntries() async {
    if (_isar == null) return [];
    final entries = await isar.wordEntrys.where().isFavoriteEqualTo(true).findAll();
    entries.sort((a, b) {
      final comp = a.entri.toLowerCase().compareTo(b.entri.toLowerCase());
      if (comp != 0) return comp;
      return (a.homonimKe ?? 0).compareTo(b.homonimKe ?? 0);
    });
    return entries;
  }

  Future<void> deleteWordEntry(int id) async {
    if (_isar == null) return;
    await isar.writeAsync((isar) => isar.wordEntrys.delete(id));
  }

  int getNextId() {
    return isar.wordEntrys.autoIncrement();
  }

  Future<List<WordEntry>> searchWords(String query) async {
    if (query.isEmpty || _isar == null) return [];
    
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
