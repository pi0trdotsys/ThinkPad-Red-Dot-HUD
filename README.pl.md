<div align="center">

# ThinkPad Red Dot HUD

**Surowy, czerwono-czarny wygląd dla ThinkPada: wskaźniki na żywo na pulpicie, pasujący terminal i okna w kafelkach.**

[🇬🇧 English](README.md) · 🇵🇱 Polski

[![CI](https://github.com/pi0trdotsys/ThinkPad-Red-Dot-HUD/actions/workflows/ci.yml/badge.svg)](https://github.com/pi0trdotsys/ThinkPad-Red-Dot-HUD/actions/workflows/ci.yml)
![Windows 11](https://img.shields.io/badge/Windows-11-0078D4)
![Rainmeter 4+](https://img.shields.io/badge/Rainmeter-4%2B-19519B?logo=rainmeter&logoColor=white)
[![Licencja](https://img.shields.io/github/license/pi0trdotsys/ThinkPad-Red-Dot-HUD)](LICENSE)

[Instalacja](#jak-zacząć) · [Skróty](#skróty-klawiszowe) · [Zgłoś problem](https://github.com/pi0trdotsys/ThinkPad-Red-Dot-HUD/issues)

</div>

Do wyboru są dwie wersje. Pierwsza to jeden skin Rainmetera, który dodasz w kilka minut. Druga, o nazwie `redteam`, zmienia wygląd całego komputera: pulpitu, Windows Terminala, PowerShella, Debiana w WSL i układu okien. Kolor przewodni to czerwień ThinkPada, `#E2231A`.

## Zrzuty ekranu

| Dane systemu | Procesor, pamięć, sieć |
|:---:|:---:|
| <img src="redteam/docs/screenshots/fetch.png" alt="Skin Fetch w stylu terminala: logo ThinkPada, wersja Windows, model, procesor, pamięć, dysk, sieć, bateria i czas pracy" width="400"> | <img src="redteam/docs/screenshots/top.png" alt="Skin Top w stylu htop: paski szesnastu wątków procesora, pamięci i prędkość sieci" width="400"> |
| **WSL, dysk, bateria** | **Tapeta** |
| <img src="redteam/docs/screenshots/sys.png" alt="Skin Sys: stan WSL, wolne miejsce na dysku, poziom i historia baterii" width="400"> | <img src="redteam/windows/scripts/wallpaper.png" alt="Prawie czarna tapeta z cienką czerwoną ramką, siatką kropek i delikatną czerwoną poświatą" width="400"> |

Zrzuty pokazują drugą wersję w działaniu. Obecne skiny mają kilka wierszy więcej, na przykład programy, które zajmują najwięcej pamięci.

## Funkcje

- **Liczby na żywo na pulpicie.** Wątki procesora, pamięć, dysk, sieć, bateria i czas pracy w oknach stylizowanych na terminal.
- **WSL na pierwszy rzut oka.** Jeden ze skinów pokazuje, czy działają WSL i Docker Desktop oraz ile pamięci zajmuje WSL. Sam ich nie uruchamia.
- **Jedna paleta wszędzie:** Windows Terminal, PowerShell, zsh, tmux, fastfetch i ramki okien.
- **Terminal pod jednym klawiszem.** `Win` i klawisz z grawisem wysuwają go z góry ekranu.
- **Przydatny wiersz nad promptem** z adresami IP, pingiem i stanem VPN, w PowerShellu i w zsh.
- **Okna w kafelkach** dzięki komorebi: pięć pulpitów i klawisze jak w Vimie.
- **Dopasowanie do monitora.** Skrypt skaluje skiny, ustawia je na miejscu i rysuje tapetę w odpowiedniej rozdzielczości.
- **Tryb stacjonarny i mobilny** z osobnymi planami zasilania.
- **Prosta wersja na szybki start:** okrągłe wskaźniki, zegar, czas pracy, bateria i pogoda w jednym pliku.

## Jak zacząć

### Pojedynczy skin

1. Zainstaluj [Rainmeter](https://www.rainmeter.net/) 4.0 lub nowszy.
2. Skopiuj [`RedDotHUD.ini`](RedDotHUD.ini) do `Dokumenty\Rainmeter\Skins\RedDotHUD\`. Ostatni folder utwórz samodzielnie.
3. Otwórz plik w Notatniku i wpisz swoje miasto w `WeatherLocation`. Użyj zwykłych liter, a zamiast spacji `+`, na przykład `New+York`.
4. Kliknij prawym przyciskiem ikonę Rainmetera, wybierz **Manage**, znajdź `RedDotHUD` i kliknij dwukrotnie `RedDotHUD.ini`.

[`ThinkPadRedBlack.ini`](ThinkPadRedBlack.ini) to prostszy skin z poziomymi paskami i bez pogody. Dodajesz go tak samo. [README.txt](README.txt) opisuje też kolor akcentu w Windows, animowaną tapetę, pasek zadań i ikony.

### Cały wygląd

Potrzebujesz Windows 11 z Debianem w WSL, PowerShella 7, Gita, Rainmetera i czcionki JetBrainsMono Nerd Font.

> [!IMPORTANT]
> Te pliki powstały dla jednego laptopa. Przed instalacją przejrzyj tabelę poniżej.

| Co zmienić | Gdzie |
|---|---|
| ścieżkę `C:\Users\piotr` | dwanaście plików w `redteam\windows\scripts`, przede wszystkim `scale-skins.ps1` (Twój folder Rainmetera), `skin-base\Top.ini` i `skin-base\Sys.ini` |
| 9 GB pamięci i 12 wątków dla WSL | `redteam\windows\.wslconfig`, dobrane do 16 GB i 16 wątków |
| nazwę widoczną w tytułach okien | `skin-base\*.ini` |

W PowerShellu 7:

```powershell
winget install LGUG2Z.komorebi LGUG2Z.whkd junegunn.fzf
git clone https://github.com/pi0trdotsys/ThinkPad-Red-Dot-HUD.git
cd ThinkPad-Red-Dot-HUD
# teraz wprowadź zmiany z tabeli
pwsh -File redteam\windows\install.ps1
pwsh -File redteam\windows\powershell\install-powershell.ps1
```

Ostatni skrypt instaluje też przez winget starship, fastfetch, zoxide, bat i fd. Potem włącz w Rainmeterze skiny `RedTeam\Fetch`, `RedTeam\Top` i `RedTeam\Sys`. Tapeta jest w folderze `RedTeam` w Twoim folderze użytkownika.

Układanie okien i jego skróty włączysz w nowym oknie terminala poleceniem `komorebic start --whkd`. Jeśli mają startować razem z Windows, uruchom raz `komorebic enable-autostart --whkd`.

W Debianie, w tym samym folderze:

```bash
sudo apt install -y zsh tmux fzf zsh-autosuggestions zsh-syntax-highlighting fastfetch curl
bash redteam/wsl/install.sh
```

Do prompta potrzebny jest [starship](https://starship.rs) w `~/.local/bin`. `bat`, `fd` i `uv` są opcjonalne. Motywy dla btop i lazygit leżą w `redteam/wsl`; skopiuj je samodzielnie, jeśli używasz tych programów.

### Aktualizacja

Uruchom `git pull` i ponownie oba instalatory.

> [!WARNING]
> Instalatory zapisują kopię każdego zastępowanego pliku, z końcówką `.bak-dotfiles` albo `.bak-redteam`. Drugie uruchomienie może nadpisać pierwszą kopię, więc przenieś swoje oryginalne pliki w bezpieczne miejsce.

### Powrót do poprzedniego wyglądu

Przywróć kopie `.bak-dotfiles` i `.bak-redteam`. `revert-look.ps1` włącza z powrotem przezroczystość i usuwa kolor z paska zadań. `revert-packageA.ps1` przywraca zwykłe ramki okien, ikony pulpitu i pasek zadań, który się nie chowa, oraz wyłącza skin Top.

## Motyw holo

![Tapeta holo: hologram rozłożonego ThinkPada, projektory i czerwony krajobraz z siatki](redteam/windows/scripts/holo/preview-wallpaper.jpg)

Opcjonalny drugi wygląd dla `redteam`: tapeta 3D z projektorami ustawionymi pod dashboardami, przemalowane skiny, skin Core w kształcie reaktora, shader terminala, kursory, sekwencja startowa i ekran blokady.

```powershell
pwsh -File $HOME\RedTeam\theme.ps1 holo
```

Do poprzedniego wyglądu wrócisz przez `classic`. Skrypt przywraca kursory tylko z pliku `backup-v1-red-facet\cursors.json`, którego nie ma w tym repozytorium, więc najpierw zapisz nazwę swojego zestawu kursorów. `make-avatar.ps1` rysuje [pasujący avatar](redteam/windows/scripts/avatar/redteam-avatar.png).

Na ultraszerokich monitorach i na ekranach 16:9 o szerokości od 1600 px, czyli także na samym laptopie, hologram żyje: układ rozjaśnia się z obciążeniem procesora, ogniwa baterii wypełniają się do prawdziwego poziomu, a światło wentylatora przyspiesza z temperaturą (czujnika obrotów nie ma). Reaktor kręci się szybciej pod obciążeniem i od 80 °C rozżarza się ku bieli z małym bursztynowym ostrzeżeniem, a poniżej 75 °C wraca do normy. Zegar unosi się nad środkowym projektorem, ma oś 24 godzin, stan komputera i hasło zależne od dnia i godziny (teksty zmienisz w `holo\HudProbe.cs`), a każda wartość jest tylko w jednym miejscu. Na ekranie 16:9 panele są mniejsze, żeby obok zmieściły się hologram, reaktor i miasto. Na mniejszych ekranach panele zachowują rozmiar, zegar i baterię.

Część pulpitu jest klikalna: podpisy na belkach paneli (`taskmgr`, `github`, `settings`), wiersze WSL, dysku i sieci oraz pola pogody, stanu komputera i GitHuba przy zegarze. Pod kursorem podświetlają się na błękitno. Adresy zmienisz w `holo-skins.ps1` (panele) i `gen-holo.ps1` (zegar), zacznij od profilu na GitHubie i strony z prognozą.

Dane o GPU, dysku, procesach i WSL zbiera `hud-probe.exe`, mały program, który `holo-skins.ps1` kompiluje z `holo\HudProbe.cs` kompilatorem wbudowanym w Windows. Uruchamia się co 10 sekund i od razu kończy pracę.

Błękit oznacza dane ze świata. `hud-net.ps1` pobiera prognozę na 14 dni z Open-Meteo (bez klucza; wysyła tylko współrzędne z `hud-city.txt`, wpisz tam swoje miasto) oraz, przez zalogowane `gh`, stan CI, otwarte pull requesty i kalendarz kontrybucji Twojego konta. Działa po starcie, co 30 minut i po powrocie połączenia. Wszystko zapisuje na dysku: bez internetu dane są w użyciu przez 24 godziny, a potem szarzeją i pokazują swój wiek. Wschód i zachód słońca na osi doby są liczone lokalnie.

Słońce i księżyc jadą po śledzonej orbicie u góry ekranu. Ich położenie, wysokość i faza księżyca są liczone lokalnie. Deszcz, śnieg i błyskawice wynikają z zapisanej prognozy na bieżącą godzinę, więc działają też bez internetu. Gdy coś gra, ekran hologramu pokazuje widmo dźwięku, a projektory reagują na bas. Opady i muzyka działają tylko na zasilaczu i gdy widać pulpit; w innych chwilach ich skiny nie są załadowane. Sonda sprawdza poziom dźwięku bez otwierania strumienia, a nic nie jest nagrywane.

Za górami stoi miasto. Jego okna i neony zapalają się po zachodzie słońca i gasną późną nocą, a ruch powietrzny jest najgęstszy w godzinach szczytu. Pojazdy działają na tych samych warunkach co opady i muzyka.

## Skróty klawiszowe

| Klawisze | Działanie |
|---|---|
| `Win` + `` ` `` | wysuwany terminal |
| `Alt` + `Enter` | nowe okno terminala |
| `Alt` + `H` `J` `K` `L` | przejście do okna po lewej, niżej, wyżej lub po prawej |
| `Alt` + `Shift` + `H` `J` `K` `L` | przesunięcie okna |
| `Alt` + `1` do `5` | zmiana pulpitu |
| `Alt` + `Shift` + `1` do `5` | wysłanie okna na inny pulpit |
| `Alt` + `M` | tylko to jedno okno |
| `Alt` + `Shift` + `F` | okno pływające |
| `Alt` + `T` | ponowne ułożenie okien |
| `Alt` + `Shift` + `Q` | zamknięcie okna |
| `Alt` + `Shift` + `R` | ponowne wczytanie ustawień komorebi |

W obu powłokach jest też `z` do przeskakiwania między folderami, `Ctrl` + `R` do szukania w historii i krótkie polecenia `ll`, `gs`, `gl`, `..` oraz `e` (otwiera tu Eksplorator). Powitanie w PowerShellu wyłącza `$env:RT_NO_FETCH = 1`.

## Dodatkowe skrypty

Instalator dla Windows kopiuje skrypty PowerShell do folderu `RedTeam` w Twoim folderze użytkownika. Żaden nie działa według harmonogramu, dopóki sam tego nie ustawisz.

| Skrypt | Co robi |
|---|---|
| `apply-layout.ps1` | dopasowuje skiny i tapety do monitorów. Skin `Watch.ini` może go uruchamiać po każdym podłączeniu monitora |
| `scale-skins.ps1` | zmienia rozmiar skinów. Domyślnie 1.5, czyli skalowanie ekranu 150% |
| `theme.ps1` | przełącza wygląd `holo` i `classic` |
| `profile.ps1` | przełącza tryb stacjonarny i mobilny |
| `boot.ps1` | odtwarza na pulpicie krótki log startowy |
| `maintenance.ps1` | usuwa nieużywane dane Dockera i pliki tymczasowe starsze niż 7 dni oraz dopasowuje limit pamięci WSL. Zacznij od `-DryRun`, który tylko pokazuje plan |
| `set-lockscreen.ps1` | ustawia tapetę na ekranie blokady. Uruchom go w Windows PowerShell 5.1 |
| `defender-exclusions.ps1` | wyłącza skanowanie folderów z projektami przez Microsoft Defender. Tylko pokazuje plan, dopóki jako administrator nie dodasz `-Apply` |
| `redteam/wsl/bin/install-docker-ce.sh` | instaluje Docker Engine w Debianie. Prosi o `sudo` |

## Rozwiązywanie problemów

Te wskazówki dotyczą `RedDotHUD.ini`. Pełna lista jest w [README.txt](README.txt).

- **Wskaźniki są puste albo szare:** sprawdź, czy masz Rainmetera 4.0 lub nowszego.
- **Brak pogody:** nazwa miasta nie może mieć spacji ani polskich liter. Darmowy serwis wttr.in też czasem nie działa.
- **Napis o ładowaniu jest odwrotny:** zamień miejscami formuły `Hidden` w `[MeterBattCharging]` i `[MeterBattOnBattery]`.
- **Nic nie pomaga:** użyj `ThinkPadRedBlack.ini`, który korzysta tylko z podstawowych funkcji Rainmetera.

## Prywatność

- `RedDotHUD.ini` wysyła nazwę Twojego miasta do [wttr.in](https://wttr.in), żeby pobrać pogodę. `ThinkPadRedBlack.ini` z niczym się nie łączy.
- Wiersz nad promptem pyta `ifconfig.me` o Twój publiczny adres IP i pinguje `1.1.1.1`. Oba Twoje adresy IP widać potem w terminalu, więc uważaj przy robieniu zrzutów ekranu.
- Wyszukiwarka historii w zsh (atuin) trzyma wszystko na Twoim komputerze. Synchronizacja jest wyłączona.

## Technologie

- Skiny Rainmetera i skrypty PowerShell
- Windows Terminal, komorebi i whkd
- Debian w WSL z zsh, starship, fastfetch, tmux, zoxide i atuin

## Dla deweloperów

```
RedDotHUD.ini, ThinkPadRedBlack.ini   pierwsza wersja: pojedyncze skiny Rainmetera
redteam/windows/                      komorebi, whkd, Windows Terminal, limity WSL
redteam/windows/powershell/           profil PowerShella i jego instalator
redteam/windows/scripts/              skrypty, tapeta, źródła skinów w skin-base
redteam/wsl/                          zsh, starship, fastfetch, tmux, atuin, btop, lazygit
```

Skiny zmieniaj w `skin-base`, gdzie są w normalnym rozmiarze, a potem uruchom `scale-skins.ps1`. [CI](.github/workflows/ci.yml) sprawdza składnię wszystkich skryptów PowerShell i powłoki. Nie uruchamia ich.

## Status projektu

Aktywny. Druga wersja to osobista konfiguracja dla ThinkPada T14s Gen 1 z Windows 11 i Debianem 13, więc na innym komputerze trzeba wprowadzić zmiany opisane wyżej.

## Licencja

[MIT](LICENSE)
