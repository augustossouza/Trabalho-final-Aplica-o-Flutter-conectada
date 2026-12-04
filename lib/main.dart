import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'core/firebase/firebase_configuration.dart';
import 'core/theme/app_theme.dart';
import 'data/repositories/auth_repository.dart';
import 'data/repositories/book_repository.dart';
import 'data/services/open_library_service.dart';
import 'features/auth/viewmodels/auth_viewmodel.dart';
import 'features/books/viewmodels/book_viewmodel.dart';
import 'features/books/viewmodels/library_viewmodel.dart';
import 'features/books/viewmodels/search_viewmodel.dart';
import 'features/auth/views/splash_view.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  var firebaseAvailable = false;
  String? firebaseStartupError;
  try {
    final configuration = FirebaseConfiguration.fromEnvironment();
    if (configuration != null) {
      await Firebase.initializeApp(options: configuration.options);
      const authEmulatorHost = String.fromEnvironment(
        'FIREBASE_AUTH_EMULATOR_HOST',
      );
      const firestoreEmulatorHost = String.fromEnvironment(
        'FIRESTORE_EMULATOR_HOST',
      );
      if (authEmulatorHost.isNotEmpty) {
        await FirebaseAuth.instance.useAuthEmulator(authEmulatorHost, 9099);
      }
      if (firestoreEmulatorHost.isNotEmpty) {
        FirebaseFirestore.instance.useFirestoreEmulator(
          firestoreEmulatorHost,
          8080,
        );
      }
      FirebaseFirestore.instance.settings = const Settings(
        persistenceEnabled: true,
      );
      firebaseAvailable = true;
    }
  } on Object catch (error) {
    firebaseStartupError =
        'Firebase foi configurado, mas não pôde ser inicializado. '
        'O aplicativo não mudou para o modo demonstrativo. '
        'Detalhe: $error';
  }

  final authRepository = AuthRepository(firebaseAvailable: firebaseAvailable);
  final bookRepository = BookRepository(firebaseAvailable: firebaseAvailable);

  runApp(
    MinhaBibliotecaApp(
      authRepository: authRepository,
      bookRepository: bookRepository,
      firebaseStartupError: firebaseStartupError,
    ),
  );
}

class MinhaBibliotecaApp extends StatelessWidget {
  const MinhaBibliotecaApp({
    super.key,
    required this.authRepository,
    required this.bookRepository,
    required this.firebaseStartupError,
  });

  final AuthRepository authRepository;
  final BookRepository bookRepository;
  final String? firebaseStartupError;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthViewModel(authRepository)),
        ChangeNotifierProvider(create: (_) => LibraryViewModel(bookRepository)),
        ChangeNotifierProvider(
          create: (_) => SearchViewModel(OpenLibraryService()),
        ),
        ChangeNotifierProvider(create: (_) => BookViewModel(bookRepository)),
      ],
      child: MaterialApp(
        title: 'Minha Biblioteca',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: ThemeMode.system,
        home: firebaseStartupError == null
            ? const SplashView()
            : FirebaseStartupErrorView(message: firebaseStartupError!),
      ),
    );
  }
}

class FirebaseStartupErrorView extends StatelessWidget {
  const FirebaseStartupErrorView({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.cloud_off,
                  size: 56,
                  color: Theme.of(context).colorScheme.error,
                ),
                const SizedBox(height: 16),
                Text(
                  'Falha ao iniciar o Firebase',
                  style: Theme.of(context).textTheme.headlineSmall,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Text(message, textAlign: TextAlign.center),
                const SizedBox(height: 16),
                const Text(
                  'Corrija a configuração e reinicie. Nenhum modo alternativo foi ativado.',
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
