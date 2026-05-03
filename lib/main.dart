import 'package:flutter/material.dart';
import 'package:flutter_application_2/app_database.dart';
import 'package:flutter_application_2/home_screen.dart';
import 'package:get/get.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart';

late final AppDatabase database;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initDatabase();
  runApp(const MyApp());
}

Future<void> initDatabase() async {
  final dir = await getApplicationDocumentsDirectory();
  final dbPath = join(dir.path, 'notes.db');

  database = await $FloorAppDatabase.databaseBuilder(dbPath).build();
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      home: HomeScreen(),
    );
  }
}

// Future<void> copyDatabase() async {
//   final dir = await getApplicationDocumentsDirectory();
//   final path = join(dir.path, 'notes.db');

//   if (File(path).existsSync()) return;

//   ByteData data = await rootBundle.load('assets/databases/notes.db');

//   List<int> bytes = data.buffer.asUint8List(
//     data.offsetInBytes,
//     data.lengthInBytes,
//   );

//   await File(path).writeAsBytes(bytes);
// }
