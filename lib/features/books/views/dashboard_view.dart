import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../auth/viewmodels/auth_viewmodel.dart';
import '../viewmodels/library_viewmodel.dart';
import '../../shared/widgets/app_states.dart';
import '../../../core/utils/view_state.dart';

class DashboardView extends StatelessWidget {
  const DashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    final library = context.watch<LibraryViewModel>();
    final auth = context.watch<AuthViewModel>();
    return Scaffold(
      appBar: AppBar(title: const Text('Minha Biblioteca')),
      body: library.status == ViewStatus.loading
          ? const LoadingView(message: 'Atualizando biblioteca...')
          : library.status == ViewStatus.error
          ? ErrorView(
              message: library.errorMessage ?? 'Erro ao carregar.',
              onRetry: () {
                final uid = auth.currentUid;
                if (uid != null) library.load(uid);
              },
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  child: ListTile(
                    leading: Icon(
                      auth.firebaseAvailable
                          ? Icons.cloud_done
                          : Icons.cloud_off,
                    ),
                    title: Text(auth.modeLabel),
                    subtitle: Text(
                      auth.firebaseAvailable
                          ? 'Serviços Firebase configurados para esta execução.'
                          : 'Sessão e livros são locais; não há conexão Firebase.',
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Resumo da leitura',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _MetricCard(
                        icon: Icons.book,
                        label: 'Livros',
                        value: '${library.books.length}',
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _MetricCard(
                        icon: Icons.check_circle,
                        label: 'Concluídos',
                        value: '${library.finishedCount}',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                const Text(
                  'Organize títulos, acompanhe seu progresso e registre observações.',
                ),
              ],
            ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Icon(icon, size: 36, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 8),
            Text(value, style: Theme.of(context).textTheme.headlineMedium),
            Text(label),
          ],
        ),
      ),
    );
  }
}
