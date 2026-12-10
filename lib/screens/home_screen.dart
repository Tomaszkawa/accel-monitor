import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../services/monitor_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/connection_banner.dart';
import '../widgets/node_card.dart';
import 'help_screen.dart';
import 'node_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<MonitorController>().start();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final c = context.read<MonitorController>();
    c.setForeground(state == AppLifecycleState.resumed);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<MonitorController>();
    final nodes = c.nodes;

    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Accel Monitor', style: TextStyle(fontWeight: FontWeight.w700)),
            Text(
              'Moduły pomiarowe ESP-NOW',
              style: TextStyle(fontSize: 12, color: AppColors.muted),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Połączenie',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const HelpScreen()),
            ),
            icon: const Icon(Icons.info_outline_rounded),
          ),
        ],
      ),
      body: Column(
        children: [
          const ConnectionBanner(),
          if (c.serverRestarted)
            Material(
              color: AppColors.warn.withValues(alpha: 0.22),
              child: ListTile(
                dense: true,
                leading: const Icon(Icons.restart_alt, color: AppColors.warn),
                title: const Text(
                  'Serwer został zrestartowany — numeracja id mogła się zmienić',
                  style: TextStyle(fontSize: 13),
                ),
                trailing: TextButton(
                  onPressed: c.acknowledgeRestart,
                  child: const Text('OK'),
                ),
              ),
            ),
          Expanded(
            child: nodes.isEmpty
                ? _EmptyState(phase: c.phase)
                : RefreshIndicator(
                    color: AppColors.accent,
                    onRefresh: () => c.refreshStatus(),
                    child: ListView.separated(
                      padding: const EdgeInsets.fromLTRB(14, 14, 14, 28),
                      itemCount: nodes.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, i) {
                        final node = nodes[i];
                        return NodeCard(
                          node: node,
                          label: c.labelFor(node.mac, node),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) =>
                                    NodeDetailScreen(mac: node.mac),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.phase});
  final ConnectionPhase phase;

  @override
  Widget build(BuildContext context) {
    final connected = phase == ConnectionPhase.connected;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              connected ? Icons.sensors_off : Icons.wifi_tethering_error,
              size: 48,
              color: AppColors.muted,
            ),
            const SizedBox(height: 16),
            Text(
              connected
                  ? 'Brak zgłoszonych modułów'
                  : 'Oczekiwanie na serwer',
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: AppColors.text,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              connected
                  ? 'Serwer działa, ale żaden moduł jeszcze się nie zgłosił.'
                  : 'Połącz telefon z siecią Wi‑Fi „accel-server” (hasło 12345678), potem wróć tutaj.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.muted, height: 1.4),
            ),
          ],
        ),
      ),
    );
  }
}
