import SwiftUI
import Combine

/// مدیریت زبان اپ با ذخیره در UserDefaults و يتغییر لحظه‌ای بدون ری‌استارت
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
            // زبان پیش‌فرض: فارسی اگر لوکال دستگاه فارسی است، ورنه انگلیسی
            self.language = Locale.current.language.languageCode?.identifier == "fa" ? .persian : .english
        }
    }

    func switch(to language: AppLanguage) {
        self.language = language
    }
}
