//
//  NotificationManager.swift
//  VedadTeamApp
//
//  Push-notification scaffolding for iOS.
//
//  NOTE: Apple Push Notification service (APNs) cannot be delivered with an
//  unsigned IPA / Esign workflow. Real push delivery requires:
//    1. Apple Developer Program membership (paid)
//    2. APNs Auth Key (.p8) configured in the Apple Developer portal
//    3. An App Store / Ad Hoc provisioning profile (not unsigned)
//    4. Backend endpoint POST /api/users/device-token to store device tokens
//  Until then, this file registers permission + device token locally so the
//  feature is ready to wire up as soon as APNs is available.
//

import Foundation
import UIKit
import UserNotifications

final class NotificationManager: NSObject, UNUserNotificationCenterDelegate {
    static let shared = NotificationManager()
    private override init() {}

    private let deviceTokenKey = "vedad_push_device_token"

    /// Device token received from APNs (nil until registration succeeds).
    var deviceToken: String? {
        UserDefaults.standard.string(forKey: deviceTokenKey)
    }

    /// Request permission and register for remote notifications.
    func requestAuthorization() async -> Bool {
        return await withCheckedContinuation { continuation in
            UNUserNotificationCenter.current().requestAuthorization(
                options: [.alert, .sound, .badge]
            ) { granted, error in
                if let error {
                    print("Push authorization error: \(error.localizedDescription)")
                }
                if granted {
                    DispatchQueue.main.async {
                        UIApplication.shared.registerForRemoteNotifications()
                    }
                }
                continuation.resume(returning: granted)
            }
        }
    }

    /// Call from UIApplicationDelegate didRegisterForRemoteNotificationsWithDeviceToken.
    func didRegister(_ deviceToken: Data) {
        let token = deviceToken.map { String(format: "%02.2hhx", $0) }.joined()
        UserDefaults.standard.set(token, forKey: deviceTokenKey)
        print("APNs device token registered: \(token)")
        // Wire up: await networkService.request(UserEndpoint.registerDeviceToken(token))
        // once the backend exposes a device-token endpoint.
    }

    // MARK: - UNUserNotificationCenterDelegate

    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                willPresent notification: UNNotification,
                                withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        completionHandler([.banner, .sound, .badge])
    }

    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                didReceive response: UNNotificationResponse,
                                withCompletionHandler completionHandler: @escaping () -> Void) {
        completionHandler()
    }
}
