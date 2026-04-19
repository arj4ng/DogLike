// DogLike/View/ContentView.swift
// haupt ui mit hund karte, actions und willkommen zurück meldung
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

import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = DogViewModel()

    // MARK: ╔═══[ TASK 2.4 | #517 – Auf Antwort des Users reagieren ]═══╗
    // MARK: ║      lokale ui meldung nach "jetzt öffnen" action         ║
    // MARK: ╚═══════════════════════════════════════════════════════════╝
    
    @State private var showWelcomeBackMessage = false

    // MARK: ╔═══[ TASK 3.1 | #518 – LikeButton animieren ]═══════╗
    // MARK: ║      status für kurzes tap animationsfeedback      ║
    // MARK: ╚════════════════════════════════════════════════════╝
    
    @State private var isLikeButtonAnimated = false

    // MARK: ╔═══[ TASK 3.2 | #519 – DislikeButton animieren ]═════╗
    // MARK: ║      status für dislike tap feedback animation      ║
    // MARK: ╚═════════════════════════════════════════════════════╝
    
    @State private var isDislikeButtonAnimated = false
    @State private var dislikeButtonXOffset: CGFloat = 0

    // MARK: ╔═══[ TASK 3.3 | #520 – Anzeige animieren ]═══════╗
    // MARK: ║    toggle status für vergrößerte rassenanzeige  ║
    // MARK: ╚═════════════════════════════════════════════════╝
    
    @State private var isBreedLabelExpanded = false
    
    var body: some View {
        VStack {
            
            Spacer()
            
            // rassenname aus viewmodel state
            Text(viewModel.breedName)
                 .font(.largeTitle)
                 .fontWeight(.bold)
                 .foregroundColor(.black)
                 .padding()
                 .background(Color.blue.opacity(0.3))
                 .cornerRadius(10)
                 .scaleEffect(isBreedLabelExpanded ? 1.35 : 1.0)
                 .onTapGesture {

                     // MARK: ╔═══[ TASK 3.3 | #520 – Anzeige animieren ]═══════╗
                     // MARK: ║      tippen toggelt zwischen normal und groß    ║
                     // MARK: ╚═════════════════════════════════════════════════╝
                     
                     // bei erneutem tap zurück auf standardgröße
                     withAnimation(.spring(response: 0.28, dampingFraction: 0.75)) {
                         isBreedLabelExpanded.toggle()
                     }
                 }
            
            Spacer()
            
            // wenn url da ist, hundebild rendern
            if let dogImageURL = viewModel.dogImageURL {
                AsyncImage(url: dogImageURL) { image in
                    image
                        .resizable()
                        .scaledToFit()
                        .frame(maxWidth: .infinity, maxHeight: 400)
                        .cornerRadius(20)
                        .shadow(radius: 10)
                } placeholder: {
                    ProgressView()
                }
                .frame(width: 300, height: 400)
            } else {
                ProgressView()
            }

            Spacer()
            
            HStack {
                Button(action: {

                    // MARK: ╔═══[ TASK 3.2 | #519 – DislikeButton animieren ]═════╗
                    // MARK: ║       dislike tap mit roter shake animation         ║
                    // MARK: ╚═════════════════════════════════════════════════════╝
                    
                    // dislike flow inkl milestone check
                    viewModel.dislikeAction()

                    // visuelles feedback: rot + kurzer shake
                    isDislikeButtonAnimated = true
                    withAnimation(.easeInOut(duration: 0.07)) {
                        dislikeButtonXOffset = -10
                    }

                    // shake sequenz in kleinen schritten
                    Task {
                        try? await Task.sleep(nanoseconds: 70_000_000)
                        withAnimation(.easeInOut(duration: 0.07)) {
                            dislikeButtonXOffset = 10
                        }
                        try? await Task.sleep(nanoseconds: 70_000_000)
                        withAnimation(.easeInOut(duration: 0.07)) {
                            dislikeButtonXOffset = -6
                        }
                        try? await Task.sleep(nanoseconds: 70_000_000)
                        withAnimation(.easeInOut(duration: 0.07)) {
                            dislikeButtonXOffset = 0
                        }
                        try? await Task.sleep(nanoseconds: 120_000_000)
                        isDislikeButtonAnimated = false
                    }
                }) {
                    Image(systemName: "hand.thumbsdown")
                        .font(.system(size: 50))
                        .foregroundStyle(isDislikeButtonAnimated ? .red : .primary)
                        .offset(x: dislikeButtonXOffset)
                }
                .padding()
                
                Button(action: {

                    // MARK: ╔═══[ TASK 3.1 | #518 – LikeButton animieren ]══════╗
                    // MARK: ║      like tap mit kurzer feedback animation       ║
                    // MARK: ╚═══════════════════════════════════════════════════╝
                    
                    // like flow inkl milestone check
                    viewModel.likeAction()

                    // button direkt größer + grün einfärben
                    withAnimation(.spring(response: 0.18, dampingFraction: 0.55)) {
                        isLikeButtonAnimated = true
                    }

                    // nach kurzer zeit wieder auf normalzustand zurück
                    Task {
                        try? await Task.sleep(nanoseconds: 240_000_000)
                        withAnimation(.easeOut(duration: 0.18)) {
                            isLikeButtonAnimated = false
                        }
                    }
                }) {
                    Image(systemName: "hand.thumbsup")
                        .font(.system(size: 50))
                        .foregroundStyle(isLikeButtonAnimated ? .green : .primary)
                        .scaleEffect(isLikeButtonAnimated ? 1.22 : 1.0)
                }
                .padding()
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: .didTapDailyReminderOpenAction)) { _ in

            // MARK: ╔═══[ TASK 2.4 | #517 – Auf Antwort des Users reagieren ]══════╗
            // MARK: ║      wenn action geklickt wurde, welcome meldung zeigen      ║
            // MARK: ╚══════════════════════════════════════════════════════════════╝
            
            // state toggeln, damit swiftui alert sofort rendert
            showWelcomeBackMessage = true
        }
        .alert("Willkommen zurück!", isPresented: $showWelcomeBackMessage) {

            // user bestätigt nur, keine weitere folgeaktion nötig
            Button("OK", role: .cancel) {}
        }
    }
}

#Preview {
    ContentView()
}
