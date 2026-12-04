# Testes e resultados

## Comandos Dart/Flutter

```bash
flutter pub get
dart format .
flutter analyze
flutter test
```

Testes unitários usam `MockClient`, repositório demonstrativo e dependências falsas; não fazem chamadas a serviços externos. Eles cobrem parsing, timestamp, cache offline, erros HTTP, validação, persistência demo, estados do ViewModel e CRUD. Testes widget verificam validação do login e criação visível de livro. A jornada de integração em `integration_test/app_test.dart` percorre login demo, busca mockada, inclusão, atualização, exclusão e logout.

## Regras Firestore

```bash
cd firebase-tests
npm ci
npm run test:emulator
```

O teste usa o projeto isolado `demo-minha-biblioteca` no Emulator Suite e verifica proprietário permitido, outro UID negado, usuário não autenticado negado, payload inválido negado e campos de atualização fora da lista negados.

## Resultados executados nesta auditoria

- `flutter pub get`: concluído.
- `dart format .`: concluído.
- `flutter analyze`: nenhum problema.
- `flutter test`: 19 testes aprovados.
- `npm run test:emulator`: 5 testes de regras aprovados.
- Teste de integração em dispositivo: não executado; o ambiente não possui dispositivo/emulador Android conectado. A tentativa retornou “No supported devices connected”; o Linux disponível não está habilitado como target do projeto.

Os resultados são desta execução e não comprovam login em projeto Firebase real ou execução em hardware.
