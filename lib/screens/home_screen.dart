import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/providers.dart';
import '../theme/app_theme.dart';
import '../widgets/connection_status_indicator.dart';
import 'visualization_panel.dart';
import 'collection_panel.dart';
import 'dashboard_screen.dart';
import 'settings_panel.dart';

/// Écran principal avec sidebar (desktop) ou onglets (mobile)
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  // Focus node pour les raccourcis clavier
  final FocusNode _keyboardFocusNode = FocusNode();

  @override
  void dispose() {
    _keyboardFocusNode.dispose();
    super.dispose();
  }

  void _onDestinationSelected(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 600;

    return KeyboardListener(
      focusNode: _keyboardFocusNode,
      autofocus: true,
      onKeyEvent: _handleKeyEvent,
      child: Scaffold(
        appBar: _buildAppBar(context),
        body: isDesktop ? _buildDesktopLayout() : _buildMobileLayout(),
        bottomNavigationBar: isDesktop ? null : _buildBottomNav(context),
      ),
    );
  }

  AppBar _buildAppBar(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final connectionProvider = context.watch<ConnectionProvider>();

    return AppBar(
      // Status de connexion à l'extrême gauche
      leading: Padding(
        padding: const EdgeInsets.only(left: 8),
        child: Center(
          child: ConnectionBadge(status: connectionProvider.status),
        ),
      ),
      leadingWidth: 120,

      // Bouton de connexion juste après le status
      title: Row(
        children: [
          IconButton(
            icon: Icon(
              connectionProvider.isConnected ? Icons.link_off : Icons.link,
              color: connectionProvider.isConnected
                  ? AppColors.error
                  : AppColors.primary,
            ),
            onPressed: () async {
              if (connectionProvider.isConnected) {
                await connectionProvider.disconnect();
              } else {
                final success = await connectionProvider.connect();
                if (!success && mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        connectionProvider.lastError ?? 'Échec de connexion',
                      ),
                      backgroundColor: AppColors.error,
                      action: SnackBarAction(
                        label: 'Paramètres',
                        textColor: Colors.white,
                        onPressed: () {
                          setState(() => _currentIndex = 3);
                        },
                      ),
                    ),
                  );
                }
              }
            },
            tooltip: connectionProvider.isConnected
                ? 'Déconnecter'
                : 'Connecter',
          ),
          const SizedBox(width: 8),
          const Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.sign_language,
                  color: AppColors.primary,
                ),
                SizedBox(width: 8),
                Text('GestureLabel'),
              ],
            ),
          ),
        ],
      ),
      actions: [
        IconButton(
          icon: Icon(
            themeProvider.isDarkMode ? Icons.light_mode : Icons.dark_mode,
          ),
          onPressed: themeProvider.toggleTheme,
          tooltip: 'Changer de thème',
        ),
        IconButton(
          icon: const Icon(Icons.help_outline),
          onPressed: () => _showHelpDialog(context),
          tooltip: 'Aide',
        ),
      ],
    );
  }

  // Layout desktop avec sidebar à gauche
  Widget _buildDesktopLayout() {
    return Row(
      children: [
        // Sidebar stylisée
        Container(
          width: 240,
          decoration: BoxDecoration(
            color: Theme.of(context).brightness == Brightness.dark
                ? AppColors.surfaceDark
                : AppColors.surfaceLight,
            border: Border(
              right: BorderSide(
                color: Theme.of(context).dividerColor,
                width: 1,
              ),
            ),
          ),
          child: Column(
            children: [
              // Header de la sidebar avec logo
              Container(
                padding: const EdgeInsets.symmetric(
                  vertical: AppSpacing.xl,
                  horizontal: AppSpacing.lg,
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.sm),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(AppRadius.md),
                      ),
                      child: const Icon(
                        Icons.sign_language,
                        color: AppColors.primary,
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'GestureLabel',
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            'Collecte de données',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),

              // Navigation items
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(
                    vertical: AppSpacing.md,
                    horizontal: AppSpacing.md,
                  ),
                  children: [
                    _buildNavItem(
                      icon: Icons.edit_outlined,
                      selectedIcon: Icons.edit,
                      label: 'Collecte',
                      index: 0,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    _buildNavItem(
                      icon: Icons.show_chart_outlined,
                      selectedIcon: Icons.show_chart,
                      label: 'Visualisation',
                      index: 1,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    _buildNavItem(
                      icon: Icons.dashboard_outlined,
                      selectedIcon: Icons.dashboard,
                      label: 'Dashboard',
                      index: 2,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    _buildNavItem(
                      icon: Icons.settings_outlined,
                      selectedIcon: Icons.settings,
                      label: 'Paramètres',
                      index: 3,
                    ),
                  ],
                ),
              ),

              // Footer avec version
              Container(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  children: [
                    const Divider(height: 1),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      'Version 1.0.0',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        // Contenu principal
        Expanded(
          child: _buildContent(),
        ),
      ],
    );
  }

// Méthode helper pour créer les items de navigation
  Widget _buildNavItem({
    required IconData icon,
    required IconData selectedIcon,
    required String label,
    required int index,
  }) {
    final isSelected = _currentIndex == index;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _onDestinationSelected(index),
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
          decoration: BoxDecoration(
            color: isSelected
                ? AppColors.primary.withValues(alpha: 0.1)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: isSelected
                ? Border.all(
              color: AppColors.primary.withValues(alpha: 0.3),
              width: 1,
            )
                : null,
          ),
          child: Row(
            children: [
              Icon(
                isSelected ? selectedIcon : icon,
                color: isSelected ? AppColors.primary : Colors.grey,
                size: 24,
              ),
              const SizedBox(width: AppSpacing.lg),
              Expanded(
                child: Text(
                  label,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: isSelected ? AppColors.primary : null,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                  ),
                ),
              ),
              if (isSelected)
                Container(
                  width: 4,
                  height: 24,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
  // Layout mobile sans sidebar
  Widget _buildMobileLayout() {
    return _buildContent();
  }

  // Contenu selon l'index sélectionné
  Widget _buildContent() {
    return IndexedStack(
      index: _currentIndex,
      children: const [
        CollectionPanel(),
        VisualizationPanel(),
        DashboardScreen(),
        SettingsPanel(),
      ],
    );
  }

  Widget _buildBottomNav(BuildContext context) {
    return NavigationBar(
      selectedIndex: _currentIndex,
      onDestinationSelected: _onDestinationSelected,
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.edit_outlined),
          selectedIcon: Icon(Icons.edit),
          label: 'Collecte',
        ),
        NavigationDestination(
          icon: Icon(Icons.show_chart_outlined),
          selectedIcon: Icon(Icons.show_chart),
          label: 'Visualisation',
        ),
        NavigationDestination(
          icon: Icon(Icons.dashboard_outlined),
          selectedIcon: Icon(Icons.dashboard),
          label: 'Dashboard',
        ),
        NavigationDestination(
          icon: Icon(Icons.settings_outlined),
          selectedIcon: Icon(Icons.settings),
          label: 'Paramètres',
        ),
      ],
    );
  }

  void _handleKeyEvent(KeyEvent event) {
    if (event is! KeyDownEvent) return;

    final collection = context.read<CollectionProvider>();
    final connection = context.read<ConnectionProvider>();

    // Espace = Play/Pause (uniquement dans la section Collecte)
    if (event.logicalKey == LogicalKeyboardKey.space && _currentIndex == 0) {
      if (connection.isConnected && !collection.isStopped) {
        collection.toggleRecording();
      }
    }
  }

  void _showHelpDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.help_outline, color: AppColors.primary),
            SizedBox(width: AppSpacing.sm),
            Text('Aide'),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildHelpSection(
                'Navigation',
                'L\'application comporte 4 sections :\n'
                    '• Collecte : Enregistrer des gestes\n'
                    '• Visualisation : Voir les données en temps réel\n'
                    '• Dashboard : Gérer et exporter les données\n'
                    '• Paramètres : Configurer la connexion ESP32',
              ),
              const SizedBox(height: AppSpacing.lg),
              _buildHelpSection(
                'Connexion',
                'Utilisez le bouton de connexion en haut ou allez dans Paramètres '
                    'pour configurer l\'adresse IP et le port de votre ESP32.',
              ),
              const SizedBox(height: AppSpacing.lg),
              _buildHelpSection(
                'Collecte de données',
                '1. Cliquez Play pour commencer un échantillon\n'
                    '2. Effectuez le geste\n'
                    '3. Cliquez Pause pour sauvegarder l\'échantillon\n'
                    '4. Répétez autant de fois que nécessaire\n'
                    '5. Cliquez Stop puis annotez et enregistrez',
              ),
              const SizedBox(height: AppSpacing.lg),
              _buildHelpSection(
                'Raccourcis clavier',
                '• Espace : Play/Pause (dans la section Collecte)',
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Fermer'),
          ),
        ],
      ),
    );
  }

  Widget _buildHelpSection(String title, String content) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(content),
      ],
    );
  }
}