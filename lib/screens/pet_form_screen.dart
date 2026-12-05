import 'package:flutter/material.dart';

import '../models/pet.dart';

/// Formulário usado tanto no cadastro quanto na edição.
/// Ao salvar, devolve o [Pet] para a tela de lista via Navigator.pop.
class PetFormScreen extends StatefulWidget {
  final Pet? pet;

  const PetFormScreen({super.key, this.pet});

  @override
  State<PetFormScreen> createState() => _PetFormScreenState();
}

class _PetFormScreenState extends State<PetFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nomeCtrl;
  late final TextEditingController _especieCtrl;
  late final TextEditingController _tutorCtrl;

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

  /// Bloqueia campo vazio ou só com espaços.
  String? _obrigatorio(String? valor, String campo) {
    if (valor == null || valor.trim().isEmpty) {
      return 'Informe $campo';
    }
    return null;
  }

  void _salvar() {
    if (!_formKey.currentState!.validate()) return;

    final pet = Pet(
      // Mantém o id na edição; gera um novo no cadastro.
      id: widget.pet?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
      nome: _nomeCtrl.text.trim(),
      especie: _especieCtrl.text.trim(),
      tutor: _tutorCtrl.text.trim(),
    );

    Navigator.pop(context, pet);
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
              onPressed: _salvar,
              icon: const Icon(Icons.save_outlined),
              label: const Text('Salvar'),
            ),
          ],
        ),
      ),
    );
  }
}
