// DogLikeTests/DogLikeTests.swift
// swift testing grundsetup smoketests
//
// Created by Arjang Khademi on 19.04.2026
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
import Testing
@testable import DogLike

// MARK: ╔═══[ TASK 1.1 | #507 – SwiftTesting Einrichtung ]═══╗
// MARK: ║        smoketest für swift testing target          ║
// MARK: ╚════════════════════════════════════════════════════╝

@Suite("DogLike smoketests")
struct DogLikeTests {
    @Test("swift testing aktiv")
    func swiftTestingActive() {
        #expect(true)
    }

    // MARK: ╔═══[ TASK 1.2 | #508 – Mein erster Test ]═════╗
    // MARK: ║      greeting begruessung wird geprueft      ║
    // MARK: ╚══════════════════════════════════════════════╝

    private struct MockDogRepository: DogRepositoryProtocol {
        func fetchRandomDogImage() async throws -> URL {

            // stabiler dummy wert fuer tests, damit init task im viewmodel sauber laeuft
            return URL(string: "https://images.dog.ceo/breeds/hound-afghan/n02088094_1003.jpg")!
        }
    }

    @MainActor
    @Test("greeting liefert korrekte begruessung")
    func greetingReturnsExpectedWelcomeText() {

        // viewmodel mit mock repo bauen, damit hier kein netzwerk call startet
        let viewModel = DogViewModel(repository: MockDogRepository())

        // test input wie im ticket beispiel
        let result = viewModel.greeting(name: "Angelica")


        // wichtig: exakter satz inkl komma und ausrufezeichen
        #expect(result == "Welcome to DogLike, Angelica!")
    }

    // MARK: ╔═══[ TASK 1.3 | #509 – Weitere Tests erstellen ]══════╗
    // MARK: ║      extractBreedName wird einwandfrei getestet      ║
    // MARK: ╚══════════════════════════════════════════════════════╝

    @MainActor
    @Test("extractBreedName liefert pembroke bei gueltiger url")
    func extractBreedNameReturnsBreedForValidURL() {

        // gleiche testbasis wie in den anderen faellen
        let viewModel = DogViewModel(repository: MockDogRepository())

        // normalfall: breed steht direkt hinter "breeds/" und vor dem naechsten "/"
        let result = viewModel.extractBreedName(
            from: "https://images.dog.ceo/breeds/pembroke/n02113023_2330.jpg"
        )


        // soll exakt nur rassenname liefern, ohne rest der url
        #expect(result == "pembroke")
    }

    @MainActor
    @Test("extractBreedName liefert nil bei url ohne breeds segment")
    func extractBreedNameReturnsNilWhenBreedsSegmentMissing() {

        // gleiche testbasis wie in den anderen faellen
        let viewModel = DogViewModel(repository: MockDogRepository())

        // guard-zweig: ohne "breeds/" darf keine rasse extrahiert werden
        let result = viewModel.extractBreedName(
            from: "https://images.dog.ceo/random/n02113023_2330.jpg"
        )


        // erwartet absichtlich nil statt fallback text
        #expect(result == nil)
    }

    @MainActor
    @Test("extractBreedName liefert nil bei leerer rasse")
    func extractBreedNameReturnsNilWhenBreedIsEmpty() {

        // gleiche testbasis wie in den anderen faellen
        let viewModel = DogViewModel(repository: MockDogRepository())

        // edge case: "breeds//" => leerer breed string, soll bewusst nil geben
        let result = viewModel.extractBreedName(
            from: "https://images.dog.ceo/breeds//n02113023_2330.jpg"
        )


        // sichert den isEmpty check in extractBreedName ab
        #expect(result == nil)
    }
}
