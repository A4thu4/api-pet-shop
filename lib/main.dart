import 'package:flutter/material.dart';

import 'screens/pet_list_screen.dart';
import 'services/pet_api_service.dart';

void main() {
  runApp(PetShopApp(api: PetApiService()));
}

class PetShopApp extends StatelessWidget {
  final PetApiService api;

  const PetShopApp({super.key, required this.api});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pet Shop',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.teal,
        useMaterial3: true,
      ),
      home: PetListScreen(api: api),
    );
  }
}
