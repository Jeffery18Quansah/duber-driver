import 'package:duber_client/core/theme/app_theme.dart';
import 'package:duber_client/features/home/presentation/home_map_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';

const String _mapboxAccessToken = String.fromEnvironment(
  'MAPBOX_ACCESS_TOKEN',
  defaultValue: 'pk.eyJ1IjoiamVmZmVyeXF1YW5zYWgiLCJhIjoiY212Y204ZGJiMGJsNzQ4czZ1emxmbHlnaCJ9.r5hiS8Do_gzG4-PeYNrvRw',
);

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  if (_mapboxAccessToken.isNotEmpty) {
    MapboxOptions.setAccessToken(_mapboxAccessToken);
  }
  runApp(
    const ProviderScope(
      child: MainApp(),
    ),
  );
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Duber Driver App',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,
      home: const HomeMapScreen(),
    );
  }
}
