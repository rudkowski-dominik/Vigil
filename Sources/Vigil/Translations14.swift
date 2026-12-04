/// Translations added in 1.4: PDF export, the menu bar shield, what changed since the last check,
/// permissions of removed apps, more config files and the holiday look.
extension Translations {
    static let text14: [String: [Language: String]] = [
        "Since the last check: %@": [.pl: "Od ostatniego sprawdzenia: %@", .de: "Seit der letzten Prüfung: %@", .ru: "С последней проверки: %@", .es: "Desde la última comprobación: %@"],
        "Happy holidays and a safe New Year!": [.pl: "Wesołych Świąt i bezpiecznego Nowego Roku!", .de: "Frohe Feiertage und ein sicheres neues Jahr!", .ru: "С праздниками и безопасного Нового года!", .es: "¡Felices fiestas y un año nuevo seguro!"],
        "Export PDF…": [.pl: "Eksportuj PDF…", .de: "Als PDF exportieren …", .ru: "Экспорт в PDF…", .es: "Exportar PDF…"],
        "Show in the menu bar": [.pl: "Pokazuj w pasku menu", .de: "In der Menüleiste anzeigen", .ru: "Показывать в строке меню", .es: "Mostrar en la barra de menús"],
        "A shield in the menu bar: green when all is well, orange when something needs your attention.": [
            .pl: "Tarcza w pasku menu: zielona, gdy wszystko jest w porządku, pomarańczowa, gdy coś wymaga uwagi.",
            .de: "Ein Schild in der Menüleiste: grün, wenn alles in Ordnung ist, orange, wenn etwas deine Aufmerksamkeit braucht.",
            .ru: "Щит в строке меню: зелёный, когда всё в порядке, оранжевый, когда что-то требует внимания.",
            .es: "Un escudo en la barra de menús: verde cuando todo va bien, naranja cuando algo requiere tu atención."],
        "Holiday look": [.pl: "Świąteczny wygląd", .de: "Festliches Aussehen", .ru: "Праздничное оформление", .es: "Aspecto navideño"],
        "Snow, a Santa hat and holiday colors. Available until January 10.": [
            .pl: "Śnieg, czapka Mikołaja i świąteczne kolory. Dostępne do 10 stycznia.",
            .de: "Schnee, eine Weihnachtsmütze und festliche Farben. Verfügbar bis 10. Januar.",
            .ru: "Снег, шапка Деда Мороза и праздничные цвета. Доступно до 10 января.",
            .es: "Nieve, un gorro de Papá Noel y colores navideños. Disponible hasta el 10 de enero."],
        "Permissions of Removed Apps": [.pl: "Uprawnienia usuniętych aplikacji", .de: "Berechtigungen entfernter Apps", .ru: "Разрешения удалённых приложений", .es: "Permisos de apps eliminadas"],
        "No removed app still holds a permission.": [.pl: "Żadna usunięta aplikacja nie ma już uprawnień.", .de: "Keine entfernte App hat noch eine Berechtigung.", .ru: "Ни у одного удалённого приложения не осталось разрешений.", .es: "Ninguna app eliminada conserva permisos."],
        "Kubernetes token": [.pl: "token Kubernetes", .de: "Kubernetes-Token", .ru: "токен Kubernetes", .es: "token de Kubernetes"],
        "PostgreSQL password": [.pl: "hasło PostgreSQL", .de: "PostgreSQL-Passwort", .ru: "пароль PostgreSQL", .es: "contraseña de PostgreSQL"],
        "Terraform token": [.pl: "token Terraform", .de: "Terraform-Token", .ru: "токен Terraform", .es: "token de Terraform"],
        "Google Cloud key": [.pl: "klucz Google Cloud", .de: "Google-Cloud-Schlüssel", .ru: "ключ Google Cloud", .es: "clave de Google Cloud"],
        "Cargo token": [.pl: "token Cargo", .de: "Cargo-Token", .ru: "токен Cargo", .es: "token de Cargo"],
        "Composer token": [.pl: "token Composer", .de: "Composer-Token", .ru: "токен Composer", .es: "token de Composer"],
        "Maven password": [.pl: "hasło Maven", .de: "Maven-Passwort", .ru: "пароль Maven", .es: "contraseña de Maven"],
        "rclone password": [.pl: "hasło rclone", .de: "rclone-Passwort", .ru: "пароль rclone", .es: "contraseña de rclone"],
        "Open Privacy & Security, open each section named on the list, select the app and click –. If the app isn't listed there, run tccutil reset All followed by its identifier in Terminal.": [
            .pl: "Otwórz Prywatność i ochrona, wejdź w każdą sekcję wymienioną na liście, zaznacz aplikację i kliknij –. Jeśli jej tam nie ma, wpisz w Terminalu tccutil reset All, a po nim jej identyfikator.",
            .de: "Öffne Datenschutz & Sicherheit, öffne jeden auf der Liste genannten Bereich, wähle die App aus und klicke auf –. Wird sie dort nicht angezeigt, führe im Terminal tccutil reset All gefolgt von ihrer Kennung aus.",
            .ru: "Откройте «Конфиденциальность и безопасность», зайдите в каждый раздел из списка, выберите приложение и нажмите «–». Если его там нет, выполните в Терминале tccutil reset All и его идентификатор.",
            .es: "Abre Privacidad y seguridad, entra en cada sección de la lista, selecciona la app y haz clic en –. Si no aparece, ejecuta en Terminal tccutil reset All seguido de su identificador."],
    ]

    static let plurals14: [String: [Language: [String]]] = [
        "%d new warnings": [
            .pl: ["%d nowe ostrzeżenie", "%d nowe ostrzeżenia", "%d nowych ostrzeżeń"],
            .de: ["%d neue Warnung", "%d neue Warnungen"],
            .ru: ["%d новое предупреждение", "%d новых предупреждения", "%d новых предупреждений"],
            .es: ["%d aviso nuevo", "%d avisos nuevos"]],
        "%d fixed": [
            .pl: ["%d naprawione", "%d naprawione", "%d naprawionych"],
            .de: ["%d behoben", "%d behoben"],
            .ru: ["%d исправлено", "%d исправлено", "%d исправлено"],
            .es: ["%d solucionado", "%d solucionados"]],
        "%d removed apps still hold permissions. Remove them, so a new app with the same name can't inherit them.": [
            .pl: ["%d usunięta aplikacja wciąż ma uprawnienia. Usuń je, żeby nowa aplikacja o tej samej nazwie ich nie przejęła.",
                  "%d usunięte aplikacje wciąż mają uprawnienia. Usuń je, żeby nowa aplikacja o tej samej nazwie ich nie przejęła.",
                  "%d usuniętych aplikacji wciąż ma uprawnienia. Usuń je, żeby nowa aplikacja o tej samej nazwie ich nie przejęła."],
            .de: ["%d entfernte App hat noch Berechtigungen. Entferne sie, damit eine neue App mit gleichem Namen sie nicht erbt.",
                  "%d entfernte Apps haben noch Berechtigungen. Entferne sie, damit eine neue App mit gleichem Namen sie nicht erbt."],
            .ru: ["%d удалённое приложение всё ещё имеет разрешения. Удалите их, чтобы новое приложение с тем же именем их не унаследовало.",
                  "%d удалённых приложения всё ещё имеют разрешения. Удалите их, чтобы новое приложение с тем же именем их не унаследовало.",
                  "%d удалённых приложений всё ещё имеют разрешения. Удалите их, чтобы новое приложение с тем же именем их не унаследовало."],
            .es: ["%d app eliminada aún tiene permisos. Quítalos para que una app nueva con el mismo nombre no los herede.",
                  "%d apps eliminadas aún tienen permisos. Quítalos para que una app nueva con el mismo nombre no los herede."]],
    ]
}
