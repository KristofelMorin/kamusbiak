import 'package:isar/isar.dart';

part 'word_entry.g.dart';

@collection
class WordEntry {
  int id;

  @Index()
  String entri = '';

  String? idKamus;
  
  int? homonimKe;
  
  String dialek = '';
  
  String kelasKata = '';
  
  List<Definisi> definisi = [];
  
  List<SubEntri> subEntri = [];

  bool isFavorite = false;

  WordEntry({required this.id});

  factory WordEntry.fromJson(Map<String, dynamic> json, int id) {
    return WordEntry(id: id)
      ..idKamus = json['id'] as String?
      ..entri = (json['entri'] as String? ?? 'Tanpa Entri')
      ..homonimKe = json['homonim_ke'] as int?
      ..dialek = (json['dialek'] as String? ?? 'Umum')
      ..kelasKata = (json['kelas_kata'] as String? ?? '-')
      ..definisi = (json['definisi'] as List?)
              ?.map((e) => Definisi.fromJson(e as Map<String, dynamic>))
              .toList() ??
          []
      ..subEntri = (json['sub_entri'] as List?)
          ?.map((e) => SubEntri.fromJson(e as Map<String, dynamic>))
          .toList() ?? [];
  }
}

@embedded
class Definisi {
  String arti = '';
  ContohPenggunaan? contohPenggunaan;

  Definisi();

  factory Definisi.fromJson(Map<String, dynamic> json) {
    return Definisi()
      ..arti = (json['arti'] as String? ?? '-')
      ..contohPenggunaan = json['contoh_penggunaan'] != null
          ? ContohPenggunaan.fromJson(
              json['contoh_penggunaan'] as Map<String, dynamic>)
          : null;
  }
}

@embedded
class ContohPenggunaan {
  String? kalimatBiak;
  String? terjemahanIndonesia;

  ContohPenggunaan();

  factory ContohPenggunaan.fromJson(Map<String, dynamic> json) {
    return ContohPenggunaan()
      ..kalimatBiak = json['kalimat_biak'] as String?
      ..terjemahanIndonesia = json['terjemahan_indonesia'] as String?;
  }
}

@embedded
class SubEntri {
  String frasa = '';
  String? kelasKata;
  String arti = '';
  ContohPenggunaan? contohPenggunaan;

  SubEntri();

  factory SubEntri.fromJson(Map<String, dynamic> json) {
    return SubEntri()
      ..frasa = (json['frasa'] as String? ?? '-')
      ..kelasKata = json['kelas_kata'] as String?
      ..arti = (json['arti'] as String? ?? '-')
      ..contohPenggunaan = json['contoh_penggunaan'] != null
          ? ContohPenggunaan.fromJson(
              json['contoh_penggunaan'] as Map<String, dynamic>)
          : null;
  }
}
