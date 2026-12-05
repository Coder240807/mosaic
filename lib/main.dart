import 'package:flutter/material.dart';

import 'src/api_client.dart';
import 'src/app.dart';
import 'src/theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(MosaicApp(api: ApiClient()));
}

class MosaicApp extends StatelessWidget {
  const MosaicApp({super.key, required this.api});
  final ApiClient api;

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'MOSAIC Chess',
        debugShowCheckedModeBanner: false,
        theme: buildMosaicTheme(),
        home: MosaicRoot(api: api),
      );
}
