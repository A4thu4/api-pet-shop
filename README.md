# Pet Shop — CMP2304 P4 (Flutter + API REST)

App Flutter para gerenciar registros de um pet shop (Nome do animal, Espécie e Tutor),
agora consumindo uma **API REST** em FastAPI.

> A versão da P3 (lista só em memória no app) está na branch `main`.

## Funcionalidades

- **Listagem:** `GET /pets`; nome do animal como título, espécie e tutor como informações complementares. Puxe para baixo ou use o botão de atualizar para recarregar.
- **Cadastro:** botão "Novo" abre o formulário e envia `POST /pets`.
- **Edição:** tocar num registro abre o formulário preenchido e envia `PUT /pets/{id}` (mesmo id, sem duplicar).
- **Exclusão:** ícone de lixeira, com confirmação, envia `DELETE /pets/{id}`.
- **Validação:** campos vazios ou só com espaços são bloqueados no app **e** na API (422). A lista é recarregada da API após cada operação.
- **Erros:** indicador de carregamento, mensagem quando a API está fora do ar e botão "Tentar novamente".

## Estrutura

```
api/
  main.py              # API REST (FastAPI), dados em memória no servidor
  test_main.py         # testes da API (pytest)
  requirements.txt
lib/
  main.dart
  models/pet.dart                  # fromJson / toJson
  services/pet_api_service.dart    # chamadas HTTP (pacote http)
  screens/pet_list_screen.dart
  screens/pet_form_screen.dart
test/widget_test.dart              # testes de interface com API falsa
```

## Endpoints

| Método | Rota          | Descrição          | Sucesso |
|--------|---------------|--------------------|---------|
| GET    | `/pets`       | Lista os registros | 200     |
| GET    | `/pets/{id}`  | Busca um registro  | 200     |
| POST   | `/pets`       | Cadastra           | 201     |
| PUT    | `/pets/{id}`  | Edita              | 200     |
| DELETE | `/pets/{id}`  | Exclui             | 204     |

Corpo de POST/PUT: `{"nome": "Bidu", "especie": "Cão", "tutor": "Ana"}`.
Registro inexistente → 404; campo vazio ou faltando → 422.

## Como rodar

### 1. API

```bash
cd api
python -m venv .venv
.venv\Scripts\activate        # Windows  (Linux/macOS: source .venv/bin/activate)
pip install -r requirements.txt
uvicorn main:app --reload
```

Documentação interativa: http://localhost:8000/docs
Testes: `pytest`

### 2. App Flutter

```bash
flutter create .     # gera as pastas de plataforma sem sobrescrever lib/
flutter pub get
flutter run -d chrome    # ou -d windows
```

O app usa `http://localhost:8000` (web/desktop) e `http://10.0.2.2:8000` no emulador Android.
Para outro endereço: `flutter run --dart-define=API_URL=http://SEU_IP:8000`.

**Emulador/celular Android:** como a API é HTTP (sem HTTPS), adicione
`android:usesCleartextTraffic="true"` na tag `<application>` de
`android/app/src/main/AndroidManifest.xml`, e a permissão
`<uses-permission android:name="android.permission.INTERNET"/>` antes dela.
Em celular físico, rode a API com `uvicorn main:app --host 0.0.0.0` e use o IP do computador na rede.

Registro de teste: Nome do animal: Bidu; Espécie: Cão; Tutor: Ana.
