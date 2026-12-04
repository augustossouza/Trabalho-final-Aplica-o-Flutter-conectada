import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../auth/viewmodels/auth_viewmodel.dart';
import '../../books/viewmodels/library_viewmodel.dart';
import '../../books/views/dashboard_view.dart';
import '../../books/views/search_view.dart';
import '../../books/views/library_view.dart';
import '../../profile/views/profile_view.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = context.read<AuthViewModel>();
      if (auth.currentUid != null) {
        context.read<LibraryViewModel>().load(auth.currentUid!);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      const DashboardView(),
      const SearchView(),
      const LibraryView(),
      const ProfileView(),
    ];
    return Scaffold(
      body: IndexedStack(index: _index, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (index) => setState(() => _index = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Início',
          ),
          NavigationDestination(
            key: Key('searchNavigation'),
            icon: Icon(Icons.search),
            label: 'Pesquisar',
          ),
          NavigationDestination(
            key: Key('libraryNavigation'),
            icon: Icon(Icons.library_books_outlined),
            selectedIcon: Icon(Icons.library_books),
            label: 'Biblioteca',
          ),
          NavigationDestination(
            key: Key('profileNavigation'),
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Perfil',
          ),
        ],
      ),
    );
  }
}
