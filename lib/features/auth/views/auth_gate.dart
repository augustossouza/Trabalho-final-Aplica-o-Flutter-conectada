import 'package:material_ui/material_ui.dart';

import '../../../core/utils/view_state.dart';
import '../../shared/widgets/app_states.dart';

import 'package:provider/provider.dart';

import '../viewmodels/auth_viewmodel.dart';
import 'login_view.dart';
import '../../home/views/home_shell.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthViewModel>(
      builder: (context, auth, _) {
        if (!auth.isReady || auth.status == ViewStatus.loading) {
          return const Scaffold(
            body: LoadingView(message: 'Restaurando sessão...'),
          );
        }
        if (auth.isAuthenticated) return const HomeShell();
        return const LoginView();
      },
    );
  }
}
