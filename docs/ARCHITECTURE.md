# Arquitetura

O aplicativo usa MVVM e Provider. Views fazem apresentação/interação, ViewModels expõem estado e ações, repositórios coordenam persistência e serviços tratam APIs e armazenamento local.

```text
View -> ViewModel -> Repository -> Firebase Auth / Firestore
                                  -> SharedPreferences (demo library)
ViewModel -> OpenLibraryService -> HTTP / SharedPreferences search cache
View -> ImagePicker -> LocalImageStorage -> app documents directory
```

## Diretórios

- `core`: tema, constantes, validações, estados e configuração Firebase.
- `data/models`: serialização e desserialização de livros, inclusive Timestamp.
- `data/repositories`: Auth, CRUD Firestore e persistência demonstrativa.
- `data/services`: Open Library HTTP/cache e gravação local de imagem.
- `features/*/views`: interface e interação.
- `features/*/viewmodels`: estados e ações para apresentação.
- `features/shared/widgets`: componentes visuais de estado.
- `firebase-tests`: testes de regras Firebase Emulator Suite.

## Isolamento e persistência

Em Firebase, `BookRepository` exige que o UID solicitado coincida com o usuário autenticado antes de acessar `users/{uid}/books/{bookId}`. As regras do Firestore aplicam a mesma fronteira no servidor. No demo, a biblioteca e o indicador de sessão ficam em chaves SharedPreferences próprias; o UID fictício existe somente nesse branch local e nunca é usado como fallback para Firebase.

No Android, o cache offline do Firestore é habilitado via `Settings(persistenceEnabled: true)`. O cache Open Library tem chave e ciclo separados da biblioteca. Capas pessoais ficam apenas no diretório local do app; `localImagePath` não é enviado nos documentos Firestore.

Se Firebase tiver opções fornecidas mas não inicializar, o app mostra uma tela de erro; não alterna silenciosamente para demo.
