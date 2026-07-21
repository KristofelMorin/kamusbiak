import 'dart:io';
import 'package:kamusbiak/services/database_service.dart';
import 'package:flutter/widgets.dart';

void main() async {
  // Mocking bindings for CLI
  WidgetsFlutterBinding.ensureInitialized();
  
  final dbService = DatabaseService();
  await dbService.init();
  final result = await dbService.syncToProjectSource();
  print(result);
  exit(0);
}
