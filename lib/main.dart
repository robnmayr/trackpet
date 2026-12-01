import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get_navigation/src/root/get_material_app.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:petrack/firebase_options.dart';
import 'package:petrack/pages/TEMPORARY.dart';
import 'package:petrack/utils/notifi_service.dart';
import 'package:petrack/utils/themes.dart';
import 'package:sidebarx/sidebarx.dart';
import 'package:health/health.dart';
import 'package:firebase_core/firebase_core.dart';
import 'database/database_helper.dart';
import 'package:timezone/data/latest.dart' as tz;

final dbHelper = DatabaseHelper();

final types = [HealthDataType.STEPS];
HealthFactory health = HealthFactory();
bool healthPermission = false;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Databases
  await dbHelper.init();

  await Hive.initFlutter();
  await Hive.openBox("userBox");

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  if(!healthPermission) {
    healthPermission = await health.requestAuthorization(types);
    debugPrint("Health-Permission: $healthPermission");
  }

  // Notifications
  NotificationService().initNotification();
  tz.initializeTimeZones();

  runApp(TrackPet());
}

final controller = SidebarXController(selectedIndex: 0, extended: true);

class TrackPet extends StatelessWidget {
  TrackPet({Key? key}) : super(key: key);


  final key = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'TRACKPET',
      debugShowCheckedModeBanner: false,
      theme: lightMode,
      darkTheme: darkMode,
      home: const PageHandler(),
    );
  }
}