// DogLike/AppDelegate.swift
// app delegate für notification banner im foreground
//
// Created by Arjang Khademi on 20.04.2026
/*
  ╔════════════════════════════════════════════════════════╗
  ║  █████╗ ██████╗      ██╗ ██╗  ██╗ ███╗   ██╗  ██████╗  ║
  ║ ██╔══██╗██╔══██╗     ██║ ██║  ██║ ████╗  ██║ ██╔════╝  ║
  ║ ███████║██████╔╝     ██║ ███████║ ██╔██╗ ██║ ██║  ███╗ ║
  ║ ██╔══██║██╔══██╗██   ██║ ╚════██║ ██║╚██╗██║ ██║   ██║ ║
  ║ ██║  ██║██║  ██║╚█████╔╝      ██║ ██║ ╚████║ ╚██████╔╝ ║
  ║ ╚═╝  ╚═╝╚═╝  ╚═╝ ╚════╝       ╚═╝ ╚═╝  ╚═══╝  ╚═════╝  ║
  ╚═════════════════════════════════════════ [ DEV TAG ] ══╝
*/

import UIKit
import UserNotifications

// MARK: ╔═══[ TASK 2.3 | #516 – Milestone Benachrichtigung ]══════╗
// MARK: ║   zeigt lokale benachrichtigungen auch im foreground    ║
// MARK: ╚═════════════════════════════════════════════════════════╝

extension Notification.Name {

    // MARK: ╔═══[ TASK 2.4 | #517 – Auf Antwort des Users reagieren ]═══╗
    // MARK: ║      event für in app willkommen zurück meldung           ║
    // MARK: ╚═══════════════════════════════════════════════════════════╝
    
    static let didTapDailyReminderOpenAction = Notification.Name("didTapDailyReminderOpenAction")
}

class AppDelegate: NSObject, UIApplicationDelegate, UNUserNotificationCenterDelegate {

    // MARK: ╔═══[ TASK 2.4 | #517 – Auf Antwort des Users reagieren ]════╗
    // MARK: ║        ids für category und notification actions           ║
    // MARK: ╚════════════════════════════════════════════════════════════╝
    
    static let dailyReminderCategoryIdentifier = "dailyReminderCategory"
    private let openAppActionIdentifier = "openDogLikeAction"
    private let dismissActionIdentifier = "dismissDogLikeAction"

    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil
    ) -> Bool {

        // system center einmal holen, dann delegate + categories zentral setzen
        // delegate setzen, damit foreground banner möglich wird
        let center = UNUserNotificationCenter.current()
        center.delegate = self

        // MARK: ╔═══[ TASK 2.4 | #517 – Auf Antwort des Users reagieren ]═════╗
        // MARK: ║      category mit zwei actions für tägliche erinnerung      ║
        // MARK: ╚═════════════════════════════════════════════════════════════╝
        
        // action 1: app öffnen und in foreground holen
        let openAppAction = UNNotificationAction(
            identifier: openAppActionIdentifier,
            title: "Jetzt öffnen",
            options: [.foreground]
        )

        // action 2: benachrichtigung ohne folgeaktion schließen
        let dismissAction = UNNotificationAction(
            identifier: dismissActionIdentifier,
            title: "Schließen",
            options: []
        )

        // category für tägliche reminder notification registrieren
        let dailyReminderCategory = UNNotificationCategory(
            identifier: Self.dailyReminderCategoryIdentifier,
            actions: [openAppAction, dismissAction],
            intentIdentifiers: [],
            options: []
        )

        // category beim notification center registrieren
        center.setNotificationCategories([dailyReminderCategory])

        // launch flow normal fortsetzen
        return true
    }

    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification
    ) async -> UNNotificationPresentationOptions {

        // bei aktiver app trotzdem sichtbar machen
        // banner auch bei geöffneter app anzeigen
        return [.banner, .sound]
    }

    // MARK: ╔═══[ TASK 2.4 | #517 – Auf Antwort des Users reagieren ]═════╗
    // MARK: ║      reagiert auf action klicks aus täglicher erinnerung    ║
    // MARK: ╚═════════════════════════════════════════════════════════════╝
    
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse
    ) async {

        // nur auf custom "öffnen" reagieren, alle anderen actions ignorieren
        // nur action "jetzt öffnen" soll willkommen zurück in app triggern
        guard response.actionIdentifier == openAppActionIdentifier else {
            return
        }

        // event ist bewusst leichtgewichtig statt direkter ui kopplung
        // event an ui senden, damit content view meldung anzeigen kann
        NotificationCenter.default.post(name: .didTapDailyReminderOpenAction, object: nil)
    }
}
