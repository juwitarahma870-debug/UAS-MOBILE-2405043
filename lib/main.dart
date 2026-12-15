import 'package:flutter/material.dart';
import 'models/gear_item.dart';
import 'models/user_account.dart';
import 'screens/catalog_screen.dart';
import 'screens/detail_item_screen.dart';
import 'screens/form_item_screen.dart';
import 'screens/login_screen.dart';
import 'screens/profile_screen.dart';
import 'services/local_database_service.dart';
import 'widgets/bottom_nav_bar.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const LensVaultApp());
}

class LensVaultApp extends StatelessWidget {
  const LensVaultApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LensVault',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF1D4ED8),
      ),
      home: const RootGate(),
    );
  }
}

class RootGate extends StatefulWidget {
  const RootGate({super.key});

  @override
  State<RootGate> createState() => _RootGateState();
}

class _RootGateState extends State<RootGate> {
  UserAccount? _currentUser;

  @override
  Widget build(BuildContext context) {
    if (_currentUser == null) {
      return LoginScreen(
        onLoginSuccess: (UserAccount user) {
          setState(() => _currentUser = user);
        },
      );
    }

    return MainShellScreen(
      user: _currentUser!,
      onUserUpdated: (UserAccount updatedUser) {
        setState(() => _currentUser = updatedUser);
      },
      onLogout: () {
        setState(() => _currentUser = null);
      },
    );
  }
}

class MainShellScreen extends StatefulWidget {
  final UserAccount user;
  final ValueChanged<UserAccount> onUserUpdated;
  final VoidCallback onLogout;

  const MainShellScreen({
    super.key,
    required this.user,
    required this.onUserUpdated,
    required this.onLogout,
  });

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  int _selectedIndex = 0;
  List<GearItem> _items = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadItems();
  }

  Future<void> _loadItems() async {
    setState(() => _isLoading = true);
    try {
      final List<GearItem> loaded =
          await LocalDatabaseService.instance.getAllGearItems();
      if (!mounted) return;
      setState(() => _items = loaded);
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _openItemDetail(GearItem item) async {
    final bool? shouldRefresh = await Navigator.push<bool>(
      context,
      MaterialPageRoute<bool>(
        builder: (_) => DetailItemScreen(item: item),
      ),
    );

    if (!mounted) return;
    if (shouldRefresh == true) {
      await _loadItems();
    }
  }

  Future<void> _handleSavedInInputTab() async {
    await _loadItems();
    if (!mounted) return;
    setState(() => _selectedIndex = 0);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Data katalog berhasil disimpan.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = [
      CatalogScreen(
        items: _items,
        isLoading: _isLoading,
        onRefresh: _loadItems,
        onItemTap: _openItemDetail,
      ),
      FormItemScreen(
        onSavedInTab: _handleSavedInInputTab,
      ),
      ProfileScreen(
        user: widget.user,
        onProfileUpdated: widget.onUserUpdated,
        onLogout: widget.onLogout,
      ),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: pages,
      ),
      bottomNavigationBar: BottomNavBar(
        currentIndex: _selectedIndex,
        onTap: (int index) {
          setState(() => _selectedIndex = index);
        },
      ),
    );
  }
}