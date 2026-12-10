# Sprawozdanie z laboratorium

**Przedmiot / temat:** Aplikacja mobilna do monitorowania drgań (accel-server)  
**Autor:** Tomasz Kawa  
**Nr indeksu:** 180069  
**Data wykonania:** 9 grudnia 2026  
**Projekt:** Accel Monitor (`accel-monitor`)  
**Platforma:** Flutter (Android), telefon Motorola edge 60 pro  

---

## 1. Cel ćwiczenia

Celem było zaprojektowanie i uruchomienie aplikacji mobilnej będącej klientem HTTP serwera **accel-server** (firmware ESP32-S3, SoftAP). Aplikacja miała:

- połączyć się z siecią Wi‑Fi `accel-server` i odczytywać dane pomiarowe z API REST,
- prezentować listę modułów akcelerometrycznych (klucz: adres MAC),
- pokazywać metryki drgań (RMS, peak, dominanta, pasma), trend oraz widmo FFT,
- odpytywać serwer cyklicznie (bez WebSocket), z uwzględnieniem ograniczeń mikrokontrolera.

---

## 2. Opis systemu

```
moduły pomiarowe (1–4)  ──ESP-NOW──►  serwer ESP32-S3  ──Wi-Fi + HTTP──►  telefon
   akcelerometr + FFT                  AP „accel-server”                  Accel Monitor
```

| Parametr | Wartość |
|---|---|
| SSID | `accel-server` |
| Hasło | `12345678` |
| Adres API | `http://192.168.4.1` |
| Firmware (test) | accel-server **0.1.0** |

Serwer przechowuje wyłącznie ostatnie wartości (brak historii i surowych próbek). Trend i wizualizacje buduje aplikacja. Odpytywanie: `GET /api/nodes` co ~500 ms; widmo FFT co ~1 s (jedna oś), żądania sekwencyjne.

---

## 3. Realizacja aplikacji

### 3.1. Stack

- **Flutter / Dart** — UI Android (+ przygotowanie iOS)
- **http** — klient REST z kolejką (brak równoległych żądań)
- **fl_chart** — trend RMS i widmo FFT
- **shared_preferences** — etykiety modułów po MAC
- Cleartext HTTP (Android Network Security Config), ATS local networking (iOS)

### 3.2. Funkcje zaimplementowane

1. Ekran główny — status połączenia, lista węzłów, kolory łącza (ONLINE / DEGRADED / OFFLINE / ERROR).
2. Ekran szczegółów — RMS całkowity (przełącznik m/s² ↔ g), trend po `frameId`, metryki osi X/Y/Z, widmo FFT, RMS w pasmach, diagnostyka.
3. Zatrzymanie odpytywania w tle aplikacji.
4. Wykrywanie restartu serwera (`uptimeS`).

### 3.3. Struktura projektu

```
lib/
  api/accel_api.dart
  models/models.dart
  services/monitor_controller.dart
  screens/  (home, szczegóły, pomoc)
  widgets/  (karty, wykresy)
```

---

## 4. Przebieg testów

1. Zbudowano i zainstalowano aplikację na telefonie (`flutter run` / ADB).
2. Połączono telefon z siecią Wi‑Fi **accel-server**.
3. Zweryfikowano komunikację z `http://192.168.4.1` oraz odczyt modułu **FRONT_AXLE**.

### 4.1. Lista modułów — potwierdzenie połączenia

![Lista modułów](screenshots/01_lista_modulow.png)

| Pole | Wartość zaobserwowana |
|---|---|
| Serwer | accel-server **0.1.0**, 1/1 online |
| Moduł | **FRONT_AXLE**, link **online**, stan **pomiar** |
| Identyfikacja | MAC …**DF:18**, id serwera **1** |
| RMS całkowity | **0,225 m/s²** |
| Dominanta Z | **419,2 Hz** |
| Bateria | **66%** |
| Temperatura | **22,5 °C** |

### 4.2. Szczegóły — trend i oś Y

![Trend i oś Y](screenshots/02_trend_os_y.png)

Na wykresie trendu widoczny jest skok wartości RMS (zaburzenie / impuls w trakcie pomiaru), po czym sygnał wraca do poziomu bazowego. Dla osi **Y** odczytano m.in.:

| Parametr | Wartość |
|---|---|
| RMS | 0,138 m/s² |
| Peak | 0,408 m/s² |
| Peak–Peak | 0,761 m/s² |
| Mean | −5,546 m/s² (składowa stała / grawitacja) |
| Crest | 2,96 |
| Kurtosis | 2,39 |
| Dominanta | 24,5 Hz |
| Amp. dominanty | 0,020 m/s² |

Widmo FFT osi Y pokazuje wyraźny pik niskoczęstotliwościowy zgodny z dominantą.

### 4.3. Szczegóły — oś Z i trend ustalony

![Szczegóły oś Z](screenshots/03_szczegoly_os_z.png)

| Parametr (oś Z) | Wartość |
|---|---|
| RMS całkowity | ≈ 0,225 m/s² |
| RMS Z | 0,121 m/s² |
| Peak | 0,345 m/s² |
| Crest | 2,86 |
| Kurtosis | 2,37 |
| Dominanta Z | 949,4 Hz |
| Amp. dominanty | 0,012 m/s² |

Trend po uspokojeniu sygnału pozostaje stabilny (linie Σ / X / Y / Z).

### 4.4. Widmo FFT, pasma RMS i diagnostyka

![FFT, pasma, diagnostyka](screenshots/04_fft_pasma_diagnostyka.png)

**RMS w pasmach (przykładowy odczyt):**

| Pasmo | RMS |
|---|---|
| 10–100 Hz | 0,022 m/s² |
| 100–500 Hz | 0,043 m/s² |
| 500–1000 Hz | 0,050 m/s² |
| 1–2 kHz* | 0,067 m/s² |

\* Pasmo 1–2 kHz jest orientacyjne (poza wiarygodnym zakresem czujnika) — zgodnie z dokumentacją firmware.

**Diagnostyka modułu:**

| Pole | Wartość |
|---|---|
| MAC | **68:EE:8F:4E:DF:18** |
| RSSI | **−29 dBm** (bardzo dobry sygnał) |
| ODR / zakres | **6660 Hz · ±16 g** |
| Bateria | **66% (3917 mV)** |
| Temperatura | **22,4 °C** |
| Uptime modułu | **1 h 16 m** |
| Frame / sample rate | **#14866 · 6666,6 Hz** |
| Lost packets | **0** |

### 4.5. Przeliczenie na jednostki g

![Jednostki g](screenshots/05_jednostki_g.png)

Po włączeniu przełącznika jednostek (÷ 9,80665) metryki osi Z wyniosły m.in. RMS **0,012 g**, Peak **0,038 g**, P–P **0,073 g**, co potwierdza poprawność skalowania w aplikacji.

---

## 5. Wnioski

1. Aplikacja Accel Monitor poprawnie łączy się z serwerem **accel-server 0.1.0** i odczytuje dane modułu **FRONT_AXLE** w czasie rzeczywistym.
2. Zaimplementowano wymagane elementy API: lista węzłów, metryki, widmo FFT jednej osi, trend budowany lokalnie przy zmianie `frameId`.
3. Kluczowanie po MAC oraz lokalne etykiety spełniają wymaganie odporności na zmianę `id` po restarcie serwera.
4. Na telefonie fizycznym potwierdzono: status ONLINE, zerową utratę pakietów (`lostPackets = 0`), silny RSSI oraz spójność dominanty z kształtem widma FFT.
5. Do pełnego działania konieczna jest sieć SoftAP bez internetu; ruch przez LTE uniemożliwia dostęp do `192.168.4.1` (zaobserwowane wcześniej podczas testów ADB na sieci eduroam).

---

## 6. Załączniki

- Kod źródłowy projektu Flutter w repozytorium `accel-monitor`
- Zrzuty ekranu: katalog `docs/sprawozdanie/screenshots/`
- Specyfikacja API: instrukcja lab (accel-server 0.1.0)

---

*Sprawozdanie wygenerowane na podstawie testów aplikacji na urządzeniu Motorola edge 60 pro, 9.12.2026.*
