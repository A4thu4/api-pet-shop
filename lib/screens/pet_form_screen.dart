import 'package:flutter/material.dart';

import '../models/pet.dart';
import '../services/pet_api_service.dart';

/// Formulário usado tanto no cadastro (POST) quanto na edição (PUT).
/// Ao salvar com sucesso, fecha devolvendo `true` para a lista recarregar.
class PetFormScreen extends StatefulWidget {
  final PetApiService api;
  final Pet? pet;

  const PetFormScreen({super.key, required this.api, this.pet});

  @override
  State<PetFormScreen> createState() => _PetFormScreenState();
}

class _PetFormScreenState extends State<PetFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nomeCtrl;
  late final TextEditingController _especieCtrl;
  late final TextEditingController _tutorCtrl;
  bool _salvando = false;

  bool get _editando => widget.pet != null;

  @override
  void initState() {
    super.initState();
    // Na edição, o formulário já abre preenchido.
    _nomeCtrl = TextEditingController(text: widget.pet?.nome ?? '');
    _especieCtrl = TextEditingController(text: widget.pet?.especie ?? '');
    _tutorCtrl = TextEditingController(text: widget.pet?.tutor ?? '');
  }

  @override
  void dispose() {
    _nomeCtrl.dispose();
    _especieCtrl.dispose();
    _tutorCtrl.dispose();
    super.dispose();
  }

  /// Bloqueia campo vazio ou só com espaços (a API valida de novo).
  String? _obrigatorio(String? valor, String campo) {
    if (valor == null || valor.trim().isEmpty) {
      return 'Informe $campo';
    }
    return null;
  }

  Future<void> _salvar() async {
    if (_salvando) return;
    if (!_formKey.currentState!.validate()) return;

    setState(() => _salvando = true);

    final pet = Pet(
      id: widget.pet?.id, // mantém o id na edição: PUT no mesmo registro
      nome: _nomeCtrl.text.trim(),
      especie: _especieCtrl.text.trim(),
      tutor: _tutorCtrl.text.trim(),
    );

    try {
      if (_editando) {
        await widget.api.atualizar(pet);
      } else {
        await widget.api.criar(pet);
      }
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _salvando = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_editando ? 'Editar registro' : 'Novo registro'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nomeCtrl,
              enabled: !_salvando,
              decoration: const InputDecoration(
                labelText: 'Nome do animal',
                prefixIcon: Icon(Icons.pets),
                border: OutlineInputBorder(),
              ),
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.next,
              validator: (v) => _obrigatorio(v, 'o nome do animal'),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _especieCtrl,
              enabled: !_salvando,
              decoration: const InputDecoration(
                labelText: 'Espécie',
                prefixIcon: Icon(Icons.category_outlined),
                border: OutlineInputBorder(),
              ),
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.next,
              validator: (v) => _obrigatorio(v, 'a espécie'),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _tutorCtrl,
              enabled: !_salvando,
              decoration: const InputDecoration(
                labelText: 'Tutor',
                prefixIcon: Icon(Icons.person_outline),
                border: OutlineInputBorder(),
              ),
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _salvar(),
              validator: (v) => _obrigatorio(v, 'o tutor'),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _salvando ? null : _salvar,
              icon: _salvando
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.save_outlined),
              label: Text(_salvando ? 'Salvando...' : 'Salvar'),
            ),
          ],
        ),
      ),
    );
  }
}
