import 'package:flutter/material.dart';
import 'package:flutter_modular/flutter_modular.dart';

import 'app_module.dart';
import 'app_widget.dart';
import 'core/network/stadia_maps_config.dart';
import 'core/widgets/app_map.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await StadiaMapsConfig.load();
  AppMap.preloadLastLocation().ignore();
  runApp(ModularApp(module: AppModule(), child: const AppWidget()));
}
