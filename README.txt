THINKPAD RED-BLACK RICE — INSTRUKCJA (v2, HUD "Stark-style")
================================================================

MASZ DWA SKINY DO WYBORU:
- ThinkPadRedBlack.ini  -> prosta, "pewna" wersja (paski liniowe CPU/RAM/dysk + zegar)
- RedDotHUD.ini         -> rozbudowana wersja HUD: radialne wskaźniki, siatka w tle,
                           narożne "celowniki", zegar, uptime, pogoda, bateria
                           (bardziej złożona, patrz sekcja TROUBLESHOOTING niżej)

Zalecam zacząć od RedDotHUD.ini — jeśli coś się nie wyrenderuje, masz
ThinkPadRedBlack.ini jako pewny fallback.

KROK 1 — Kolory systemowe Windows (0 zł, 2 minuty)
----------------------------------------------------
1. Ustawienia > Personalizacja > Kolory
2. Tryb koloru: Ciemny
3. Kolor motywu: Niestandardowy > wpisz HEX E6141E
4. Włącz: "Pokaż kolor motywu na pasku Start i pasku zadań"
5. Włącz: "Pokaż kolor motywu na paskach tytułowych i obramowaniach okien"

KROK 2 — Rainmeter
----------------------------------------------------
1. Pobierz i zainstaluj Rainmeter: https://www.rainmeter.net/
2. Skopiuj RedDotHUD.ini do folderu:
   Dokumenty\Rainmeter\Skins\RedDotHUD\RedDotHUD.ini
   (musisz sam stworzyć podfolder "RedDotHUD")
3. PRZED załadowaniem — otwórz plik w Notatniku i w sekcji [Variables]
   ustaw WeatherLocation na swoje miasto (angielska/ascii nazwa, np.
   Warsaw, Krakow, Wroclaw — bez polskich znaków i bez spacji w nazwie
   dwuczłonowej, np. "New+York")
4. Kliknij prawym na ikonę Rainmeter w zasobniku systemowym > Manage
5. W liście skinów po lewej znajdź "RedDotHUD" > kliknij dwukrotnie
   na RedDotHUD.ini żeby go załadować
6. Przeciągnij widget tam, gdzie chcesz (środek/róg ekranu)
7. Kliknij prawym na widget > Position > "Stay on Desktop" +
   opcjonalnie "Load on Windows start"

KROK 3 — Animowana tapeta (Lively Wallpaper, darmowe)
----------------------------------------------------
1. Pobierz: https://rocksdanister.github.io/lively/ (albo z Microsoft Store)
2. Zakładka "Wallpapers" > + Dodaj > przeglądaj bibliotekę wbudowaną,
   szukaj czegoś abstrakcyjnego (particles / grid / waves) w klimacie HUD
3. Jeśli wallpaper ma suwak koloru — ustaw czerwony E6141E
4. Alternatywa: darmowy loop wideo "red black abstract" / "hud grid" z
   Pexels.com lub Pixabay.com (licencja darmowa) dodany w Lively jako "Wideo"

KROK 4 — Pasek zadań (opcjonalnie)
----------------------------------------------------
ExplorerPatcher: https://github.com/valinet/ExplorerPatcher — pełna
kontrola nad kolorem/przezroczystością paska zadań na Windows 11.

KROK 5 — Ikony i kursor (opcjonalnie)
----------------------------------------------------
Poszukaj na deviantart.com lub Winstep.net darmowego pakietu ikon
"red black" / "crimson". Kursor: Ustawienia > Bluetooth i urządzenia >
Mysz > Dodatkowe ustawienia myszy > zakładka Wskaźniki.

================================================================
TROUBLESHOOTING — RedDotHUD.ini
================================================================

Ten skin używa bardziej zaawansowanych funkcji Rainmetera (dynamiczne
łuki Shape, formuły w opcjach, WebParser). Poniżej najczęstsze problemy:

PROBLEM: Radialne wskaźniki (CPU/RAM/DISK/BATT) nie pokazują czerwonego
łuku, albo są puste/błędne.
POPRAWKA: Upewnij się że masz Rainmeter w wersji 4.0 lub nowszej
(Manage > About). Jeśli dalej nie działa, w sekcjach [MeterCPUArc],
[MeterRAMArc], [MeterDiskArc], [MeterBattArc] sprawdź czy linijka
DynamicVariables=1 jest obecna — to ona pozwala wstawić wartość
pomiaru [MeasureX] wewnątrz formuły kąta. Jako fallback możesz
usunąć te 4 sekcje *Arc i zostawić same *Track (będą wtedy szare,
statyczne obręcze) albo przełączyć się na ThinkPadRedBlack.ini.

PROBLEM: Linijka pogody (WX ...) pokazuje pusty tekst albo "Error".
POPRAWKA: Sprawdź połączenie z internetem i czy nazwa miasta w
WeatherLocation nie zawiera polskich znaków/spacji. Możesz też
ręcznie sprawdzić w przeglądarce adres:
https://wttr.in/Warsaw?format=%C+%t
— jeśli tam też nie działa, wttr.in może mieć chwilową przerwę
(darmowy serwis, czasem bywa niedostępny) — spróbuj ponownie później.

PROBLEM: Napis CHARGING / ON BATTERY zawsze widoczny albo nigdy.
POPRAWKA: To korzysta z formuły Hidden=(1-[MeasureBatteryStatus]) —
jeśli działa odwrotnie do oczekiwań (np. pokazuje "ON BATTERY" mimo
że laptop jest podłączony do prądu), po prostu zamień miejscami
formuły Hidden między sekcjami [MeterBattCharging] i
[MeterBattOnBattery]. Jeśli robi problemy — usuń obie sekcje,
reszta skina działa niezależnie od nich.

PROBLEM: Uptime pokazuje dziwny format albo błąd.
POPRAWKA: To wbudowany plugin SysInfo (SysInfoData=UPTIME) — powinien
działać od razu na każdej instalacji Rainmetera. Jeśli nie, sprawdź
w Manage > About czy plugin SysInfo.dll jest wymieniony jako wczytany.

Jeśli wolisz nie bawić się w debugowanie — ThinkPadRedBlack.ini
(pierwsza, prostsza wersja) korzysta wyłącznie ze sprawdzonych,
podstawowych funkcji i powinna zadziałać od razu bez poprawek.
