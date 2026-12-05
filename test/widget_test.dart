import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:petshop/main.dart';
import 'package:petshop/models/pet.dart';
import 'package:petshop/services/pet_api_service.dart';

/// API falsa em memória, para testar a interface sem servidor rodando.
class FakePetApi extends PetApiService {
  FakePetApi() : super(baseUrl: 'http://fake');

  final List<Pet> pets = [
    const Pet(id: 1, nome: 'Bidu', especie: 'Cão', tutor: 'Ana'),
  ];
  int _proximoId = 2;

  @override
  Future<List<Pet>> listar() async => List.of(pets);

  @override
  Future<Pet> criar(Pet pet) async {
    final novo = Pet(
        id: _proximoId++, nome: pet.nome, especie: pet.especie, tutor: pet.tutor);
    pets.add(novo);
    return novo;
  }

  @override
  Future<Pet> atualizar(Pet pet) async {
    pets[pets.indexWhere((p) => p.id == pet.id)] = pet;
    return pet;
  }

  @override
  Future<void> excluir(int id) async => pets.removeWhere((p) => p.id == id);
}

void main() {
  testWidgets('lista os registros vindos da API', (tester) async {
    await tester.pumpWidget(PetShopApp(api: FakePetApi()));
    await tester.pumpAndSettle();

    expect(find.text('Bidu'), findsOneWidget);
    expect(find.text('Espécie: Cão\nTutor: Ana'), findsOneWidget);
  });

  testWidgets('bloqueia campo só com espaços', (tester) async {
    final api = FakePetApi();
    await tester.pumpWidget(PetShopApp(api: api));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).at(0), '   ');
    await tester.tap(find.text('Salvar'));
    await tester.pump();

    expect(find.text('Informe o nome do animal'), findsOneWidget);
    expect(api.pets.length, 1);
  });
}
