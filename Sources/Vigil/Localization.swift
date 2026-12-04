import Foundation

/// Languages Vigil speaks. English text is the key; translations live in `Translations`.
enum Language: String, CaseIterable, Identifiable {
    case en, pl, de, ru, es

    var id: String { rawValue }

    /// Each language's name in itself, as language pickers show it.
    var name: String {
        switch self {
        case .en: "English"
        case .pl: "Polski"
        case .de: "Deutsch"
        case .ru: "Русский"
        case .es: "Español"
        }
    }

    var locale: Locale { Locale(identifier: rawValue) }

    static let key = "language"

    /// The language picked in Vigil, or else the first system language Vigil knows.
    static var current: Language {
        if let saved = UserDefaults.standard.string(forKey: key).flatMap(Language.init) { return saved }
        return Locale.preferredLanguages.lazy.compactMap { Language(rawValue: String($0.prefix(2))) }.first ?? .en
    }

    /// Index into a plural entry: English, German and Spanish have one/other; Polish and Russian one/few/many.
    func pluralForm(_ n: Int) -> Int {
        switch self {
        case .en, .de, .es:
            return n == 1 ? 0 : 1
        case .pl:
            if n == 1 { return 0 }
            return (2...4).contains(n % 10) && !(12...14).contains(n % 100) ? 1 : 2
        case .ru:
            if n % 10 == 1 && n % 100 != 11 { return 0 }
            return (2...4).contains(n % 10) && !(12...14).contains(n % 100) ? 1 : 2
        }
    }
}

/// Translates English text. Arguments fill `%@` and `%d` placeholders, as in `String(format:)`.
func L(_ english: String, _ arguments: CVarArg...) -> String {
    let language = Language.current
    let format = language == .en ? english : (Translations.text[english] ?? Translations.text13[english] ?? Translations.text14[english])?[language] ?? english
    return arguments.isEmpty ? format : String(format: format, locale: language.locale, arguments: arguments)
}

/// Translates text that depends on a count. `english` is the plural ("%d apps"), the key into `Translations.plurals`;
/// `one` is the English singular. The count is the first argument; more can follow.
func L(count: Int, _ one: String, _ english: String, _ arguments: CVarArg...) -> String {
    let language = Language.current
    let forms = language == .en ? [one, english] : (Translations.plurals[english] ?? Translations.plurals13[english] ?? Translations.plurals14[english])?[language] ?? [one, english]
    let format = forms[min(language.pluralForm(count), forms.count - 1)]
    return String(format: format, locale: language.locale, arguments: [count] + arguments)
}
