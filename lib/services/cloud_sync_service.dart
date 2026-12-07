import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/word_entry.dart';

/// Model metadata versi cloud
class CloudVersionInfo {
  final int version;
  final int totalWords;
  final String lastUpdated;

  CloudVersionInfo({
    required this.version,
    required this.totalWords,
    required this.lastUpdated,
  });

  factory CloudVersionInfo.fromJson(Map<String, dynamic> json) {
    return CloudVersionInfo(
      version: json['version'] as int? ?? 1,
      totalWords: json['total_words'] as int? ?? 0,
      lastUpdated: json['last_updated'] as String? ?? '-',
    );
  }
}

/// Service untuk mengelola sinkronisasi data dengan Cloud (Google Sheets / Apps Script REST API)
class CloudSyncService {
  static const String _keyApiUrl = 'cloud_api_url';
  static const String _keyLocalVersion = 'local_data_version';

  /// Mendapatkan URL API Cloud yang disimpan
  Future<String> getApiUrl() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyApiUrl) ?? '';
  }

  /// Menyimpan URL API Cloud baru
  Future<void> setApiUrl(String url) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyApiUrl, url.trim());
  }

  /// Mendapatkan versi data lokal yang terdaftar
  Future<int> getLocalVersion() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_keyLocalVersion) ?? 1;
  }

  /// Memperbarui versi data lokal setelah sinkronisasi
  Future<void> setLocalVersion(int version) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyLocalVersion, version);
  }

  /// Memeriksa informasi versi dari Cloud (Sheet)
  Future<CloudVersionInfo?> fetchCloudVersion() async {
    final url = await getApiUrl();
    if (url.isEmpty) return null;

    try {
      final response = await http.get(Uri.parse('$url?action=version')).timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) {
        final data = json.decode(response.body) as Map<String, dynamic>;
        if (data['status'] == 'success') {
          return CloudVersionInfo.fromJson(data);
        }
      }
    } catch (e) {
      debugPrint('Error fetchCloudVersion: $e');
    }
    return null;
  }

  /// Memeriksa apakah ada pembaruan dari Cloud
  Future<bool> hasPendingUpdate() async {
    final cloudInfo = await fetchCloudVersion();
    if (cloudInfo == null) return false;
    final localVersion = await getLocalVersion();
    return cloudInfo.version > localVersion;
  }

  /// Mengunduh seluruh data entri terbaru dari Cloud
  Future<List<WordEntry>?> fetchEntriesFromCloud() async {
    final url = await getApiUrl();
    if (url.isEmpty) return null;

    try {
      final response = await http.get(Uri.parse('$url?action=get_all')).timeout(const Duration(seconds: 20));
      if (response.statusCode == 200) {
        final List<dynamic> list = json.decode(response.body) as List;
        final List<WordEntry> entries = [];
        for (int i = 0; i < list.length; i++) {
          final item = list[i] as Map<String, dynamic>;
          entries.add(WordEntry.fromJson(item, i + 1));
        }
        return entries;
      }
    } catch (e) {
      debugPrint('Error fetchEntriesFromCloud: $e');
    }
    return null;
  }

  /// Mengirimkan 1 kata baru dari Admin ke Cloud
  Future<bool> pushEntryToCloud(WordEntry entry) async {
    final url = await getApiUrl();
    if (url.isEmpty) return false;

    try {
      final payload = {
        'action': 'add_entry',
        'entry': _entryToJson(entry),
      };

      final response = await http.post(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(payload),
      ).timeout(const Duration(seconds: 15));

      if (response.statusCode == 200 || response.statusCode == 302) {
        final resJson = json.decode(response.body) as Map<String, dynamic>;
        return resJson['status'] == 'success';
      }
    } catch (e) {
      debugPrint('Error pushEntryToCloud: $e');
    }
    return false;
  }

  /// Mengirimkan seluruh entri dari Admin ke Cloud (Full Overwrite & Bump Version)
  Future<bool> pushAllEntriesToCloud(List<WordEntry> entries) async {
    final url = await getApiUrl();
    if (url.isEmpty) return false;

    try {
      final payload = {
        'action': 'sync_all',
        'entries': entries.map((e) => _entryToJson(e)).toList(),
      };

      final response = await http.post(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(payload),
      ).timeout(const Duration(seconds: 30));

      if (response.statusCode == 200 || response.statusCode == 302) {
        final resJson = json.decode(response.body) as Map<String, dynamic>;
        return resJson['status'] == 'success';
      }
    } catch (e) {
      debugPrint('Error pushAllEntriesToCloud: $e');
    }
    return false;
  }

  Map<String, dynamic> _entryToJson(WordEntry e) {
    return {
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
    };
  }

  /// Template Kode Google Apps Script untuk ditempel oleh Admin pada Google Sheets
  static String getGoogleAppsScriptTemplate() {
    return '''
// KODE GOOGLE APPS SCRIPT UNTUK GOOGLE SHEETS
// Tempelkan kode ini di Google Sheets: Extensions -> Apps Script

function doGet(e) {
  var action = e.parameter.action;
  var ss = SpreadsheetApp.getActiveSpreadsheet();
  var sheet = ss.getSheetByName("Kamus") || ss.getSheets()[0];
  var metaSheet = ss.getSheetByName("Metadata");
  
  if (!metaSheet) {
    metaSheet = ss.insertSheet("Metadata");
    metaSheet.getRange("A1:C1").setValues([["data_version", "total_words", "last_updated"]]);
    metaSheet.getRange("A2:C2").setValues([[1, 0, new Date().toISOString()]]);
  }

  if (action == "version") {
    var ver = metaSheet.getRange("A2").getValue();
    var words = sheet.getLastRow() - 1;
    var updated = metaSheet.getRange("C2").getValue();
    return ContentService.createTextOutput(JSON.stringify({
      "status": "success",
      "version": Number(ver) || 1,
      "total_words": words > 0 ? words : 0,
      "last_updated": String(updated)
    })).setMimeType(ContentService.MimeType.JSON);
  }

  if (action == "get_all") {
    var rawData = sheet.getRange("A2:G" + Math.max(sheet.getLastRow(), 2)).getValues();
    var result = [];
    for (var i = 0; i < rawData.length; i++) {
      if (!rawData[i][1]) continue;
      try {
        result.push({
          "id": rawData[i][0],
          "entri": rawData[i][1],
          "homonim_ke": rawData[i][2] ? Number(rawData[i][2]) : null,
          "dialek": rawData[i][3],
          "kelas_kata": rawData[i][4],
          "definisi": rawData[i][5] ? JSON.parse(rawData[i][5]) : [],
          "sub_entri": rawData[i][6] ? JSON.parse(rawData[i][6]) : []
        });
      } catch (err) {}
    }
    return ContentService.createTextOutput(JSON.stringify(result)).setMimeType(ContentService.MimeType.JSON);
  }
  
  return ContentService.createTextOutput(JSON.stringify({"status": "error", "message": "Invalid action"})).setMimeType(ContentService.MimeType.JSON);
}

function doPost(e) {
  try {
    var contents = JSON.parse(e.postData.contents);
    var action = contents.action;
    var ss = SpreadsheetApp.getActiveSpreadsheet();
    var sheet = ss.getSheetByName("Kamus") || ss.getSheets()[0];
    var metaSheet = ss.getSheetByName("Metadata");

    if (!metaSheet) {
      metaSheet = ss.insertSheet("Metadata");
      metaSheet.getRange("A1:C1").setValues([["data_version", "total_words", "last_updated"]]);
      metaSheet.getRange("A2:C2").setValues([[1, 0, new Date().toISOString()]]);
    }

    if (action == "add_entry") {
      var entry = contents.entry;
      sheet.appendRow([
        entry.id,
        entry.entri,
        entry.homonim_ke || "",
        entry.dialek || "Umum",
        entry.kelas_kata || "",
        JSON.stringify(entry.definisi || []),
        JSON.stringify(entry.sub_entri || [])
      ]);

      // Bump version
      var currentVer = Number(metaSheet.getRange("A2").getValue()) || 1;
      var newVer = currentVer + 1;
      metaSheet.getRange("A2").setValue(newVer);
      metaSheet.getRange("B2").setValue(sheet.getLastRow() - 1);
      metaSheet.getRange("C2").setValue(new Date().toISOString());

      return ContentService.createTextOutput(JSON.stringify({
        "status": "success",
        "new_version": newVer
      })).setMimeType(ContentService.MimeType.JSON);
    }

    if (action == "sync_all") {
      var entries = contents.entries;
      sheet.clearContents();
      sheet.getRange("A1:G1").setValues([["ID", "Entri", "Homonim", "Dialek", "Kelas Kata", "Definisi", "Sub Entri"]]);
      
      var rows = [];
      for (var i = 0; i < entries.length; i++) {
        var item = entries[i];
        rows.push([
          item.id,
          item.entri,
          item.homonim_ke || "",
          item.dialek || "Umum",
          item.kelas_kata || "",
          JSON.stringify(item.definisi || []),
          JSON.stringify(item.sub_entri || [])
        ]);
      }
      if (rows.length > 0) {
        sheet.getRange(2, 1, rows.length, 7).setValues(rows);
      }

      var currentVer = Number(metaSheet.getRange("A2").getValue()) || 1;
      var newVer = currentVer + 1;
      metaSheet.getRange("A2").setValue(newVer);
      metaSheet.getRange("B2").setValue(entries.length);
      metaSheet.getRange("C2").setValue(new Date().toISOString());

      return ContentService.createTextOutput(JSON.stringify({
        "status": "success",
        "new_version": newVer
      })).setMimeType(ContentService.MimeType.JSON);
    }
  } catch (err) {
    return ContentService.createTextOutput(JSON.stringify({"status": "error", "message": err.toString()})).setMimeType(ContentService.MimeType.JSON);
  }
}
''';
  }
}
