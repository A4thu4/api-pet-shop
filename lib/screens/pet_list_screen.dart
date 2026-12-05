import 'package:flutter/material.dart';

import '../models/pet.dart';
import 'pet_form_screen.dart';

/// Tela principal: lista os registros guardados em memória.
class PetListScreen extends StatefulWidget {
  const PetListScreen({super.key});

  @override
  State<PetListScreen> createState() => _PetListScreenState();
}

class _PetListScreenState extends State<PetListScreen> {
  // Lista em memória (sem banco de dados, some ao fechar o app).
  final List<Pet> _pets = [];

  /// Abre o formulário. Sem [pet] = cadastro; com [pet] = edição.
  Future<void> _abrirFormulario({Pet? pet}) async {
    final resultado = await Navigator.push<Pet>(
      context,
      MaterialPageRoute(builder: (_) => PetFormScreen(pet: pet)),
    );

    // Usuário voltou sem salvar.
    if (resultado == null) return;

    setState(() {
      final index = _pets.indexWhere((p) => p.id == resultado.id);
      if (index >= 0) {
        _pets[index] = resultado; // edição: substitui, não duplica
      } else {
        _pets.add(resultado); // cadastro: novo registro
      }
    });

    if (!mounted) return;
    _mostrarMensagem(pet == null ? 'Registro cadastrado.' : 'Registro atualizado.');
  }

  Future<void> _confirmarExclusao(Pet pet) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Excluir registro'),
        content: Text('Deseja remover "${pet.nome}" da lista?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );

    if (confirmar != true) return;

    setState(() {
      _pets.removeWhere((p) => p.id == pet.id);
    });

    if (!mounted) return;
    _mostrarMensagem('Registro removido.');
  }

  void _mostrarMensagem(String texto) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(texto)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pet Shop'),
      ),
      body: _pets.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Nenhum registro cadastrado.\nToque em "Novo" para adicionar.',
                  textAlign: TextAlign.center,
                ),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.only(bottom: 88),
              itemCount: _pets.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final pet = _pets[index];
                return ListTile(
                  leading: CircleAvatar(
                    child: Text(pet.nome[0].toUpperCase()),
                  ),
                  title: Text(pet.nome),
                  subtitle: Text('Espécie: ${pet.especie}\nTutor: ${pet.tutor}'),
                  isThreeLine: true,
                  onTap: () => _abrirFormulario(pet: pet),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline),
                    tooltip: 'Excluir',
                    onPressed: () => _confirmarExclusao(pet),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _abrirFormulario(),
        icon: const Icon(Icons.add),
        label: const Text('Novo'),
      ),
    );
  }
}
