import SwiftUI
import Combine

/// مدیریت زبان اپ با ذخیره در UserDefaults و تغییر لحظه‌ای بدون ری‌استارت
@MainActor
final class LocaleViewModel: ObservableObject {
    static let shared = LocaleViewModel()

    private let defaults = UserDefaults.standard
    private let languageKey = "selected_app_language"

    @Published var language: AppLanguage {
        didSet {
            defaults.set(language.rawValue, forKey: languageKey)
        }
    }

    var locale: Locale { language.locale }
    var layoutDirection: LayoutDirection { language.layoutDirection }

    private init() {
        if let saved = defaults.string(forKey: languageKey),
           let lang = AppLanguage(rawValue: saved) {
            self.language = lang
        } else {
            let code = Locale.current.language.languageCode?.identifier
            self.language = (code == "fa") ? .persian : .english
        }
    }

    func switchLanguage(to language: AppLanguage) {
        self.language = language
    }
}
