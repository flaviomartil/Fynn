import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app.dart';
import 'state/practice_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await PracticeStore.instance.load();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Color(0xFF050505),
    systemNavigationBarColor: Color(0xFF050505),
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarIconBrightness: Brightness.light,
  ));
  runApp(const PlacementPrepApp());
}
