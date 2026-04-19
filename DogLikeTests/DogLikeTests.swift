// DogLikeTests/DogLikeTests.swift
// swift testing grundsetup rauchtests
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
            return URL(string: "https://images.dog.ceo/breeds/hound-afghan/n02088094_1003.jpg")!
        }
    }

    @MainActor
    @Test("greeting liefert korrekte begruessung")
    func greetingReturnsExpectedWelcomeText() {
        let viewModel = DogViewModel(repository: MockDogRepository())
        let result = viewModel.greeting(name: "Angelica")

        #expect(result == "Welcome to DogLike, Angelica!")
    }
}
