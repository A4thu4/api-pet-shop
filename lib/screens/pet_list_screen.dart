import 'package:flutter/material.dart';

import '../models/pet.dart';
import '../services/pet_api_service.dart';
import 'pet_form_screen.dart';

/// Tela principal: lista os registros vindos da API.
class PetListScreen extends StatefulWidget {
  final PetApiService api;

  const PetListScreen({super.key, required this.api});

  @override
  State<PetListScreen> createState() => _PetListScreenState();
}

class _PetListScreenState extends State<PetListScreen> {
  List<Pet> _pets = [];
  bool _carregando = true;
  String? _erro;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  /// Busca a lista na API (GET /pets) e atualiza a tela.
  Future<void> _carregar() async {
    try {
      final pets = await widget.api.listar();
      if (!mounted) return;
      setState(() {
        _pets = pets;
        _erro = null;
        _carregando = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _erro = e.toString();
        _carregando = false;
      });
    }
  }

  void _tentarNovamente() {
    setState(() {
      _carregando = true;
      _erro = null;
    });
    _carregar();
  }

  /// Abre o formulário. Sem [pet] = cadastro; com [pet] = edição.
  Future<void> _abrirFormulario({Pet? pet}) async {
    final salvou = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => PetFormScreen(api: widget.api, pet: pet),
      ),
    );

    if (salvou != true) return;

    await _carregar(); // atualiza a lista logo após a operação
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

    try {
      await widget.api.excluir(pet.id!);
    } catch (e) {
      if (!mounted) return;
      _mostrarMensagem(e.toString());
      return;
    }

    await _carregar();
    if (!mounted) return;
    _mostrarMensagem('Registro removido.');
  }

  void _mostrarMensagem(String texto) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(texto)));
  }

  Widget _conteudo() {
    if (_carregando) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_erro != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.cloud_off, size: 48),
              const SizedBox(height: 12),
              Text(_erro!, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _tentarNovamente,
                icon: const Icon(Icons.refresh),
                label: const Text('Tentar novamente'),
              ),
            ],
          ),
        ),
      );
    }

    if (_pets.isEmpty) {
      return RefreshIndicator(
        onRefresh: _carregar,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: const [
            SizedBox(height: 160),
            Text(
              'Nenhum registro cadastrado.\nToque em "Novo" para adicionar.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _carregar,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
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
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pet Shop'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Atualizar',
            onPressed: _carregando ? null : _tentarNovamente,
          ),
        ],
      ),
      body: _conteudo(),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _abrirFormulario(),
        icon: const Icon(Icons.add),
        label: const Text('Novo'),
      ),
    );
  }
}
