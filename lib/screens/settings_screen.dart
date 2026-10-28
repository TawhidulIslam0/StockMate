import 'package:flutter/material.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.darkMode,
    required this.onDarkModeChanged,
    required this.onResetDemo,
  });

  final bool darkMode;
  final ValueChanged<bool> onDarkModeChanged;
  final VoidCallback onResetDemo;

  Future<void> _loadDemo(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Load sample inventory?'),
        content: const Text('This replaces your current products and clears sales history. Use it to explore StockMate with example data.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Load sample data')),
        ],
      ),
    );
    if (confirmed == true) {
      onResetDemo();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Sample inventory loaded.')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
        children: [
          Text('Settings', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w900)),
          const SizedBox(height: 5),
          const Text('Make StockMate work for you'),
          const SizedBox(height: 22),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(color: scheme.primaryContainer, borderRadius: BorderRadius.circular(22)),
            child: Row(children: [
              Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: scheme.primary, borderRadius: BorderRadius.circular(15)), child: const Icon(Icons.inventory_2_rounded, color: Colors.white)),
              const SizedBox(width: 13),
              const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('StockMate', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
                SizedBox(height: 3),
                Text('Free inventory management'),
              ])),
              const Icon(Icons.check_circle, color: Color(0xFF167D65)),
            ]),
          ),
          const SizedBox(height: 18),
          Card(
            color: scheme.surface,
            child: Column(children: [
              SwitchListTile(
                value: darkMode,
                onChanged: onDarkModeChanged,
                secondary: const Icon(Icons.dark_mode_outlined),
                title: const Text('Dark theme'),
                subtitle: const Text('Use a darker appearance'),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.science_outlined),
                title: const Text('Load sample inventory'),
                subtitle: const Text('Replace products with example items'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _loadDemo(context),
              ),
            ]),
          ),
          const SizedBox(height: 18),
          Text('About & privacy', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          Card(
            color: scheme.surface,
            child: const Column(children: [
              ListTile(leading: Icon(Icons.wifi_off_outlined), title: Text('Works offline'), subtitle: Text('No internet or account required.')),
              Divider(height: 1),
              ListTile(leading: Icon(Icons.lock_outline), title: Text('Data stays on your device'), subtitle: Text('No backend, analytics, or ad SDK.')),
              Divider(height: 1),
              ListTile(leading: Icon(Icons.money_off_csred_outlined), title: Text('Always free'), subtitle: Text('No subscriptions, ads, or in-app purchases.')),
            ]),
          ),
          const SizedBox(height: 20),
          Center(child: Text('StockMate • Version 1.0.0', style: Theme.of(context).textTheme.bodySmall)),
        ],
      ),
    );
  }
}
