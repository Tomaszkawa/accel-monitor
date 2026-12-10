# Accel Monitor

Aplikacja mobilna Flutter (Android / iOS) — klient HTTP dla **accel-server** (ESP32-S3 SoftAP).

**Autor sprawozdania:** Tomasz Kawa, nr indeksu **180069**

## Połączenie

| Parametr | Wartość |
|---|---|
| Wi‑Fi SSID | `accel-server` |
| Hasło | `12345678` |
| API | `http://192.168.4.1` |

Sieć nie ma internetu — wyłącz dane komórkowe, jeśli telefon omija Wi‑Fi.

## Sprawozdanie

Pełne sprawozdanie laboratoryjne ze zrzutami ekranu:

→ [`docs/sprawozdanie/SPRAWOZDANIE.md`](docs/sprawozdanie/SPRAWOZDANIE.md)

## Uruchomienie

```powershell
cd C:\Users\admin\Documents\accel-monitor
flutter pub get
flutter run -d <device_id>
```

## Funkcje

- Odpytywanie `GET /api/nodes` co ~500 ms (sekwencyjne)
- Widmo FFT jednej osi co ~1 s na ekranie szczegółów
- Kluczowanie modułów po **MAC** (etykiety lokalne)
- Trend RMS przy zmianie `frameId`
- Kolory łącza: ONLINE / DEGRADED / OFFLINE / ERROR
- Wstrzymanie pollingu w tle
- Cleartext HTTP + ATS local networking
