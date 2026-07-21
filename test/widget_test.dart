import 'package:flutter_test/flutter_test.dart';
import 'package:kamusbiak/main.dart';
import 'package:kamusbiak/services/database_service.dart';

void main() {
  testWidgets('Smoke test: Mencari judul aplikasi', (WidgetTester tester) async {
    // Siapkan DatabaseService (tidak perlu init untuk test widget sederhana)
    final dbService = DatabaseService();

    // Bangun aplikasi
    await tester.pumpWidget(KamusBiakApp(dbService: dbService));

    // Verifikasi bahwa judul aplikasi muncul
    expect(find.text('Kamus Bahasa Biak'), findsOneWidget);
    
    // Verifikasi bahwa kolom pencarian ada
    expect(find.text('Cari kata Biak atau Indonesia...'), findsOneWidget);
  });
}
