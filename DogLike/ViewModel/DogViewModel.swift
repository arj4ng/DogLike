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

        // nach aktion direkt nächsten hund laden
        Task {
            await fetchRandomDogImage()
        }
    }
    
    func dislikeAction() {

        // lokaler counter sofort erhöhen für direkte rückmeldung
        dislikeCount += 1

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
}
