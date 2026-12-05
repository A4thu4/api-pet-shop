import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:petshop/main.dart';

void main() {
  testWidgets('abre a lista vazia e bloqueia campo só com espaços',
      (tester) async {
    await tester.pumpWidget(const PetShopApp());
    expect(find.text('Pet Shop'), findsOneWidget);

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).at(0), '   ');
    await tester.tap(find.text('Salvar'));
    await tester.pump();

    expect(find.text('Informe o nome do animal'), findsOneWidget);
  });
}
