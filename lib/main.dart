import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'admin/admin_dashboard.dart';
import 'admin/admin_login.dart';
import 'data/repositories/auth_repository.dart';
import 'data/repositories/coupon_repository.dart';
import 'data/repositories/dashboard_repository.dart';
import 'data/repositories/property_repository.dart';
import 'data/repositories/reports_repository.dart';
import 'data/repositories/seed_repository.dart';
import 'data/repositories/support_ticket_repository.dart';
import 'data/repositories/user_repository.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  Get.put(AuthRepository(), permanent: true);
  Get.put(DashboardRepository(), permanent: true);
  Get.put(PropertyRepository(), permanent: true);
  Get.put(UserRepository(), permanent: true);
  Get.put(SupportTicketRepository(), permanent: true);
  Get.put(CouponRepository(), permanent: true);
  Get.put(ReportsRepository(), permanent: true);
  Get.put(SeedRepository(), permanent: true);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'RentEasy Admin',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color.fromARGB(255, 9, 8, 94),
        ),
        useMaterial3: true,
      ),
      home: StreamBuilder<User?>(
        stream: AuthRepository.instance.authStateChanges,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          if (snapshot.hasData) {
            return const AdminDashboard();
          }
          return const AdminLoginPage();
        },
      ),
    );
  }
}
