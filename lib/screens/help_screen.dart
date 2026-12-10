import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Połączenie')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const _Block(
            title: 'Sieć Wi‑Fi serwera',
            body:
                'SSID: accel-server\nHasło: 12345678\nAdres: http://192.168.4.1\n\n'
                'Sieć nie ma internetu. Jeśli telefon kieruje ruch przez LTE, '
                'aplikacja „nie widzi” serwera — wyłącz dane komórkowe albo '
                'wymuszenie Wi‑Fi w ustawieniach systemu.',
          ),
          const SizedBox(height: 12),
          const _Block(
            title: 'Android',
            body:
                'Aplikacja zezwala na nieszyfrowany HTTP do 192.168.4.1.\n'
                'Połącz się ręcznie z siecią accel-server w ustawieniach Wi‑Fi. '
                'Przy braku odpowiedzi sprawdź, czy system nie wrócił do LTE.',
          ),
          const SizedBox(height: 12),
          const _Block(
            title: 'iOS',
            body:
                'Przy pierwszym zapytaniu system poprosi o dostęp do sieci lokalnej. '
                'Zezwól. Sieć accel-server wybierz w Ustawienia → Wi‑Fi.',
          ),
          const SizedBox(height: 12),
          const _Block(
            title: 'Odpytywanie',
            body:
                'Lista modułów: co ~500 ms\n'
                'Widmo FFT: co ~1 s (tylko na ekranie szczegółów)\n'
                'Żądania są sekwencyjne — serwer to mikrokontroler.\n'
                'W tle odpytywanie jest wstrzymane.',
          ),
          const SizedBox(height: 12),
          const _Block(
            title: 'Tożsamość modułu',
            body:
                'Kluczem jest MAC, nie id serwera. Po restarcie serwera id może '
                'się zmienić. Etykiety (np. „Przednia oś”) zapisuj w aplikacji — '
                'przypisanie idzie po adresie MAC.',
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Kolory łącza',
                  style: TextStyle(
                    color: AppColors.muted,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 10),
                _Legend(color: AppColors.chartX, label: 'DISCOVERED — łączenie'),
                _Legend(color: AppColors.accent, label: 'ONLINE — działa'),
                _Legend(color: AppColors.warn, label: 'DEGRADED — cisza > 2,5 s'),
                _Legend(color: AppColors.offline, label: 'OFFLINE — cisza > 5 s'),
                _Legend(color: AppColors.danger, label: 'ERROR — błąd czujnika'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Block extends StatelessWidget {
  const _Block({required this.title, required this.body});
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: AppColors.muted,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            body,
            style: const TextStyle(
              color: AppColors.text,
              height: 1.45,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.label});
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(label,
                style: const TextStyle(color: AppColors.text, fontSize: 13)),
          ),
        ],
      ),
    );
  }
}
