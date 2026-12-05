# Pet Shop — CMP2304 P3

App Flutter para gerenciar registros de um pet shop em memória
(Nome do animal, Espécie e Tutor).

## Funcionalidades

- **Listagem:** nome do animal como título; espécie e tutor como informações complementares.
- **Cadastro:** botão "Novo" abre o formulário e salva um novo registro.
- **Edição:** tocar num registro abre o formulário preenchido; salvar substitui o registro (sem duplicar).
- **Exclusão:** ícone de lixeira, com confirmação.
- **Validação:** campos vazios ou só com espaços não são salvos; a lista atualiza via `setState` após cada operação.

Implementado com lista em memória, `StatefulWidget`, `setState` e navegação entre telas
(`Navigator.push` / `Navigator.pop`).

## Estrutura

```
lib/
  main.dart
  models/pet.dart
  screens/pet_list_screen.dart
  screens/pet_form_screen.dart
```

## Como rodar

```bash
flutter create .   # gera as pastas de plataforma (android, ios, web...) sem sobrescrever lib/
flutter pub get
flutter run
```

Registro de teste: Nome do animal: Bidu; Espécie: Cão; Tutor: Ana.
