# Release Android

Versão declarada: `1.0.0+1`.

## Ambiente

- Flutter 3.50.1 stable
- Dart 3.14.0
- Ubuntu 24.04.5
- Android SDK 36
- Java 25

## Gerar artefatos

```bash
flutter build apk --release
flutter build appbundle --release
```

Se Firebase for necessário no artefato, passe os `--dart-define` descritos em [FIREBASE_SETUP.md](FIREBASE_SETUP.md). Os artefatos gerados nesta auditoria foram compilados sem Firebase configurado e iniciam em modo demonstrativo.

## Artefatos gerados nesta auditoria

Os artefatos foram compilados em modo demonstrativo, sem configuração Firebase. Ambos usam a assinatura padrão de depuração do Android (`C=US, O=Android, CN=Android Debug`); não são adequados para distribuição em produção.

| Artefato | Caminho | Tamanho | SHA-256 |
|---|---|---:|---|
| APK release | `build/app/outputs/flutter-apk/app-release.apk` | 54,631,851 bytes (52.1 MiB) | `6f1432eb32110b32910646bfeba4aec7273506b4f4bfdbcd947f5daaaa050bf1` |
| Android App Bundle | `build/app/outputs/bundle/release/app-release.aab` | 55,765,300 bytes (53.2 MiB) | `c4f878ad6c3acb95bd2e84e3e69f64abda3fd84d716ae4607f1ce9f7dd9b7668` |

O APK teve a assinatura verificada com `apksigner`; os arquivos não foram instalados nem testados em aparelho.

Para publicação, configure uma chave de assinatura própria fora do repositório e valide a instalação em dispositivo. Não use a chave debug para distribuição.
