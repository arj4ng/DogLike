// DogLike/ViewModel/DogViewModel.swift
// viewmodel logic für hund daten, likes und berechtigungen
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

import Foundation
import UserNotifications

@MainActor
class DogViewModel: ObservableObject {

    // bild url für aktuelle hund karte in der ui
    @Published var dogImageURL: URL?
    
    // simple zähler für like und dislike buttons
    @Published var likeCount = 0
    @Published var dislikeCount = 0
    
    // rassenname aus bild url für text anzeige
    @Published var breedName = ""

    // fehlertext für zukünftige ui fehlermeldung
    @Published var errorMessage: String?

    // MARK: ╔═══[ TASK 2.1 | #514 – Berechtigungen anfragen ]════════╗
    // MARK: ║      schlüssel für erste benachrichtigungsabfrage      ║
    // MARK: ╚════════════════════════════════════════════════════════╝
    
    private let notificationPermissionRequestedKey = "notificationPermissionRequested"

    // repository über protokoll, damit tests mock nutzen können
    private var repository: DogRepositoryProtocol
    
    init(repository: DogRepositoryProtocol = DogRepository()) {

        // dependency injection: live repo oder mock repo
        self.repository = repository

        // MARK: ╔═══[ TASK 2.1 | #514 – Berechtigungen anfragen ]════╗
        // MARK: ║       beim ersten start berechtigung anfragen      ║
        // MARK: ╚════════════════════════════════════════════════════╝
        
        Task {

            // erst benachrichtigungsrecht klären, dann daten laden
            await requestNotificationPermissionIfNeeded()

            // tägliche erinnerung vorbereiten, falls rechte vorhanden sind
            await scheduleDailyReminderNotificationIfAllowed()

            // erster hund direkt beim app start
            await fetchRandomDogImage()
        }
    }
    
    func fetchRandomDogImage() async {

        // api call + state update in einem flow
        do {

            // lädt zufällige bild url vom backend service
            let url = try await repository.fetchRandomDogImage()

            // extrahiert rasse aus url pfad, fallback falls parsing fehlschlägt
            if let breedName = extractBreedName(from: url.absoluteString) {
                self.breedName = breedName
            } else {
                self.breedName = "No Breed found"
            }

            // ui bekommt neue url und rendert nächstes bild
            self.dogImageURL = url
        } catch {

            // fehler bleibt im state, damit ui ihn später anzeigen kann
            self.errorMessage = "Error while loading: \(error)"
        }
    }
    
    func likeAction() {

        // lokaler counter sofort erhöhen für direkte rückmeldung
        likeCount += 1

        // MARK: ╔═══[ TASK 2.3 | #516 – Milestone Benachrichtigung ]══════╗
        // MARK: ║      bei jedem 10er schritt milestone push senden       ║
        // MARK: ╚═════════════════════════════════════════════════════════╝
        
        // milestone check für like zähler
        Task {
            await sendMilestoneNotificationIfNeeded(for: likeCount, type: "Likes")
        }

        // nach aktion direkt nächsten hund laden
        Task {
            await fetchRandomDogImage()
        }
    }
    
    func dislikeAction() {

        // lokaler counter sofort erhöhen für direkte rückmeldung
        dislikeCount += 1

        // MARK: ╔═══[ TASK 2.3 | #516 – Milestone Benachrichtigung ]══════╗
        // MARK: ║      bei jedem 10er schritt milestone push senden       ║
        // MARK: ╚═════════════════════════════════════════════════════════╝
        
        // milestone check für dislike zähler
        Task {
            await sendMilestoneNotificationIfNeeded(for: dislikeCount, type: "Dislikes")
        }

        // nach aktion direkt nächsten hund laden
        Task {
            await fetchRandomDogImage()
        }
    }
    
    func extractBreedName(from urlString: String) -> String? {

        // marker im url pfad, direkt vor dem rassen namen
        let searchKeyword = "breeds/"

        // ohne marker keine verlässliche extraktion möglich
        guard let range = urlString.range(of: searchKeyword) else {
            return nil
        }
        
        // nimmt substring ab ende von "breeds/"
        let substringFromBreed = urlString[range.upperBound...]

        // sammelt zeichen bis zum nächsten slash
        var breed = ""
        for char in substringFromBreed {
            if char == "/" {
                break
            }
            breed.append(char)
        }
        
        // leerer string gilt als ungültige rasse
        return breed.isEmpty ? nil : breed
    }
    
    func greeting(name: String) -> String {

        // kleine helper funktion für task tests
        return "Welcome to DogLike, \(name)!"
    }

    // MARK: ╔═══[ TASK 2.1 | #514 – Berechtigungen anfragen ]══════════╗
    // MARK: ║   fragt benachrichtigungsrecht nur einmalig beim start   ║
    // MARK: ╚══════════════════════════════════════════════════════════╝
    
    private func requestNotificationPermissionIfNeeded() async {

        // persistenter speicher für einmalige first start logik
        let defaults = UserDefaults.standard

        // wenn schon gefragt wurde, keine weitere system abfrage
        guard defaults.bool(forKey: notificationPermissionRequestedKey) == false else {
            return
        }

        do {

            // system dialog für push rechte mit standard optionen
            _ = try await UNUserNotificationCenter.current().requestAuthorization(
                options: [.alert, .badge, .sound]
            )

            // egal ob erlaubt oder abgelehnt: abfrage gilt als erfolgt
            defaults.set(true, forKey: notificationPermissionRequestedKey)
        } catch {

            // auch bei fehler nicht erneut nerven, einmalig bleibt einmalig
            defaults.set(true, forKey: notificationPermissionRequestedKey)
        }
    }

    // MARK: ╔═══[ TASK 2.2 | #515 – Tägliche Benachrichtigung ]══════╗
    // MARK: ║      plant tägliche erinnerung um feste uhrzeit        ║
    // MARK: ╚════════════════════════════════════════════════════════╝
    
    private func scheduleDailyReminderNotificationIfAllowed() async {

        // aktuelle system einstellung lesen, um nur bei erlaubnis zu planen
        let settings = await UNUserNotificationCenter.current().notificationSettings()

        // ohne erlaubnis keine erinnerung anlegen
        guard settings.authorizationStatus == .authorized || settings.authorizationStatus == .provisional else {
            return
        }

        let center = UNUserNotificationCenter.current()

        // stabile id, damit wir genau diese tägliche erinnerung ersetzen können
        let dailyNotificationIdentifier = "dailyDogLikeReminder"

        // alte version entfernen, damit keine doppelten triggers entstehen
        center.removePendingNotificationRequests(withIdentifiers: [dailyNotificationIdentifier])

        // inhalt der push nachricht
        let content = UNMutableNotificationContent()
        content.title = "DogLike"
        content.body = "Zeit für neue Hunde! Schau heute wieder vorbei."
        content.sound = .default

        // MARK: ╔═══[ TASK 2.4 | #517 – Auf Antwort des Users reagieren ]══════╗
        // MARK: ║      tägliche erinnerung mit action category verbinden       ║
        // MARK: ╚══════════════════════════════════════════════════════════════╝
        
        // damit system beim langen drücken die zwei actions anzeigt
        // category id muss exakt mit AppDelegate category identifier matchen
        content.categoryIdentifier = AppDelegate.dailyReminderCategoryIdentifier

        // feste zeit: jeden tag um 10:00 uhr
        var dateComponents = DateComponents()
        dateComponents.hour = 10
        dateComponents.minute = 0

        // wiederholender kalender trigger für tägliche auslieferung
        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
        let request = UNNotificationRequest(
            identifier: dailyNotificationIdentifier,
            content: content,
            trigger: trigger
        )

        do {
            // an system übergeben
            try await center.add(request)
        } catch {
            // aktuell keine ui aktion nötig, fehler bleibt hier still
        }
    }

    // MARK: ╔═══[ TASK 2.3 | #516 – Milestone Benachrichtigung ]══════════╗
    // MARK: ║      sendet lokale push bei 10 20 30 ... likes/dislikes     ║
    // MARK: ╚═════════════════════════════════════════════════════════════╝
    
    private func sendMilestoneNotificationIfNeeded(for count: Int, type: String) async {

        // nur volle 10er schritte sollen belohnt werden
        guard count > 0, count.isMultiple(of: 10) else {
            return
        }

        // status check: nur planen wenn push rechte vorhanden sind
        let settings = await UNUserNotificationCenter.current().notificationSettings()
        guard settings.authorizationStatus == .authorized || settings.authorizationStatus == .provisional else {
            return
        }

        let center = UNUserNotificationCenter.current()

        // eindeutige id pro milestone und typ
        let identifier = "milestone_\(type.lowercased())_\(count)"

        // text für milestone belohnung
        let content = UNMutableNotificationContent()
        content.title = "Milestone erreicht"
        content.body = "Stark! Du hast \(count) Hunde \(type.lowercased())."
        content.sound = .default

        // kurze verzögerung, damit system notification sauber anzeigt
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
        let request = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)

        do {
            // request in queue legen
            try await center.add(request)
        } catch {
            // kein ui handling nötig, app flow soll weiterlaufen
        }
    }
}
