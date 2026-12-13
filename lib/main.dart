import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/widgets.dart';

import 'core/app_settings.dart';
import 'core/widgets/hayah_app.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await AppSettings.instance.load();
  runApp(const HayahApp());
}
