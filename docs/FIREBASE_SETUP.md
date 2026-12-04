# Firebase: configuração e limites

## Auditoria do workspace

Não foram encontrados `firebase_options.dart` nem `android/app/google-services.json`. Não havia projeto ou credenciais autorizadas disponíveis para conectar. Portanto, nenhuma identidade de projeto, chave ou configuração foi inventada, e regras não foram publicadas em um projeto remoto.

Os plugins `firebase_core`, `firebase_auth` e `cloud_firestore` estão declarados no `pubspec.yaml` e são registrados pelo Flutter Gradle plugin loader. Este projeto inicializa Firebase com `FirebaseOptions` explícitas via `--dart-define`; por isso não depende do Google Services Gradle plugin nem de `google-services.json`. A ausência de configuração não é tratada como conexão: modo demo aparece explicitamente. Se opções parciais forem passadas ou Firebase falhar, o aplicativo apresenta erro de inicialização em vez de entrar no demo.

## Configuração real

1. Crie ou selecione um projeto Firebase autorizado.
2. Registre o app Android com o application ID `br.edu.minha_biblioteca`.
3. Ative Email/Password em Authentication.
4. Crie o banco Cloud Firestore.
5. Copie os valores do registro Android em Project settings > Your apps.
6. Passe todas as opções obrigatórias ao executar/buildar:

```bash
flutter run \
  --dart-define=FIREBASE_API_KEY=VALOR_DO_PROJETO \
  --dart-define=FIREBASE_APP_ID=VALOR_DO_APP_ANDROID \
  --dart-define=FIREBASE_MESSAGING_SENDER_ID=VALOR_DO_PROJETO \
  --dart-define=FIREBASE_PROJECT_ID=ID_DO_PROJETO
```

Os valores acima são nomes de campos a substituir, não credenciais. O app também aceita `FIREBASE_AUTH_DOMAIN`, `FIREBASE_STORAGE_BUCKET` e `FIREBASE_MEASUREMENT_ID` opcionais. Não salve valores de configuração privada ou arquivos de assinatura no Git. A API key do Firebase para cliente não substitui Security Rules nem deve ser considerada autorização.

Opções parciais levam a uma mensagem de configuração incompleta. Com opções completas mas Firebase indisponível, a tela de erro permanece explícita; o demo não é ativado.

## Dados, UID e offline

O repositório verifica que o UID recebido corresponde a `FirebaseAuth.instance.currentUser.uid` antes de acessar Firestore. O caminho é `users/{uid}/books/{bookId}`. Android usa persistência offline do SDK Firestore, explicitamente habilitada com `Settings(persistenceEnabled: true)`. O SDK faz cache/sincronização de documentos; conflitos e dados não sincronizados seguem as políticas do próprio Firestore.

As regras estão em `firestore.rules`. Publique apenas no projeto autorizado:

```bash
firebase deploy --only firestore:rules --project ID_DO_PROJETO
```

## Emuladores

O projeto inclui configuração do Firestore Emulator. Para a aplicação também usar emuladores, inicie Auth e Firestore e passe os hosts:

```bash
firebase emulators:start --only auth,firestore
flutter run \
  --dart-define=FIREBASE_API_KEY=VALOR_DO_PROJETO \
  --dart-define=FIREBASE_APP_ID=VALOR_DO_APP_ANDROID \
  --dart-define=FIREBASE_MESSAGING_SENDER_ID=VALOR_DO_PROJETO \
  --dart-define=FIREBASE_PROJECT_ID=ID_DO_PROJETO \
  --dart-define=FIREBASE_AUTH_EMULATOR_HOST=10.0.2.2 \
  --dart-define=FIRESTORE_EMULATOR_HOST=10.0.2.2
```

Use `localhost` no mesmo host de desktop; `10.0.2.2` é para Android Emulator. Não conecte credenciais de produção a um emulador.

Os testes de regras independentes do app estão em `firebase-tests/`:

```bash
cd firebase-tests
npm ci
npm run test:emulator
```
