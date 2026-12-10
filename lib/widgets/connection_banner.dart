import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../services/monitor_controller.dart';
import '../theme/app_theme.dart';

class ConnectionBanner extends StatelessWidget {
  const ConnectionBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.watch<MonitorController>();
    final Color bg;
    final String text;
    final IconData icon;

    switch (c.phase) {
      case ConnectionPhase.connected:
        final ver = c.status?.version;
        bg = AppColors.accentDim.withValues(alpha: 0.35);
        text = ver == null
            ? 'Połączono z accel-server'
            : 'accel-server $ver · ${c.status!.onlineNodes}/${c.status!.knownNodes} online';
        icon = Icons.wifi_rounded;
      case ConnectionPhase.connecting:
        bg = AppColors.warn.withValues(alpha: 0.25);
        text = 'Łączenie z 192.168.4.1…';
        icon = Icons.wifi_find_rounded;
      case ConnectionPhase.disconnected:
        bg = AppColors.danger.withValues(alpha: 0.28);
        text = 'Brak połączenia z serwerem — połącz Wi‑Fi „accel-server”';
        icon = Icons.wifi_off_rounded;
    }

    return Material(
      color: bg,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(
          children: [
            Icon(icon, size: 18, color: AppColors.text),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                text,
                style: const TextStyle(
                  color: AppColors.text,
                  fontSize: 13,
                  height: 1.25,
                ),
              ),
            ),
            if (c.phase == ConnectionPhase.disconnected)
              TextButton(
                onPressed: () => c.refreshStatus(),
                child: const Text('Ponów'),
              ),
          ],
        ),
      ),
    );
  }
}
