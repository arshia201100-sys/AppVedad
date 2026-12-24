//
//  AppStorage.swift
//  VedadTeamApp
//
//  Typed UserDefaults wrapper with DynamicProperty support.
//

import SwiftUI

@propertyWrapper
struct AppStorageValue<T>: DynamicProperty {
    @State private var value: T
    private let key: String
    private let defaults: UserDefaults

    init(wrappedValue: T, _ key: String, _ defaults: UserDefaults = .standard) {
        self.key = key
        self.defaults = defaults
        _value = State(initialValue: defaults.object(forKey: key) as? T ?? wrappedValue)
    }

    var wrappedValue: T {
        get { value }
        nonmutating set {
            value = newValue
            defaults.set(newValue, forKey: key)
        }
    }

    var projectedValue: Binding<T> {
        Binding(
            get: { value },
            set: { newValue in
                value = newValue
                defaults.set(newValue, forKey: key)
            }
        )
    }
}
