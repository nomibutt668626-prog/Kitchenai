import 'package:flutter/material.dart';

import 'app.dart';
import 'data/db/database.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final database = await KitchenDatabase.open();
  runApp(KitchenApp(database: database));
}
