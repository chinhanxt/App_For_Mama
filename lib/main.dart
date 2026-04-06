import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'app/accounting_app.dart';
import 'core/repositories/firestore_accounting_repository.dart';
import 'core/services/auth_service.dart';
import 'core/services/pin_service.dart';
import 'core/services/report_export_service.dart';
import 'core/services/report_service.dart';
import 'core/state/app_controller.dart';
import 'firebase_options.dart';

Future<void> main() async {
  try {
    WidgetsFlutterBinding.ensureInitialized();
    await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
    FirebaseFirestore.instance.settings = Settings(
      persistenceEnabled: true,
      cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
      webPersistentTabManager: kIsWeb
          ? const WebPersistentSingleTabManager()
          : null,
    );

    final controller = AppController(
      authService: AuthService(FirebaseAuth.instance),
      pinService: PinService(),
      repository: FirestoreAccountingRepository(
        firestore: FirebaseFirestore.instance,
        auth: FirebaseAuth.instance,
      ),
      reportService: const ReportService(),
      exportService: const ReportExportService(),
    );
    await controller.initialize();

    runApp(MyAccountingApp(controller: controller));
  } catch (e, stack) {
    print('Error during initialization: $e\n$stack');
    runApp(
      MaterialApp(
        home: Scaffold(
          backgroundColor: Colors.red,
          body: Center(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  'Khởi tạo ứng dụng bị lỗi:\n$e\n\n$stack',
                  style: const TextStyle(color: Colors.white, fontSize: 16),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
