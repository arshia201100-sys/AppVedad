//
//  LanguagePickerRow.swift
//  VedadTeamApp
//

import SwiftUI

struct LanguagePickerRow: View {
    @ObservedObject var locale: LocaleViewModel

    var body: some View {
        Picker(L10n.chooseLanguage, selection: $locale.language) {
            ForEach(AppLanguage.allCases) { lang in
                Text(lang.displayName).tag(lang)
            }
        }
        .pickerStyle(MenuPickerStyle())
    }
}
