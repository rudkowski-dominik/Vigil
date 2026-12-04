/// Translations added in 1.3: How to fix steps and the SSH and Safari checks.
/// Setting names follow System Settings in each language.
extension Translations {
    static let text13: [String: [Language: String]] = [
        "How to fix": [.pl: "Jak to naprawić", .de: "So behebst du es", .ru: "Как исправить", .es: "Cómo solucionarlo"],
        "SSH Keys That Can Sign In": [.pl: "Klucze SSH z dostępem do logowania", .de: "SSH-Schlüssel mit Anmeldezugriff", .ru: "Ключи SSH с правом входа", .es: "Claves SSH que pueden iniciar sesión"],
        "No keys can sign in to this Mac over SSH.": [.pl: "Żaden klucz nie może zalogować się do tego Maca przez SSH.", .de: "Kein Schlüssel kann sich per SSH an diesem Mac anmelden.", .ru: "Ни один ключ не может войти на этот Mac по SSH.", .es: "Ninguna clave puede iniciar sesión en este Mac por SSH."],
        "Key without a name": [.pl: "Klucz bez nazwy", .de: "Schlüssel ohne Namen", .ru: "Ключ без имени", .es: "Clave sin nombre"],

        "Open Privacy & Security, scroll to FileVault and click Turn On. Save the recovery key somewhere safe, not on this Mac.": [
            .pl: "Otwórz Prywatność i ochrona, przewiń do FileVault i kliknij Włącz. Zapisz klucz odzyskiwania w bezpiecznym miejscu, nie na tym Macu.",
            .de: "Öffne Datenschutz & Sicherheit, scrolle zu FileVault und klicke auf Einschalten. Bewahre den Wiederherstellungsschlüssel sicher auf, nicht auf diesem Mac.",
            .ru: "Откройте «Конфиденциальность и безопасность», прокрутите до FileVault и нажмите «Включить». Сохраните ключ восстановления в надёжном месте, не на этом Mac.",
            .es: "Abre Privacidad y seguridad, baja hasta FileVault y haz clic en Activar. Guarda la clave de recuperación en un lugar seguro, no en este Mac."],
        "Open Network › Firewall and turn it on. In Options you can also turn on stealth mode.": [
            .pl: "Otwórz Sieć › Zapora i włącz ją. W Opcjach możesz też włączyć tryb ukrycia.",
            .de: "Öffne Netzwerk › Firewall und schalte sie ein. Unter Optionen kannst du auch den Tarnmodus aktivieren.",
            .ru: "Откройте «Сеть» › «Брандмауэр» и включите его. В «Параметрах» можно также включить режим невидимости.",
            .es: "Abre Red › Firewall y actívalo. En Opciones también puedes activar el modo oculto."],
        "Start up in Recovery (hold the power button on Apple silicon), open Terminal from the Utilities menu, run csrutil enable and restart.": [
            .pl: "Uruchom Maca w trybie odzyskiwania (na Apple silicon przytrzymaj przycisk zasilania), otwórz Terminal z menu Narzędzia, wpisz csrutil enable i uruchom ponownie.",
            .de: "Starte in die Wiederherstellung (bei Apple Chips den Ein-/Ausschalter gedrückt halten), öffne das Terminal im Menü Dienstprogramme, führe csrutil enable aus und starte neu.",
            .ru: "Загрузитесь в режиме восстановления (на Apple silicon удерживайте кнопку питания), откройте Терминал в меню «Утилиты», выполните csrutil enable и перезагрузитесь.",
            .es: "Arranca en Recuperación (en Apple silicon mantén pulsado el botón de encendido), abre Terminal desde el menú Utilidades, ejecuta csrutil enable y reinicia."],
        "Open Terminal and run sudo spctl --global-enable. Then, in Privacy & Security, allow apps from the App Store and identified developers.": [
            .pl: "Otwórz Terminal i wpisz sudo spctl --global-enable. Następnie w Prywatność i ochrona zezwól na aplikacje z App Store i od zidentyfikowanych deweloperów.",
            .de: "Öffne das Terminal und führe sudo spctl --global-enable aus. Erlaube dann unter Datenschutz & Sicherheit Apps aus dem App Store und von verifizierten Entwicklern.",
            .ru: "Откройте Терминал и выполните sudo spctl --global-enable. Затем в «Конфиденциальности и безопасности» разрешите приложения из App Store и от известных разработчиков.",
            .es: "Abre Terminal y ejecuta sudo spctl --global-enable. Después, en Privacidad y seguridad, permite apps del App Store y de desarrolladores identificados."],
        "Open General › Software Update, click the ⓘ next to Automatic Updates and turn on Install Security Responses and system files.": [
            .pl: "Otwórz Ogólne › Uaktualnienia, kliknij ⓘ obok Automatyczne uaktualnienia i włącz instalowanie poprawek bezpieczeństwa i plików systemowych.",
            .de: "Öffne Allgemein › Softwareupdate, klicke auf ⓘ neben Automatische Updates und aktiviere die Installation von Sicherheitsmaßnahmen und Systemdateien.",
            .ru: "Откройте «Основные» › «Обновление ПО», нажмите ⓘ рядом с «Автоматическими обновлениями» и включите установку мер безопасности и системных файлов.",
            .es: "Abre General › Actualización de software, haz clic en ⓘ junto a Actualizaciones automáticas y activa instalar respuestas de seguridad y archivos del sistema."],
        "Open General › Software Update and click Update Now. Save your work first: the Mac may restart.": [
            .pl: "Otwórz Ogólne › Uaktualnienia i kliknij Uaktualnij teraz. Najpierw zapisz pracę, bo Mac może się uruchomić ponownie.",
            .de: "Öffne Allgemein › Softwareupdate und klicke auf Jetzt aktualisieren. Sichere vorher deine Arbeit: der Mac startet eventuell neu.",
            .ru: "Откройте «Основные» › «Обновление ПО» и нажмите «Обновить сейчас». Сначала сохраните работу: Mac может перезагрузиться.",
            .es: "Abre General › Actualización de software y haz clic en Actualizar ahora. Guarda antes tu trabajo: el Mac puede reiniciarse."],
        "Install waiting updates in General › Software Update. XProtect updates itself with them.": [
            .pl: "Zainstaluj oczekujące uaktualnienia w Ogólne › Uaktualnienia. XProtect zaktualizuje się razem z nimi.",
            .de: "Installiere ausstehende Updates unter Allgemein › Softwareupdate. XProtect aktualisiert sich damit.",
            .ru: "Установите ожидающие обновления в «Основные» › «Обновление ПО». XProtect обновится вместе с ними.",
            .es: "Instala las actualizaciones pendientes en General › Actualización de software. XProtect se actualiza con ellas."],
        "Open your Apple Account › iCloud, click See All next to Saved to iCloud and turn on Find My Mac.": [
            .pl: "Otwórz Konto Apple › iCloud, kliknij Pokaż wszystko obok Zachowane w iCloud i włącz Znajdź mój Mac.",
            .de: "Öffne deinen Apple Account › iCloud, klicke neben In iCloud gesichert auf Alle anzeigen und aktiviere Meinen Mac suchen.",
            .ru: "Откройте «Аккаунт Apple» › iCloud, нажмите «Показать все» рядом с «Сохранено в iCloud» и включите «Найти Mac».",
            .es: "Abre tu Cuenta de Apple › iCloud, haz clic en Ver todo junto a Guardado en iCloud y activa Buscar mi Mac."],
        "Open Lock Screen and set Require password after screen saver begins or display is turned off to Immediately or 5 minutes at most.": [
            .pl: "Otwórz Ekran blokady i ustaw wymaganie hasła po włączeniu wygaszacza lub wyłączeniu ekranu na Natychmiast albo najwyżej 5 minut.",
            .de: "Öffne Sperrbildschirm und stelle Passwort nach Beginn des Bildschirmschoners oder Ausschalten des Displays verlangen auf Sofort oder höchstens 5 Minuten.",
            .ru: "Откройте «Экран блокировки» и установите запрос пароля после включения заставки или выключения дисплея на «Сразу» или не больше 5 минут.",
            .es: "Abre Pantalla bloqueada y ajusta Solicitar contraseña tras iniciarse el salvapantallas o apagarse la pantalla a Inmediatamente o 5 minutos como máximo."],
        "Open Users & Groups and set Automatically log in as to Off.": [
            .pl: "Otwórz Użytkownicy i grupy i ustaw Automatycznie loguj jako na Wyłączone.",
            .de: "Öffne Benutzer:innen & Gruppen und stelle Automatisch anmelden als auf Aus.",
            .ru: "Откройте «Пользователи и группы» и установите «Автоматический вход» на «Выключено».",
            .es: "Abre Usuarios y grupos y ajusta Iniciar sesión automáticamente como a Desactivado."],
        "Open Users & Groups, click the ⓘ next to Guest User and turn off Allow guests to log in.": [
            .pl: "Otwórz Użytkownicy i grupy, kliknij ⓘ obok Gość i wyłącz Zezwalaj gościom na logowanie.",
            .de: "Öffne Benutzer:innen & Gruppen, klicke auf ⓘ neben Gastbenutzer und deaktiviere Gästen erlauben, sich anzumelden.",
            .ru: "Откройте «Пользователи и группы», нажмите ⓘ рядом с «Гостевым пользователем» и выключите вход для гостей.",
            .es: "Abre Usuarios y grupos, haz clic en ⓘ junto a Usuario invitado y desactiva Permitir que los invitados inicien sesión."],
        "Open General › Sharing and turn off Remote Login, unless you connect to this Mac over SSH.": [
            .pl: "Otwórz Ogólne › Udostępnianie i wyłącz Zdalne logowanie, chyba że łączysz się z tym Makiem przez SSH.",
            .de: "Öffne Allgemein › Teilen und deaktiviere Entfernte Anmeldung, außer du verbindest dich per SSH mit diesem Mac.",
            .ru: "Откройте «Основные» › «Общий доступ» и выключите «Удалённый вход», если не подключаетесь к этому Mac по SSH.",
            .es: "Abre General › Compartir y desactiva Sesión remota, salvo que te conectes a este Mac por SSH."],
        "Open General › Sharing and turn off Screen Sharing, unless you use it. If you do, mark it as intended.": [
            .pl: "Otwórz Ogólne › Udostępnianie i wyłącz Udostępnianie ekranu, jeśli z niego nie korzystasz. Jeśli korzystasz, oznacz je jako celowe.",
            .de: "Öffne Allgemein › Teilen und deaktiviere Bildschirmfreigabe, wenn du sie nicht nutzt. Wenn doch, markiere sie als beabsichtigt.",
            .ru: "Откройте «Основные» › «Общий доступ» и выключите «Общий экран», если не пользуетесь им. Если пользуетесь, отметьте как намеренное.",
            .es: "Abre General › Compartir y desactiva Compartir pantalla si no la usas. Si la usas, márcala como intencionada."],
        "Open General › Sharing and turn off File Sharing, unless other devices need your shared folders.": [
            .pl: "Otwórz Ogólne › Udostępnianie i wyłącz Udostępnianie plików, chyba że inne urządzenia potrzebują Twoich folderów.",
            .de: "Öffne Allgemein › Teilen und deaktiviere Dateifreigabe, außer andere Geräte brauchen deine freigegebenen Ordner.",
            .ru: "Откройте «Основные» › «Общий доступ» и выключите «Общий доступ к файлам», если другим устройствам не нужны ваши папки.",
            .es: "Abre General › Compartir y desactiva Compartir archivos, salvo que otros dispositivos necesiten tus carpetas."],
        "Open General › Sharing and turn off Remote Apple Events.": [
            .pl: "Otwórz Ogólne › Udostępnianie i wyłącz Zdalne zdarzenia Apple.",
            .de: "Öffne Allgemein › Teilen und deaktiviere Entfernte Apple-Events.",
            .ru: "Откройте «Основные» › «Общий доступ» и выключите «Удалённые события Apple».",
            .es: "Abre General › Compartir y desactiva Eventos Apple remotos."],
        "Open ~/.ssh/authorized_keys in a text editor and delete the lines of keys you don't recognize. Each line is one key; its name is at the end.": [
            .pl: "Otwórz ~/.ssh/authorized_keys w edytorze tekstu i usuń wiersze kluczy, których nie rozpoznajesz. Każdy wiersz to jeden klucz, a jego nazwa jest na końcu.",
            .de: "Öffne ~/.ssh/authorized_keys in einem Texteditor und lösche die Zeilen von Schlüsseln, die du nicht kennst. Jede Zeile ist ein Schlüssel; sein Name steht am Ende.",
            .ru: "Откройте ~/.ssh/authorized_keys в текстовом редакторе и удалите строки незнакомых ключей. Каждая строка — один ключ, его имя в конце.",
            .es: "Abre ~/.ssh/authorized_keys en un editor de texto y borra las líneas de las claves que no reconozcas. Cada línea es una clave; su nombre está al final."],
        "Open General › AirDrop & Handoff and set AirDrop to Contacts Only. Turn on Everyone for 10 Minutes only when you need it.": [
            .pl: "Otwórz Ogólne › AirDrop i Handoff i ustaw AirDrop na Tylko kontakty. Opcję Wszyscy przez 10 minut włączaj tylko wtedy, gdy jej potrzebujesz.",
            .de: "Öffne Allgemein › AirDrop & Handoff und stelle AirDrop auf Nur Kontakte. Aktiviere Jeder für 10 Minuten nur, wenn du es brauchst.",
            .ru: "Откройте «Основные» › «AirDrop и Handoff» и выберите «Только контакты». «Для всех на 10 минут» включайте только при необходимости.",
            .es: "Abre General › AirDrop y Handoff y ajusta AirDrop a Solo contactos. Activa Todos durante 10 minutos solo cuando lo necesites."],
        "If you don't use an app on the list, quit or remove it. To block it, turn on the firewall and choose Block incoming connections for it in Options.": [
            .pl: "Jeśli nie używasz aplikacji z listy, zamknij ją lub usuń. Aby ją zablokować, włącz zaporę i w Opcjach wybierz dla niej Blokuj połączenia przychodzące.",
            .de: "Wenn du eine App der Liste nicht nutzt, beende oder entferne sie. Um sie zu sperren, schalte die Firewall ein und wähle für sie unter Optionen Eingehende Verbindungen blockieren.",
            .ru: "Если вы не пользуетесь приложением из списка, закройте или удалите его. Чтобы заблокировать, включите брандмауэр и в «Параметрах» выберите для него блокировку входящих подключений.",
            .es: "Si no usas una app de la lista, ciérrala o elimínala. Para bloquearla, activa el firewall y elige Bloquear conexiones entrantes para ella en Opciones."],
        "In the browser, open the extensions page (chrome://extensions in Chrome, Settings › Extensions in Safari) and remove the ones you don't use. For those you keep, limit site access to On click where possible.": [
            .pl: "W przeglądarce otwórz stronę rozszerzeń (chrome://extensions w Chrome, Ustawienia › Rozszerzenia w Safari) i usuń te, których nie używasz. W pozostałych ogranicz dostęp do stron do Po kliknięciu, jeśli się da.",
            .de: "Öffne im Browser die Erweiterungsseite (chrome://extensions in Chrome, Einstellungen › Erweiterungen in Safari) und entferne, was du nicht nutzt. Beschränke bei den übrigen den Websitezugriff wenn möglich auf Bei Klick.",
            .ru: "Откройте в браузере страницу расширений (chrome://extensions в Chrome, «Настройки» › «Расширения» в Safari) и удалите ненужные. Оставшимся по возможности ограничьте доступ к сайтам режимом «По клику».",
            .es: "En el navegador, abre la página de extensiones (chrome://extensions en Chrome, Ajustes › Extensiones en Safari) y quita las que no uses. En las demás, limita el acceso a sitios a Al hacer clic cuando sea posible."],
        "In Terminal, run ssh-keygen -p -f ~/.ssh/KEYNAME for each key and set a passphrase. Add it to the keychain with ssh-add --apple-use-keychain so you don't have to type it.": [
            .pl: "W Terminalu wpisz ssh-keygen -p -f ~/.ssh/NAZWA_KLUCZA dla każdego klucza i ustaw hasło. Dodaj je do pęku kluczy poleceniem ssh-add --apple-use-keychain, żeby nie wpisywać go za każdym razem.",
            .de: "Führe im Terminal für jeden Schlüssel ssh-keygen -p -f ~/.ssh/SCHLÜSSELNAME aus und setze eine Passphrase. Lege sie mit ssh-add --apple-use-keychain im Schlüsselbund ab, damit du sie nicht tippen musst.",
            .ru: "В Терминале выполните ssh-keygen -p -f ~/.ssh/ИМЯ_КЛЮЧА для каждого ключа и задайте пароль. Добавьте его в связку ключей командой ssh-add --apple-use-keychain, чтобы не вводить каждый раз.",
            .es: "En Terminal, ejecuta ssh-keygen -p -f ~/.ssh/NOMBRE_CLAVE para cada clave y pon una frase de contraseña. Añádela al llavero con ssh-add --apple-use-keychain para no tener que escribirla."],
        "Revoke or rotate every token that was saved, then remove it: for shell history, edit the file or run history -c and open a new window. Keep tokens in the keychain or a password manager instead.": [
            .pl: "Unieważnij lub wymień każdy zapisany token, a potem go usuń: w historii terminala edytuj plik albo wpisz history -c i otwórz nowe okno. Trzymaj tokeny w pęku kluczy lub menedżerze haseł.",
            .de: "Widerrufe oder ersetze jedes gespeicherte Token und entferne es dann: beim Shell-Verlauf die Datei bearbeiten oder history -c ausführen und ein neues Fenster öffnen. Bewahre Tokens im Schlüsselbund oder einem Passwortmanager auf.",
            .ru: "Отзовите или замените каждый сохранённый токен, затем удалите его: в истории терминала отредактируйте файл или выполните history -c и откройте новое окно. Храните токены в связке ключей или менеджере паролей.",
            .es: "Revoca o cambia cada token guardado y luego bórralo: en el historial de terminal, edita el archivo o ejecuta history -c y abre una ventana nueva. Guarda los tokens en el llavero o en un gestor de contraseñas."],
        "Add .env to the project's .gitignore. If the file was already committed, rotate the keys in it, because they stay in the Git history.": [
            .pl: "Dodaj .env do pliku .gitignore projektu. Jeśli plik był już w commicie, wymień zawarte w nim klucze, bo zostają w historii Git.",
            .de: "Füge .env zur .gitignore des Projekts hinzu. Wurde die Datei schon committet, ersetze die Schlüssel darin, denn sie bleiben im Git-Verlauf.",
            .ru: "Добавьте .env в .gitignore проекта. Если файл уже попал в коммит, замените ключи из него: они остаются в истории Git.",
            .es: "Añade .env al .gitignore del proyecto. Si el archivo ya se subió en un commit, cambia sus claves, porque siguen en el historial de Git."],
        "Open Keychain Access, find the certificate under System or login › Certificates and delete it, unless you added it yourself for development.": [
            .pl: "Otwórz Pęk kluczy, znajdź certyfikat w System lub login › Certyfikaty i usuń go, chyba że dodałeś go sam do programowania.",
            .de: "Öffne die Schlüsselbundverwaltung, suche das Zertifikat unter System oder Anmeldung › Zertifikate und lösche es, außer du hast es selbst für die Entwicklung hinzugefügt.",
            .ru: "Откройте «Связку ключей», найдите сертификат в «Система» или «Вход» › «Сертификаты» и удалите его, если не добавляли сами для разработки.",
            .es: "Abre Acceso a Llaveros, busca el certificado en Sistema o Inicio de sesión › Certificados y elimínalo, salvo que lo añadieras tú para desarrollo."],
        "Open Network, choose your connection, click Details › Proxies and turn off proxies you didn't set up. Then check Login Items for apps you don't recognize.": [
            .pl: "Otwórz Sieć, wybierz połączenie, kliknij Szczegóły › Proxy i wyłącz proxy, których nie ustawiałeś. Potem sprawdź Rzeczy otwierane przy logowaniu pod kątem nieznanych aplikacji.",
            .de: "Öffne Netzwerk, wähle deine Verbindung, klicke auf Details › Proxys und deaktiviere Proxys, die du nicht eingerichtet hast. Prüfe danach die Anmeldeobjekte auf unbekannte Apps.",
            .ru: "Откройте «Сеть», выберите подключение, нажмите «Подробнее» › «Прокси» и выключите прокси, которые вы не настраивали. Затем проверьте «Объекты входа» на незнакомые приложения.",
            .es: "Abre Red, elige tu conexión, haz clic en Detalles › Proxies y desactiva los proxies que no configuraste. Después revisa los Ítems de inicio por si hay apps que no reconoces."],
        "Open Network, choose your connection, click Details › DNS and remove servers you don't recognize. Your network then provides DNS again.": [
            .pl: "Otwórz Sieć, wybierz połączenie, kliknij Szczegóły › DNS i usuń serwery, których nie znasz. Wtedy DNS znów będzie dostarczać Twoja sieć.",
            .de: "Öffne Netzwerk, wähle deine Verbindung, klicke auf Details › DNS und entferne Server, die du nicht kennst. Dann liefert wieder dein Netzwerk das DNS.",
            .ru: "Откройте «Сеть», выберите подключение, нажмите «Подробнее» › DNS и удалите незнакомые серверы. Тогда DNS снова будет предоставлять ваша сеть.",
            .es: "Abre Red, elige tu conexión, haz clic en Detalles › DNS y quita los servidores que no reconozcas. Tu red volverá a dar el DNS."],
        "Disconnect from the open network, or use a VPN on it. In Wi-Fi settings, forget open networks you don't need so your Mac doesn't join them on its own.": [
            .pl: "Odłącz się od otwartej sieci albo używaj w niej VPN. W ustawieniach Wi-Fi zapomnij niepotrzebne otwarte sieci, żeby Mac nie łączył się z nimi sam.",
            .de: "Trenne dich vom offenen Netzwerk oder nutze dort ein VPN. Ignoriere in den WLAN-Einstellungen offene Netzwerke, die du nicht brauchst, damit dein Mac sich nicht selbst verbindet.",
            .ru: "Отключитесь от открытой сети или используйте в ней VPN. В настройках Wi-Fi забудьте ненужные открытые сети, чтобы Mac не подключался к ним сам.",
            .es: "Desconéctate de la red abierta o usa una VPN en ella. En los ajustes de Wi-Fi, olvida las redes abiertas que no necesites para que tu Mac no se conecte solo."],
        "Open General › About and change the name to something without your name, for example Mac mini. Then also change Local hostname in General › Sharing.": [
            .pl: "Otwórz Ogólne › To urządzenie i zmień nazwę na taką bez Twojego imienia, np. Mac mini. Potem zmień też Lokalną nazwę hosta w Ogólne › Udostępnianie.",
            .de: "Öffne Allgemein › Info und ändere den Namen in etwas ohne deinen Namen, etwa Mac mini. Ändere danach auch den Lokalen Hostnamen unter Allgemein › Teilen.",
            .ru: "Откройте «Основные» › «Об этом Mac» и смените имя на такое, где нет вашего имени, например Mac mini. Затем смените и «Локальное имя хоста» в «Основные» › «Общий доступ».",
            .es: "Abre General › Información y cambia el nombre por uno sin tu nombre, por ejemplo Mac mini. Después cambia también el Nombre de host local en General › Compartir."],
        "Open General › Time Machine, remove the backup disk, add it again and select Encrypt Backup. The disk is encrypted once the next backup finishes.": [
            .pl: "Otwórz Ogólne › Time Machine, usuń dysk kopii, dodaj go ponownie i zaznacz Szyfruj kopię. Dysk zostanie zaszyfrowany po zakończeniu następnej kopii.",
            .de: "Öffne Allgemein › Time Machine, entferne das Backup-Laufwerk, füge es wieder hinzu und wähle Backup verschlüsseln. Das Laufwerk ist nach dem nächsten Backup verschlüsselt.",
            .ru: "Откройте «Основные» › Time Machine, удалите диск резервных копий, добавьте его снова и выберите «Шифровать копию». Диск будет зашифрован после следующей копии.",
            .es: "Abre General › Time Machine, quita el disco de copia, añádelo de nuevo y selecciona Encriptar copia. El disco queda cifrado cuando termine la siguiente copia."],
        "Right-click a program you don't recognize, choose Show in Finder and look it up before deleting anything. To stop one, turn it off in General › Login Items & Extensions.": [
            .pl: "Kliknij prawym przyciskiem nieznany program, wybierz Pokaż w Finderze i sprawdź go, zanim cokolwiek usuniesz. Aby go zatrzymać, wyłącz go w Ogólne › Rzeczy otwierane przy logowaniu.",
            .de: "Wähle bei einem unbekannten Programm Im Finder zeigen und recherchiere es, bevor du etwas löschst. Um eines zu stoppen, schalte es unter Allgemein › Anmeldeobjekte & Erweiterungen aus.",
            .ru: "Для незнакомой программы выберите «Показать в Finder» и узнайте о ней, прежде чем что-то удалять. Чтобы её остановить, выключите её в «Основные» › «Объекты входа и расширения».",
            .es: "En un programa que no reconozcas, elige Mostrar en el Finder e infórmate antes de borrar nada. Para pararlo, desactívalo en General › Ítems de inicio y extensiones."],
    ]

    static let plurals13: [String: [Language: [String]]] = [
        "%d keys can sign in to this Mac over SSH without a password. Make sure you know whose they are.": [
            .pl: ["%d klucz może logować się do tego Maca przez SSH bez hasła. Upewnij się, że wiesz, czyj jest.",
                  "%d klucze mogą logować się do tego Maca przez SSH bez hasła. Upewnij się, że wiesz, czyje są.",
                  "%d kluczy może logować się do tego Maca przez SSH bez hasła. Upewnij się, że wiesz, czyje są."],
            .de: ["%d Schlüssel kann sich ohne Passwort per SSH an diesem Mac anmelden. Stelle sicher, dass du weißt, wem er gehört.",
                  "%d Schlüssel können sich ohne Passwort per SSH an diesem Mac anmelden. Stelle sicher, dass du weißt, wem sie gehören."],
            .ru: ["%d ключ может входить на этот Mac по SSH без пароля. Убедитесь, что знаете, чей он.",
                  "%d ключа могут входить на этот Mac по SSH без пароля. Убедитесь, что знаете, чьи они.",
                  "%d ключей могут входить на этот Mac по SSH без пароля. Убедитесь, что знаете, чьи они."],
            .es: ["%d clave puede iniciar sesión en este Mac por SSH sin contraseña. Asegúrate de saber de quién es.",
                  "%d claves pueden iniciar sesión en este Mac por SSH sin contraseña. Asegúrate de saber de quién son."]],
        "%d keys could sign in over SSH. Remote Login is off, so they can't right now.": [
            .pl: ["%d klucz mógłby logować się przez SSH. Zdalne logowanie jest wyłączone, więc teraz nie może.",
                  "%d klucze mogłyby logować się przez SSH. Zdalne logowanie jest wyłączone, więc teraz nie mogą.",
                  "%d kluczy mogłoby logować się przez SSH. Zdalne logowanie jest wyłączone, więc teraz nie mogą."],
            .de: ["%d Schlüssel könnte sich per SSH anmelden. Entfernte Anmeldung ist aus, also gerade nicht.",
                  "%d Schlüssel könnten sich per SSH anmelden. Entfernte Anmeldung ist aus, also gerade nicht."],
            .ru: ["%d ключ мог бы входить по SSH. Удалённый вход выключен, поэтому сейчас не может.",
                  "%d ключа могли бы входить по SSH. Удалённый вход выключен, поэтому сейчас не могут.",
                  "%d ключей могли бы входить по SSH. Удалённый вход выключен, поэтому сейчас не могут."],
            .es: ["%d clave podría iniciar sesión por SSH. La sesión remota está desactivada, así que ahora no puede.",
                  "%d claves podrían iniciar sesión por SSH. La sesión remota está desactivada, así que ahora no pueden."]],
    ]
}
