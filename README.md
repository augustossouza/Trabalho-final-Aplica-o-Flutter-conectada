# Minha Biblioteca

Aplicativo Flutter para pesquisar livros na Open Library e organizar leituras pessoais. O problema atendido é manter, em um só lugar, títulos encontrados, situação de leitura e anotações. O público-alvo são leitores e estudantes que querem acompanhar sua própria biblioteca.

## Fluxo principal

1. Abrir o aplicativo e entrar ou criar uma conta.
2. Pesquisar por título e, opcionalmente, autor.
3. Adicionar um resultado ou cadastrar um livro manualmente.
4. Atualizar status, observações e capa.
5. Consultar os totais no painel ou remover um título.
6. Sair; uma sessão Firebase é restaurada pelo Firebase Auth.

## Tecnologias e arquitetura

- Flutter/Dart, Material 3 e Provider.
- MVVM: Views em `lib/features/*/views`, ViewModels em `lib/features/*/viewmodels`.
- Repositórios em `lib/data/repositories`; modelos em `lib/data/models`.
- Firebase Authentication e Cloud Firestore, quando configurados.
- Open Library via serviço HTTP dedicado; cache de pesquisa separado da biblioteca.
- SharedPreferences para o cache da pesquisa e biblioteca local do modo demo.
- `image_picker` e armazenamento app-local para capas escolhidas; imagens não são enviadas à nuvem.

## Dois modos explícitos

- **Firebase configurado**: opções explícitas são necessárias; livros são consultados em `users/{uid}/books/{bookId}`. Uma falha ao inicializar um Firebase configurado apresenta uma tela de erro e não muda silenciosamente para demo.
- **Modo demonstrativo local**: habilitado somente quando nenhuma opção Firebase foi fornecida. Aceita e-mail válido e senha de pelo menos seis caracteres apenas para testar a interface; não valida a conta, não envia recuperação de senha, não armazena a senha e não representa conexão Firebase. Sessão e livros demo persistem localmente.

O modo atual aparece na tela de login e no perfil.

## Executar

```bash
flutter pub get
flutter run
```

Para configurar Firebase, siga [docs/FIREBASE_SETUP.md](docs/FIREBASE_SETUP.md). Não há credenciais ou projeto Firebase real neste repositório.

## Testes

```bash
flutter analyze
flutter test
```

Teste de jornada em dispositivo:

```bash
flutter test integration_test/app_test.dart -d <id-do-dispositivo>
```

Regras Firestore no Emulator Suite:

```bash
cd firebase-tests
npm ci
npm run test:emulator
```

Consulte [docs/TESTING.md](docs/TESTING.md) para resultados e dependências do ambiente.

## Release Android

```bash
flutter build apk --release
flutter build appbundle --release
```

Os artefatos e hashes verificados estão em [docs/RELEASE.md](docs/RELEASE.md). A assinatura gerada nesta máquina usa a chave debug e não serve para publicação.

## Documentação acadêmica

- [Arquitetura](docs/ARCHITECTURE.md)
- [Firebase](docs/FIREBASE_SETUP.md)
- [Matriz de rastreabilidade](docs/MATRIZ_RASTREABILIDADE.md)
- [Evidências](docs/EVIDENCIAS.md)
