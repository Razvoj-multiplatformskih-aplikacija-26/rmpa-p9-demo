# Demo: kôd specifičan za platformu

Materijal za predmet **Razvoj multiplatformskih aplikacija** (Softversko inženjerstvo, IV godina, Računarski fakultet). Prati Predavanje 9, „Kôd specifičan za platformu“.

Predavači: Luka Petrović (lpetrovic@raf.rs), Nikola Paunović (npaunovic@raf.rs).

Primer je mogućnost koju nemaju sve platforme: da li je na uređaju uključena štednja energije.

- `power_state/`: plugin. Port `PowerSavingReader`, implementacija za Android u Kotlinu preko Pigeon-a, a za macOS, Windows, Linux i veb Dart klasa koja vraća `unknown`.
- `power_app/`: Android aplikacija. Ista vrednost preko kanala i direktnim pozivom kroz JNI (JNIgen), sa merenjem; ID rezervacije kroz ručni kanal i kroz Pigeon.
- `fallback_app/`: isti plugin na macOS-u i u pregledaču.
- `ffi_memory/`: `strlen` iz C biblioteke preko `dart:ffi` i ko oslobađa memoriju.
- `event_order/`: kada `await` nastavlja u odnosu na sledeći događaj.
- `termini_modul/`: Flutter modul sa ekranom slobodnih termina.
- `termini_host/`: nativna Android aplikacija u Kotlinu koja prikazuje modul (add-to-app).
- `tool/measure_demo3.py`: merenje vremena do prvog frejma za `termini_host`.
- `packages/design_tokens/`: boje i razmaci iz primera Rafstoran.

Potrebni su Flutter 3.47 (Dart 3.13), Android SDK 36 i JDK 17; za `fallback_app` i macOS Xcode. Merenja su rađena na emulatoru Android 14 (API 34, arm64).

## Kanal i direktan poziv

```sh
cd power_app
flutter pub get
flutter run --profile
```

Dugme „Izmeri kanal i direktan poziv“ pozove `isPowerSaveMode` 500 puta za zagrevanje, a zatim 30 serija po 200 poziva, jednom preko kanala (`PowerApi`, Pigeon) i jednom direktno (`PowerManager` iz JNIgen veza). Ekran i log (`P8DEMO`) pokazuju medijanu i raspon po pozivu i nit na kojoj radi kôd platforme. Štednja se na emulatoru uključuje sa `adb shell settings put global low_power 1`.

Izmereno u pet pokretanja (profile, emulator): kanal 225–282 µs po pozivu, direktan poziv 2,1–3,6 µs. Kotlin primalac kanala i JNI poziv rade na niti `main`.

`lib/platform/jni_power_saving.dart` je isti poziv kao adapter iza porta: `main()` ga na Androidu postavlja umesto podrazumevanog, a plugin se ne menja.

Dugmad „id 42“ i „id 3000000001“ šalju isti ID ručnim kanalom, gde ga Kotlin čita kao `Int`, i kroz Pigeon, gde je `Long`:

```
id 3000000001 → Rezervacija #-1294967295
Pigeon, id 3000000001 → Rezervacija #3000000001
```

Generisani fajlovi su u repozitorijumu. Pravi ih ponovo:

```sh
dart run pigeon --input pigeons/reservation_api.dart   # u power_app
dart run pigeon --input pigeons/power_api.dart         # u power_state
dart run tool/jnigen.dart                              # u power_app, posle jednog flutter build apk
```

## Platforma bez implementacije

```sh
cd fallback_app
flutter pub get
flutter run -d macos
flutter run -d chrome
```

Na obe platforme ekran prikazuje `štednja: unknown → uobičajeno osvežavanje termina`. Plugin za njih ima samo Dart klasu: `dartPluginClass` za macOS, Windows i Linux i `pluginClass` sa `fileName` za veb (`power_state/pubspec.yaml`).

Stanje iz pitalice 1: u `power_state/pubspec.yaml` ostaviti samo `android`. Analiza i gradnja za veb prolaze:

```
$ flutter analyze
No issues found!
$ flutter build web
✓ Built build/web
```

U pregledaču poziv pada, jer za veb nije registrovana nijedna implementacija, pa poruku kanala nema ko da primi:

```
PlatformException(channel-error, Unable to establish connection on channel: "dev.flutter.pigeon.power_state.PowerApi.isPowerSaveMode".)
```

## Strana funkcija i memorija

```sh
cd ffi_memory
dart pub get
dart run bin/main.dart
```

Ispisuje `strlen = 11` i `strlen = 3`. Prvi tekst oslobađa pozivalac u `finally`, drugi `Arena` na kraju bloka.

C biblioteku koju paket gradi sam daje šablon `flutter create --template=package_ffi <ime>`: `hook/build.dart` je prevede, a biblioteka završi u `lib/arm64-v8a/` u APK-u i kao `.framework` u macOS aplikaciji.

## Redosled događaja

```sh
dart run event_order/order.dart
```

```
dogadjaj: odgovor
await nastavlja
dogadjaj: sledeci
```

## Flutter u nativnoj aplikaciji

```sh
cd termini_modul
flutter pub get
flutter build aar --no-debug --no-profile
cd ../termini_host
./gradlew installRelease
```

`termini_host` čita AAR iz `../termini_modul/build/host/outputs/repo`. Putanju do Android SDK-a daje `ANDROID_HOME` ili `local.properties` (`sdk.dir=…`).

Ekran „Restoran“ je Android View u zelenom okviru. Prvo dugme otvara Flutter ekran (`FlutterActivity` sa keširanim engine-om), drugo prikazuje Flutter deo u istom ekranu (`FlutterView`). Flutter deo ima plavi okvir.

| Nativni ekran | FlutterActivity | FlutterView |
|---|---|---|
| ![Nativni ekran](screenshots/native.png) | ![FlutterActivity](screenshots/flutter_activity.png) | ![FlutterView](screenshots/flutter_view.png) |

Režim se bira pri pokretanju:

```sh
adb shell am start -n rs.raf.p08.host/.MainActivity --es mode kesiran
```

- `nativni`, `nov`, `kesiran`, `grupa`: vreme od `startActivity` do prvog frejma, u logu `P8DEMO3`. Keširan engine i prvi engine grupe naprave se 3 s ranije; drugi engine grupe pravi se unutar merenja.
- `ugradjen`: otvara ekran sa `FlutterView`.
- `poruka`: Kotlin pozove kanal `termini`, a Dart ispiše `izaberi: Petak 20:00`.

`python3 tool/measure_demo3.py` pokreće svaki režim 15 puta, nasumičnim redom, i aplikaciju pre svakog pokretanja zaustavi. Izmereno 25. 11. 2026, release, emulator pokrenut bez prozora:

| Režim | Medijana | Raspon |
|---|---|---|
| nativni ekran | 26,0 ms | 19,8–33,8 ms |
| nov engine | 266,2 ms | 234,5–371,1 ms |
| keširan engine | 221,0 ms | 192,9–237,0 ms |
| drugi engine iz grupe | 226,8 ms | 192,5–247,4 ms |

Brojevi važe za taj emulator. Na drugom uređaju se meri ponovo.
