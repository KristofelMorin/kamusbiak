import 'package:flutter/material.dart';
import 'services/database_service.dart';
import 'services/cloud_sync_service.dart';
import 'services/admin_auth_service.dart';
import 'screens_admin/admin_landing_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  final dbService = DatabaseService();
  await dbService.init();

  final cloudService = CloudSyncService();
  final authService = AdminAuthService();

  runApp(WosByakAdminApp(
    dbService: dbService,
    cloudService: cloudService,
    authService: authService,
  ));
}

class WosByakAdminApp extends StatelessWidget {
  final DatabaseService dbService;
  final CloudSyncService cloudService;
  final AdminAuthService authService;

  const WosByakAdminApp({
    super.key,
    required this.dbService,
    required this.cloudService,
    required this.authService,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'WosByak Admin Panel',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFD32F2F),
          primary: const Color(0xFFD32F2F),
        ),
        scaffoldBackgroundColor: const Color(0xFFF8F9FA),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFD32F2F),
          foregroundColor: Colors.white,
          centerTitle: true,
          elevation: 0,
        ),
      ),
      home: AdminLandingPage(
        dbService: dbService,
        cloudService: cloudService,
        authService: authService,
      ),
    );
  }
}
