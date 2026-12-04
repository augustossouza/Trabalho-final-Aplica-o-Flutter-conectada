# Matriz de rastreabilidade — 13 critérios

| # | Requisito | Arquivos / funcionalidade | Teste executado / evidência ainda necessária | Estado |
|---|---|---|---|---|
| 1 | Produto, autoria, problema, público e fluxo | `README.md`; telas em `lib/features/`; fluxo descrito | Fluxo demo em `integration_test/app_test.dart` (não executado em device); capturas de telas pendentes | Parcial |
| 2 | Repositório, versão e reprodução | `pubspec.yaml`, `pubspec.lock`, `.gitignore`, README | `flutter pub get`; documentar commit/autor pela equipe e capturar clone/execução | Implementado; autoria/evidência pendente |
| 3 | Arquitetura MVVM | `lib/features/*/views`, `viewmodels`, `lib/data/repositories`, `services`, `models` | `flutter analyze` limpo; comprovar estrutura no relatório | Implementado e analisado |
| 4 | Loading, success, empty, error e recuperação | `ViewStatus`, ViewModels, `app_states.dart`, login/formulários | Testes de ViewModel e widget; capturas de erro/retentativa pendentes | Parcialmente validado |
| 5 | Serviço Web | `OpenLibraryService`; API Open Library | Testes com `MockClient`: resposta, erro HTTP, vazio e conversão; captura de consulta real pendente | Implementado e testado com HTTP mock |
| 6 | Cache e offline | Cache Open Library em SharedPreferences; demo-books separado; Firestore persistence | Testes cache online/offline e persistência demo; offline real em aparelho pendente | Implementado; hardware pendente |
| 7 | Autenticação, sessão e logout | `FirebaseConfiguration`, `AuthRepository`, `AuthViewModel`, `AuthGate` | Testes sessão demo/logout; Firebase real depende de configuração e não foi verificado | Parcial / Firebase externo pendente |
| 8 | CRUD Firestore com UID | `BookRepository`, `BookModel`, `users/{uid}/books/{bookId}` | CRUD demo testado; Firestore real não foi acessado; UID verificado no código | Parcial / Firebase externo pendente |
| 9 | Regras de segurança | `firestore.rules`; `firebase-tests/firestore.rules.test.mjs` | 5 testes no Emulator Suite passaram: owner permitido; terceiro, anônimo e payloads inválidos negados | Implementado e validado no Emulator |
| 10 | Recurso nativo, permissão, alternativa e privacidade | `BookFormView`, `LocalImageStorage`, `AndroidManifest.xml` | Análise estática; câmera/galeria e recusas não foram exercitadas em dispositivo | Implementado parcialmente; hardware pendente |
| 11 | Testes unitários | `test/` — modelos, repositórios, autenticação, serviço Web e ViewModels | `flutter test`: 19 testes aprovados | Implementado e validado |
| 12 | Testes widget e integração | `test/widget_test.dart`, `test/library_states_test.dart`, `integration_test/app_test.dart` | Widgets aprovados; jornada preparada, mas sem dispositivo Android para executar | Widget validado; integração pendente |
| 13 | Análise, versão, assinatura e APK/AAB | `analysis_options.yaml`, `pubspec.yaml`, `android/app/build.gradle.kts`, `docs/RELEASE.md` | Analyze limpo; APK e AAB release gerados e identificados; assinatura debug verificada e não publicável | Build validado; assinatura de produção e teste em aparelho pendentes |

Nenhuma linha equivale a uma integração Firebase de produção. Configuração, publicação de regras, capturas e teste físico são evidências externas a concluir pelo grupo.
