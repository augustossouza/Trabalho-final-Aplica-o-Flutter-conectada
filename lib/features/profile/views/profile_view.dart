import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../auth/viewmodels/auth_viewmodel.dart';

class ProfileView extends StatelessWidget {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthViewModel>();
    return Scaffold(
      appBar: AppBar(title: const Text('Perfil')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const CircleAvatar(radius: 40, child: Icon(Icons.person, size: 40)),
          const SizedBox(height: 16),
          const Text('Minha conta', textAlign: TextAlign.center),
          const SizedBox(height: 24),
          Card(
            child: ListTile(
              leading: Icon(
                auth.firebaseAvailable ? Icons.cloud_done : Icons.cloud_off,
              ),
              title: Text(auth.modeLabel),
              subtitle: Text(
                auth.firebaseAvailable
                    ? 'Autenticação e biblioteca estão configuradas para usar Firebase.'
                    : 'Este modo não representa conexão Firebase. Sessão e livros demo são guardados neste dispositivo.',
              ),
            ),
          ),
          if (auth.errorMessage != null)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                auth.errorMessage!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          const SizedBox(height: 8),
          const Card(
            child: ListTile(
              leading: Icon(Icons.cloud_outlined),
              title: Text('Dados offline e imagens'),
              subtitle: Text(
                'No Android, o Firestore mantém seu cache offline. O cache de pesquisas Open Library é separado. Capas selecionadas são locais e não são enviadas para Firebase Storage.',
              ),
            ),
          ),
          const SizedBox(height: 8),
          const Card(
            child: ListTile(
              leading: Icon(Icons.info_outline),
              title: Text('Limites do modo de demonstração'),
              subtitle: Text(
                'Sem configuração válida, autenticação demonstrativa e biblioteca são locais e persistentes. Recuperação de senha por e-mail não está disponível.',
              ),
            ),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            key: const Key('logoutButton'),
            onPressed: auth.signOut,
            icon: const Icon(Icons.logout),
            label: const Text('Sair'),
          ),
        ],
      ),
    );
  }
}
