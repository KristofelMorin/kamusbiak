import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/word_entry.dart';

/// Model metadata versi cloud (Termasuk versi data & versi APK aplikasi)
class CloudVersionInfo {
  final int version;
  final int totalWords;
  final String lastUpdated;
  final String appVersion;
  final String apkDownloadUrl;
  final bool forceUpdate;

  CloudVersionInfo({
    required this.version,
    required this.totalWords,
    required this.lastUpdated,
    this.appVersion = '1.0.0',
    this.apkDownloadUrl = '',
    this.forceUpdate = false,
  });

  factory CloudVersionInfo.fromJson(Map<String, dynamic> json) {
    return CloudVersionInfo(
      version: int.tryParse(json['version']?.toString() ?? '') ?? 1,
      totalWords: int.tryParse(json['total_words']?.toString() ?? '') ?? 0,
      lastUpdated: json['last_updated']?.toString() ?? '-',
      appVersion: (json['app_version']?.toString() ?? '1.0.0').trim(),
      apkDownloadUrl: (json['apk_download_url']?.toString() ?? '').trim(),
      forceUpdate: json['force_update'] == true || (json['force_update']?.toString().toLowerCase() == 'true'),
    );
  }
}

/// Service untuk mengelola sinkronisasi data & update aplikasi dengan Cloud
class CloudSyncService {
  static const String _keyApiUrl = 'cloud_api_url';
  static const String _keyLocalVersion = 'local_data_version';
  static const String _keySecretKey = 'cloud_admin_secret_key';

  /// URL API Cloud default global (jika belum pernah disimpan di SharedPreferences)
  static String defaultApiUrl = '';
  static String defaultSecretKey = 'WosByak_Admin_Secret_2026';

  /// Mendapatkan URL API Cloud yang disimpan
  Future<String> getApiUrl() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_keyApiUrl);
    if (saved != null && saved.trim().isNotEmpty) {
      return saved.trim();
    }
    return defaultApiUrl;
  }

  /// Menyimpan URL API Cloud baru
  Future<void> setApiUrl(String url) async {
    final cleanUrl = url.trim();
    defaultApiUrl = cleanUrl;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyApiUrl, cleanUrl);
  }

  /// Mendapatkan Secret Key Admin untuk autentikasi POST request
  Future<String> getSecretKey() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keySecretKey) ?? defaultSecretKey;
  }

  /// Menyimpan Secret Key Admin baru
  Future<void> setSecretKey(String key) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keySecretKey, key.trim());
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
    if (url.isEmpty) {
      debugPrint('CloudSyncService: URL API Cloud masih kosong.');
      return null;
    }

    try {
      debugPrint('CloudSyncService: Memeriksa versi dari $url?action=version');
      final response = await http.get(Uri.parse('$url?action=version')).timeout(const Duration(seconds: 10));
      debugPrint('CloudSyncService: Status response ${response.statusCode}, Body: ${response.body}');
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

  /// Memeriksa apakah ada pembaruan kosakata (data) dari Cloud
  Future<bool> hasPendingDataUpdate() async {
    final cloudInfo = await fetchCloudVersion();
    if (cloudInfo == null) return false;
    final localVersion = await getLocalVersion();
    return cloudInfo.version > localVersion;
  }

  /// Panggilan balik bawaan untuk pembaruan data
  Future<bool> hasPendingUpdate() async {
    return hasPendingDataUpdate();
  }

  /// Memeriksa apakah ada pembaruan APK aplikasi baru dari Cloud
  Future<bool> hasPendingAppUpdate(String currentInstalledVersion) async {
    final cloudInfo = await fetchCloudVersion();
    if (cloudInfo == null || cloudInfo.apkDownloadUrl.isEmpty) return false;
    return isVersionHigher(cloudInfo.appVersion, currentInstalledVersion);
  }

  /// Membandingkan string semver versi (misal "1.1.1" vs "1.0.0")
  bool isVersionHigher(String cloudVer, String localVer) {
    try {
      final cParts = cloudVer.split('.').map((e) => int.tryParse(e) ?? 0).toList();
      final lParts = localVer.split('.').map((e) => int.tryParse(e) ?? 0).toList();
      for (int i = 0; i < cParts.length; i++) {
        final c = cParts[i];
        final l = i < lParts.length ? lParts[i] : 0;
        if (c > l) return true;
        if (c < l) return false;
      }
    } catch (e) {
      debugPrint('Error version comparison: $e');
    }
    return false;
  }

  /// Mengonversi link Google Drive view menjadi direct download URL
  String getDirectDownloadUrl(String url) {
    final cleanUrl = url.trim();
    if (cleanUrl.contains('drive.google.com')) {
      final regExp = RegExp(r'file/d/([a-zA-Z0-9_-]+)');
      final match = regExp.firstMatch(cleanUrl);
      if (match != null) {
        final id = match.group(1);
        return 'https://drive.google.com/uc?export=download&id=$id';
      }
      final idRegExp = RegExp(r'id=([a-zA-Z0-9_-]+)');
      final idMatch = idRegExp.firstMatch(cleanUrl);
      if (idMatch != null) {
        final id = idMatch.group(1);
        return 'https://drive.google.com/uc?export=download&id=$id';
      }
    }
    return cleanUrl;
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

  /// Mengirimkan 1 kata baru dari Admin ke Cloud (Dengan Terproteksi Secret Key)
  Future<bool> pushEntryToCloud(WordEntry entry) async {
    final url = await getApiUrl();
    if (url.isEmpty) return false;

    try {
      final payload = {
        'action': 'add_entry',
        'secret_key': await getSecretKey(),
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

  /// Mengirimkan seluruh entri dari Admin ke Cloud (Terproteksi Secret Key & Auto Bump Version)
  Future<bool> pushAllEntriesToCloud(List<WordEntry> entries) async {
    final url = await getApiUrl();
    if (url.isEmpty) return false;

    try {
      final payload = {
        'action': 'sync_all',
        'secret_key': await getSecretKey(),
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
// KODE GOOGLE APPS SCRIPT UNTUK GOOGLE SHEETS (DENGAN PROTEKSI SECRET KEY)
// Tempelkan kode ini di Google Sheets: Extensions -> Apps Script

var ADMIN_SECRET_KEY = "WosByak_Admin_Secret_2026";

function doGet(e) {
  var action = (e && e.parameter && e.parameter.action) ? e.parameter.action : "version";
  var ss = SpreadsheetApp.getActiveSpreadsheet();
  var sheet = ss.getSheetByName("Kamus") || ss.getSheets()[0];
  var metaSheet = ss.getSheetByName("Metadata");
  
  if (!metaSheet) {
    metaSheet = ss.insertSheet("Metadata");
    metaSheet.getRange("A1:F1").setValues([["data_version", "total_words", "last_updated", "app_version", "apk_download_url", "force_update"]]);
    metaSheet.getRange("A2:F2").setValues([[1, 0, new Date().toISOString(), "1.0.0", "", false]]);
  }

  if (action == "version") {
    var ver = metaSheet.getRange("A2").getValue();
    var words = metaSheet.getRange("B2").getValue() || (sheet.getLastRow() - 1);
    var updated = metaSheet.getRange("C2").getValue();
    var appVer = metaSheet.getRange("D2").getValue();
    var apkUrl = metaSheet.getRange("E2").getValue();
    var forceUp = metaSheet.getRange("F2").getValue();

    return ContentService.createTextOutput(JSON.stringify({
      "status": "success",
      "version": Number(ver) || 1,
      "total_words": Number(words) || 0,
      "last_updated": String(updated),
      "app_version": appVer ? String(appVer).trim() : "1.0.0",
      "apk_download_url": apkUrl ? String(apkUrl).trim() : "",
      "force_update": forceUp === true || String(forceUp).toString().toUpperCase() === "TRUE"
    })).setMimeType(ContentService.MimeType.JSON);
  }

  if (action == "get_all") {
    var lastRow = sheet.getLastRow();
    if (lastRow < 2) {
      return ContentService.createTextOutput(JSON.stringify([])).setMimeType(ContentService.MimeType.JSON);
    }
    var rawData = sheet.getRange("A2:G" + lastRow).getValues();
    var result = [];
    for (var i = 0; i < rawData.length; i++) {
      if (!rawData[i][1]) continue;
      try {
        result.push({
          "id": String(rawData[i][0] || ""),
          "entri": String(rawData[i][1] || ""),
          "homonim_ke": rawData[i][2] ? Number(rawData[i][2]) : null,
          "dialek": String(rawData[i][3] || "Umum"),
          "kelas_kata": String(rawData[i][4] || "-"),
          "definisi": rawData[i][5] ? (typeof rawData[i][5] === 'string' ? JSON.parse(rawData[i][5]) : rawData[i][5]) : [],
          "sub_entri": rawData[i][6] ? (typeof rawData[i][6] === 'string' ? JSON.parse(rawData[i][6]) : rawData[i][6]) : []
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
    
    // Autentikasi Secret Key untuk operasi penulisan (POST)
    if (!contents.secret_key || contents.secret_key !== ADMIN_SECRET_KEY) {
      return ContentService.createTextOutput(JSON.stringify({
        "status": "error",
        "message": "Unauthorized: Invalid Secret Key"
      })).setMimeType(ContentService.MimeType.JSON);
    }

    var action = contents.action;
    var ss = SpreadsheetApp.getActiveSpreadsheet();
    var sheet = ss.getSheetByName("Kamus") || ss.getSheets()[0];
    var metaSheet = ss.getSheetByName("Metadata");

    if (!metaSheet) {
      metaSheet = ss.insertSheet("Metadata");
      metaSheet.getRange("A1:F1").setValues([["data_version", "total_words", "last_updated", "app_version", "apk_download_url", "force_update"]]);
      metaSheet.getRange("A2:F2").setValues([[1, 0, new Date().toISOString(), "1.0.0", "", false]]);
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

      // Bump data_version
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
