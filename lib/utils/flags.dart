class FlagBit {
  final int mask;
  final String label;
  const FlagBit(this.mask, this.label);
}

const qualityFlags = [
  FlagBit(1, 'Luka w danych'),
  FlagBit(2, 'Przesterowanie'),
  FlagBit(4, 'Sample rate nominalny'),
  FlagBit(8, 'Przepełnienie bufora'),
];

const axisFlags = [
  FlagBit(1, 'Sygnał płaski'),
  FlagBit(2, 'Błędne obliczenia'),
  FlagBit(4, 'Oś nasycona'),
  FlagBit(8, 'Dominanta > 1000 Hz'),
];

const alarmFlags = [
  FlagBit(1, 'Bateria: ostrzeżenie'),
  FlagBit(2, 'Bateria: alarm'),
  FlagBit(4, 'Bateria: krytyczna'),
  FlagBit(8, 'Błąd czujnika'),
  FlagBit(16, 'Przepełnienie bufora'),
  FlagBit(32, 'Błąd komunikacji z czujnikiem'),
  FlagBit(64, 'Utrata próbek'),
  FlagBit(128, 'Przesterowanie'),
  FlagBit(256, 'Stan baterii nieznany'),
  FlagBit(512, 'Temperatura nieznana'),
  FlagBit(1024, 'Mało pamięci'),
  FlagBit(2048, 'Błędy transmisji'),
  FlagBit(4096, 'Moduł nie nadąża'),
  FlagBit(8192, 'Konfiguracja fabryczna'),
];

List<String> decodeFlags(int value, List<FlagBit> table) {
  if (value == 0) return const [];
  return [
    for (final b in table)
      if ((value & b.mask) != 0) b.label,
  ];
}

String linkLabel(String link) {
  switch (link) {
    case 'DISCOVERED':
      return 'łączenie';
    case 'ONLINE':
      return 'online';
    case 'DEGRADED':
      return 'osłabiony';
    case 'OFFLINE':
      return 'offline';
    case 'ERROR':
      return 'błąd';
    default:
      return link.toLowerCase();
  }
}

String deviceStateLabel(String state) {
  switch (state) {
    case 'BOOT':
      return 'start';
    case 'SELF_TEST':
      return 'autotest';
    case 'IDLE':
      return 'bezczynny';
    case 'MEASURING':
      return 'pomiar';
    case 'ERROR':
      return 'błąd';
    case 'LOW_BATTERY':
      return 'niska bateria';
    case 'DEEP_SLEEP':
      return 'sen';
    default:
      return state;
  }
}

String lastErrorLabel(int code) {
  switch (code) {
    case 257:
      return 'Niski poziom baterii';
    case 258:
      return 'Bateria krytyczna';
    case 513:
      return 'Czujnik nie odpowiada';
    case 514:
      return 'Czujnik zrestartowany';
    case 769:
      return 'Przeciążenie obliczeń';
    case 1025:
      return 'Błąd zapisu konfiguracji';
    case 1281:
      return 'Nieprawidłowy restart';
    default:
      return 'Kod $code';
  }
}
