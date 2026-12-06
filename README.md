<div align="center">

<h1>🐾 DogLike</h1>

<h3>Discover. Swipe. Like. Repeat.</h3>

<p>
An interactive native iOS application combining random dog discovery,
gesture-driven interfaces, animated interactions, local notifications
and testable software architecture.
</p>

<p>
<img src="https://img.shields.io/badge/Swift-F05138?style=for-the-badge&logo=swift&logoColor=white" alt="Swift"/>
<img src="https://img.shields.io/badge/SwiftUI-007AFF?style=for-the-badge&logo=swift&logoColor=white" alt="SwiftUI"/>
<img src="https://img.shields.io/badge/Swift_Testing-E8A317?style=for-the-badge&logo=swift&logoColor=white" alt="Swift Testing"/>
<img src="https://img.shields.io/badge/REST_API-333333?style=for-the-badge" alt="REST API"/>
</p>

<p>
<img src="https://img.shields.io/badge/iOS-18.0+-000000?style=flat-square&logo=apple" alt="iOS"/>
<img src="https://img.shields.io/badge/Architecture-MVVM-E8A317?style=flat-square" alt="MVVM"/>
<img src="https://img.shields.io/badge/Test_Cases-5-E8A317?style=flat-square" alt="Test Cases"/>
<img src="https://img.shields.io/badge/Dependencies-Native_Only-555555?style=flat-square" alt="Dependencies"/>
<img src="https://img.shields.io/badge/Version-1.0-555555?style=flat-square" alt="Version"/>
</p>

<p>
<a href="#overview">Overview</a> •
<a href="#features">Features</a> •
<a href="#architecture">Architecture</a> •
<a href="#automated-testing">Testing</a> •
<a href="#local-notifications">Notifications</a> •
<a href="#getting-started">Getting Started</a>
</p>

</div>

---

## Overview

DogLike is a native iOS application developed during my mobile application development training at Syntax Institut in April 2026.

The application retrieves random dog images from the Dog CEO API and presents them through an interactive SwiftUI interface. Users can discover different breeds, express preferences through buttons and gestures, and receive local reminders and milestone notifications.

Beyond its playful concept, the project focuses on protocol-oriented architecture, dependency injection, asynchronous networking, automated testing and native system integration.

<div align="center">

| Swift Files | Lines of Swift | Original Commits | Automated Test Cases |
|:---:|:---:|:---:|:---:|
| 8 | 894 | 14 | 5 |

<sub>Project statistics before portfolio documentation.</sub>

</div>

---

## Features

<table>
<tr>
<td width="50%" valign="top">

### 🐕 Dog Discovery

- Random dog images from a REST API
- Asynchronous image loading
- Automatic breed name extraction
- Reactive image updates
- Loading indicators

</td>
<td width="50%" valign="top">

### 👆 Gesture Interactions

- Swipe right to like
- Swipe left to dislike
- Long press to like
- Pinch-to-zoom
- Tap-based debug interaction
- Animated gesture reset

</td>
</tr>
<tr>
<td valign="top">

### ✨ Animated Interface

- Spring-based image transitions
- Animated like button
- Dislike shake animation
- Expandable breed label
- Scale and opacity transitions
- SF Symbols

</td>
<td valign="top">

### 🔔 Local Notifications

- Notification permission management
- Daily reminders
- Like and dislike milestones
- Interactive notification actions
- Foreground notification banners
- Welcome-back alert

</td>
</tr>
<tr>
<td valign="top">

### 🧪 Automated Testing

- Apple Swift Testing framework
- Five declared test cases
- Mock repository implementation
- Protocol-based dependency injection
- Normal and edge-case validation

</td>
<td valign="top">

### 🏗️ Native Architecture

- MVVM-inspired structure
- Repository abstraction
- MainActor-isolated ViewModel
- Codable API responses
- Observable application state
- No third-party SDK dependencies

</td>
</tr>
</table>

---

## User Interactions

| Interaction | Behavior |
|---|---|
| Like button | Increment like count and request another dog |
| Dislike button | Increment dislike count and request another dog |
| Swipe right | Trigger the like action |
| Swipe left | Trigger the dislike action |
| Long press on image | Trigger the like action after 1.5 seconds |
| Pinch image | Adjust image zoom |
| Tap image | Print the current image URL for debugging |
| Tap breed label | Toggle animated label enlargement |

### Gesture Configuration

| Parameter | Value |
|---|---|
| Long press duration | 1.5 seconds |
| Minimum drag distance | 12 points |
| Swipe action threshold | 90 points |
| Minimum committed zoom | 1.0× |
| Maximum committed zoom | 3.0× |
| Expanded breed label scale | 1.35× |

The committed zoom level is constrained between 1× and 3× when the pinch gesture ends. The zoom and horizontal swipe offset reset when the image URL changes.

---

## Architecture

DogLike uses an MVVM-inspired architecture with a protocol-based repository abstraction.

```mermaid
flowchart TD
    A[DogLikeApp] --> B[ContentView]
    A --> C[AppDelegate]

    B --> D[DogViewModel]
    D --> E[DogRepositoryProtocol]

    E --> F[DogRepository]
    E --> G[MockDogRepository]

    F --> H[Dog CEO REST API]
    H --> I[DogResponse]

    D --> J[UserNotifications]
    C --> J

    C --> K[NotificationCenter]
    K --> B

    L[Swift Testing] --> D
    L --> G
```

### Architectural Responsibilities

| Component | Responsibility |
|---|---|
| DogLikeApp | SwiftUI application entry point |
| ContentView | Image presentation, gestures and animations |
| DogViewModel | Image state, preference actions, breed parsing and notification scheduling |
| DogRepositoryProtocol | Abstract networking contract |
| DogRepository | Production REST API implementation |
| DogResponse | Codable API response model |
| AppDelegate | Notification categories, foreground presentation and action handling |
| MockDogRepository | Predictable repository implementation for tests |
| DogLikeTests | Automated smoke tests and helper-function validation |

The repository protocol separates image retrieval from the ViewModel, allowing the production implementation to be replaced during testing.

---

## Dependency Injection

The repository contract defines a single asynchronous operation:

```swift
protocol DogRepositoryProtocol {
    func fetchRandomDogImage() async throws -> URL
}
```

The ViewModel receives its dependency through its initializer:

```swift
init(repository: DogRepositoryProtocol = DogRepository()) {
    self.repository = repository

    Task {
        await requestNotificationPermissionIfNeeded()
        await scheduleDailyReminderNotificationIfAllowed()
        await fetchRandomDogImage()
    }
}
```

This allows the same ViewModel to work with different repository implementations without changing its image retrieval logic.

```mermaid
flowchart LR
    A[DogViewModel] --> B[DogRepositoryProtocol]

    B --> C[Production Repository]
    B --> D[Mock Repository]

    C --> E[Live REST API]
    D --> F[Predictable Test URL]
```

### Design Benefits

- Reduced coupling between networking and presentation logic
- Replaceable data sources
- Network-independent repository behavior during tests
- Explicit dependencies
- Easier extension with alternative implementations

---

## REST API Integration

DogLike retrieves random dog images using the Dog CEO API.

| Configuration | Value |
|---|---|
| API provider | Dog CEO |
| HTTP method | GET |
| Endpoint | /api/breeds/image/random |
| Response format | JSON |
| Networking | URLSession |
| Authentication | No API key configured |

### API Endpoint

```text
https://dog.ceo/api/breeds/image/random
```

### Example Response

```json
{
  "message": "https://images.dog.ceo/breeds/pembroke/example.jpg",
  "status": "success"
}
```

The example image filename is illustrative.

### Response Model

```swift
struct DogResponse: Codable {
    let message: String
    let status: String
}
```

### Repository Implementation

```swift
class DogRepository: DogRepositoryProtocol {

    func fetchRandomDogImage() async throws -> URL {
        guard let url = URL(
            string: "https://dog.ceo/api/breeds/image/random"
        ) else {
            throw HTTPError.invalidURL
        }

        let (data, _) = try await URLSession.shared.data(from: url)

        let dogResponse = try JSONDecoder()
            .decode(DogResponse.self, from: data)

        guard let imageUrl = URL(string: dogResponse.message) else {
            throw HTTPError.invalidImageURL
        }

        return imageUrl
    }
}
```

### Image Retrieval Workflow

```mermaid
sequenceDiagram
    actor User
    participant UI as ContentView
    participant VM as DogViewModel
    participant Repo as DogRepository
    participant API as Dog CEO API

    User->>UI: Like or dislike
    UI->>VM: Trigger preference action
    VM->>VM: Increment local counter
    VM->>Repo: Fetch random dog image
    Repo->>API: GET random image
    API-->>Repo: JSON response
    Repo->>Repo: Decode response
    Repo-->>VM: Image URL
    VM->>VM: Extract breed name
    VM-->>UI: Publish updated state
    UI->>UI: Load image using AsyncImage
    UI->>UI: Animate image presentation
```

---

## Reactive State Management

The ViewModel is isolated to the main actor:

```swift
@MainActor
class DogViewModel: ObservableObject
```

Its observable state includes:

```swift
@Published var dogImageURL: URL?
@Published var likeCount = 0
@Published var dislikeCount = 0
@Published var breedName = ""
@Published var errorMessage: String?
```

The SwiftUI interface owns its ViewModel using:

```swift
@StateObject private var viewModel = DogViewModel()
```

This structure allows the interface to react to updated image URLs and breed names while keeping application logic outside the view.

Like and dislike counters are maintained in memory and used for milestone notifications. They are not persisted between application launches or displayed as dedicated counters in the current interface.

---

## Breed Name Extraction

DogLike derives the breed identifier from the image URL returned by the API.

```text
https://images.dog.ceo/breeds/hound-afghan/example.jpg
                            └──────────┘
                              Breed
```

The extraction algorithm:

1. Searches for the breeds/ marker.
2. Reads the characters following the marker.
3. Stops at the next slash.
4. Returns nil when the marker or breed identifier is missing.

| Input | Result |
|---|---|
| /breeds/pembroke/image.jpg | pembroke |
| /breeds/hound-afghan/image.jpg | hound-afghan |
| /random/image.jpg | nil |
| /breeds//image.jpg | nil |

When extraction fails during image retrieval, the ViewModel assigns a fallback breed label.

---

## Automated Testing

<div align="center">

<img src="https://img.shields.io/badge/Framework-Swift_Testing-E8A317?style=for-the-badge&logo=swift&logoColor=white" alt="Swift Testing"/>

</div>

The project includes a dedicated DogLikeTests target using Apple's Swift Testing framework.

The test suite demonstrates test declarations, expectation macros, dependency substitution and edge-case validation.

### Test Suite

| Test | Purpose |
|---|---|
| swiftTestingActive | Basic test framework smoke test |
| greetingReturnsExpectedWelcomeText | Validate exact greeting output |
| extractBreedNameReturnsBreedForValidURL | Validate normal breed extraction |
| extractBreedNameReturnsNilWhenBreedsSegmentMissing | Validate missing URL marker |
| extractBreedNameReturnsNilWhenBreedIsEmpty | Validate empty breed identifier |

### Mock Repository

```swift
private struct MockDogRepository: DogRepositoryProtocol {

    func fetchRandomDogImage() async throws -> URL {
        return URL(
            string: "https://images.dog.ceo/breeds/hound-afghan/n02088094_1003.jpg"
        )!
    }
}
```

The mock repository returns a predictable URL instead of making a live API request.

### Example Test

```swift
@MainActor
@Test("extractBreedName returns pembroke for a valid URL")
func extractBreedNameReturnsBreedForValidURL() {
    let viewModel = DogViewModel(
        repository: MockDogRepository()
    )

    let result = viewModel.extractBreedName(
        from: "https://images.dog.ceo/breeds/pembroke/n02113023_2330.jpg"
    )

    #expect(result == "pembroke")
}
```

The example uses an English test display name for documentation.

### Testing Architecture

```mermaid
flowchart TD
    A[Swift Testing Suite] --> B[Create DogViewModel]
    B --> C[Inject MockDogRepository]
    C --> D[Execute Helper Function]
    D --> E[Evaluate Expectation]

    E --> F[Expected Result]
    E --> G[Unexpected Result]
```

### Test Scope

The current tests cover the greeting helper and breed extraction logic.

The repository mock prevents live image API requests from the ViewModel. However, ViewModel initialization still performs notification-related operations, so system services are not completely isolated from the test environment.

Network failure handling, notification scheduling, gesture interactions and asynchronous state transitions are not covered by the existing tests.

The repository contains five declared tests; this documentation does not represent a verified test execution report.

---

## Animation System

DogLike uses native SwiftUI animation APIs to provide visual feedback for user interactions.

<table>
<tr>
<th>Interaction</th>
<th>Animation</th>
</tr>
<tr>
<td>Like button</td>
<td>Green color feedback and spring-based enlargement</td>
</tr>
<tr>
<td>Dislike button</td>
<td>Red color feedback and horizontal shake sequence</td>
</tr>
<tr>
<td>Breed label</td>
<td>Spring-based expansion and contraction</td>
</tr>
<tr>
<td>Image appearance</td>
<td>Combined scale and opacity transition</td>
</tr>
<tr>
<td>Horizontal swipe</td>
<td>Spring-based return to the center position</td>
</tr>
<tr>
<td>Pinch gesture</td>
<td>Continuous scale adjustment</td>
</tr>
</table>

### Image Transition

```mermaid
stateDiagram-v2
    [*] --> Loading

    Loading --> Appearing: Image available
    Appearing --> Visible: Scale and opacity animation

    Visible --> Dragging: Horizontal gesture
    Dragging --> Visible: Below threshold
    Dragging --> Requesting: Like or dislike

    Visible --> Zooming: Pinch gesture
    Zooming --> Visible: Commit zoom level

    Visible --> Requesting: Button or long press
    Requesting --> Loading: New image URL
```

The diagram represents the intended interaction flow rather than a separately implemented state machine.

### Like Button Feedback

The like button temporarily increases its scale to 1.22× and changes its foreground color to green.

The dislike button uses a short sequence of horizontal offsets:

```text
0 → -10 → +10 → -6 → 0
```

This creates a shake effect using native animation and asynchronous timing.

---

## Local Notifications

DogLike integrates the native UserNotifications framework without requiring a remote push notification backend.

### Notification Types

| Notification | Trigger |
|---|---|
| Daily reminder | Every day at 10:00 local time |
| Like milestone | Every 10 likes |
| Dislike milestone | Every 10 dislikes |
| Welcome-back alert | Custom open action on a daily reminder |

### Permission Management

The application requests notification authorization using:

```swift
UNUserNotificationCenter.current()
    .requestAuthorization(
        options: [.alert, .badge, .sound]
    )
```

A UserDefaults flag records whether the permission request has already been attempted.

```text
notificationPermissionRequested
```

Notification scheduling is conditional on authorized or provisional notification status.

### Daily Reminder

The daily reminder uses a repeating calendar trigger:

```swift
var dateComponents = DateComponents()
dateComponents.hour = 10
dateComponents.minute = 0

let trigger = UNCalendarNotificationTrigger(
    dateMatching: dateComponents,
    repeats: true
)
```

A stable request identifier is used to replace an existing scheduled reminder rather than create duplicate requests.

### Milestone Notifications

The ViewModel checks whether the current preference count is a positive multiple of ten:

```swift
guard count > 0, count.isMultiple(of: 10) else {
    return
}
```

Eligible milestones are scheduled using a one-second notification trigger.

```mermaid
flowchart TD
    A[Like or Dislike] --> B[Increment Counter]
    B --> C{Multiple of 10?}

    C -->|No| D[Continue]
    C -->|Yes| E{Notifications Authorized?}

    E -->|No| D
    E -->|Yes| F[Create Milestone Notification]

    F --> G[Schedule Local Notification]
```

---

## Notification Actions

The application registers a notification category containing two custom actions.

| Action | Behavior |
|---|---|
| Jetzt öffnen | Bring the application to the foreground |
| Schließen | Dismiss without additional application behavior |

The AppDelegate handles the custom open action and publishes an internal NotificationCenter event.

```mermaid
sequenceDiagram
    actor User
    participant OS as iOS Notification Center
    participant Delegate as AppDelegate
    participant NC as NotificationCenter
    participant UI as ContentView

    OS-->>User: Daily reminder
    User->>OS: Select open action
    OS->>Delegate: Notification response
    Delegate->>NC: Publish internal event
    NC-->>UI: Deliver event to active subscriber
    UI-->>User: Welcome-back alert
```

This event-based approach avoids a direct dependency from the AppDelegate to the SwiftUI view.

The welcome-back alert requires the view's event subscription to be active when the notification event is delivered.

---

## SwiftUI and UIKit Integration

The SwiftUI application registers a UIKit application delegate using:

```swift
@UIApplicationDelegateAdaptor(AppDelegate.self)
private var delegate
```

The AppDelegate conforms to:

```swift
UIApplicationDelegate
UNUserNotificationCenterDelegate
```

Its responsibilities include:

- Registering notification categories
- Configuring the notification center delegate
- Allowing foreground notification banners and sounds
- Processing custom notification actions
- Publishing application-level events

This demonstrates interoperability between the declarative SwiftUI lifecycle and traditional UIKit delegate APIs.

---

## Technology Stack

| Technology | Application |
|---|---|
| Swift | Native application development |
| SwiftUI | Declarative interface and gestures |
| Foundation | Core types, URLSession and serialization |
| UIKit | Application delegate integration |
| UserNotifications | Local notifications and actions |
| NotificationCenter | Internal event communication |
| Swift Testing | Automated test declarations and expectations |
| Codable | JSON response decoding |
| MainActor | Main-actor state isolation |
| UserDefaults | Permission request flag persistence |
| SF Symbols | Native interface iconography |
| Xcode | Development, testing and build environment |

### Build Configuration

| Configuration | Value |
|---|---|
| Minimum iOS version | 18.0 |
| Target devices | iPhone and iPad |
| Swift language mode | 5 |
| Application version | 1.0 |
| Test framework | Swift Testing |
| External package dependencies | None detected |

---

## Project Structure

```text
DogLike/
│
├── DogLike.xcodeproj/
│
├── DogLike/
│   ├── DogLikeApp.swift
│   ├── AppDelegate.swift
│   │
│   ├── Model/
│   │   └── DogResponse.swift
│   │
│   ├── Repository/
│   │   ├── DogRepositoryProtocol.swift
│   │   └── DogRepository.swift
│   │
│   ├── ViewModel/
│   │   └── DogViewModel.swift
│   │
│   ├── View/
│   │   └── ContentView.swift
│   │
│   ├── Assets.xcassets/
│   └── Preview Content/
│
├── DogLikeTests/
│   └── DogLikeTests.swift
│
├── .gitignore
└── README.md
```

---

## Development Milestones

| Stage | Implementation |
|---|---|
| 01 | Swift Testing target configuration |
| 02 | Initial smoke test and greeting validation |
| 03 | Mock repository and breed extraction tests |
| 04 | Notification permission management |
| 05 | Daily reminders and milestone notifications |
| 06 | Interactive notification actions |
| 07 | Like and dislike button animations |
| 08 | Breed label and image transitions |
| 09 | Image tap and long-press gestures |
| 10 | Pinch-to-zoom |
| 11 | Horizontal swipe interactions |

The original Git history documents the incremental development of these features.

---

## Getting Started

### Requirements

- macOS
- Xcode 16 or later
- iOS 18.0 or later
- iPhone or iPad simulator, or a physical device
- Internet connectivity for remote dog images

No API key or third-party SDK configuration is required by the current implementation.

### Clone the Repository

```bash
git clone https://github.com/arj4ng/DogLike.git
cd DogLike
```

### Open the Project

```bash
open DogLike.xcodeproj
```

Select an available simulator or physical device and run the application using Command + R.

### Run Automated Tests

In Xcode, select the DogLike scheme and press:

```text
Command + U
```

Alternatively, list available simulator destinations:

```bash
xcodebuild \
    -project DogLike.xcodeproj \
    -scheme DogLike \
    -showdestinations
```

Then run the tests using an available simulator identifier:

```bash
xcodebuild test \
    -project DogLike.xcodeproj \
    -scheme DogLike \
    -destination 'platform=iOS Simulator,id=SIMULATOR_UUID'
```

Replace SIMULATOR_UUID with an installed simulator identifier.

---

## Manual Verification

| Scenario | Expected Behavior |
|---|---|
| Launch application | Request and display a random dog image |
| Tap like | Increment like count and request another image |
| Tap dislike | Increment dislike count and request another image |
| Swipe right beyond threshold | Trigger like action |
| Swipe left beyond threshold | Trigger dislike action |
| Long press image | Trigger like action |
| Pinch image | Adjust image zoom |
| Tap breed label | Toggle label enlargement |
| Reach ten likes | Schedule milestone notification if authorized |
| Receive daily reminder | Present notification according to system settings |
| Select custom open action | Open application and attempt to show welcome alert |
| Deny notification permission | Continue without scheduling authorized notifications |

These are suggested manual verification scenarios, not recorded test results.

---

## Future Improvements

| Area | Potential Improvement |
|---|---|
| Networking | Validate HTTP status codes and API response status |
| Reliability | Prevent overlapping image requests and stale responses |
| Error handling | Display network errors and provide retry actions |
| State management | Clear outdated errors after successful requests |
| Persistence | Save preference counters between sessions |
| Notifications | Add configurable reminder times and preferences |
| Testability | Inject notification services and UserDefaults |
| Automated testing | Cover asynchronous state updates and failure paths |
| Gesture handling | Improve coordination between zoom and drag gestures |
| Accessibility | Add explicit accessibility labels and reduced-motion support |
| Layout | Adapt image dimensions to different screen sizes |
| Architecture | Extract reusable image and interaction components |
| Lifecycle | Preserve notification actions during cold application launches |

---

## Project Scope

DogLike is an educational project focused on interactive native iOS development and introductory automated testing.

It demonstrates:

- Protocol-oriented dependency abstraction
- Constructor-based dependency injection
- Asynchronous REST API integration
- Reactive SwiftUI state management
- Native gesture recognition and animations
- Local notification scheduling
- SwiftUI and UIKit interoperability
- Automated helper-function testing

The current application does not implement persistent favorites, user accounts, cloud synchronization or remote push notifications.

---

## Related Portfolio Projects

| Project | Focus |
|---|---|
| [SwiftUI Resume](https://github.com/arj4ng/SwiftUI-Resume) | Modular SwiftUI interfaces and visual design |
| [SmartHome](https://github.com/arj4ng/SmartHome) | Reactive device controls and custom visualization |
| [FoodTracker](https://github.com/arj4ng/FoodTracker) | State management and progress visualization |
| [DreamJobs](https://github.com/arj4ng/DreamJobs) | SwiftData and relational data modeling |
| [CashFlow](https://github.com/arj4ng/CashFlow) | Collaborative development and persistent financial data |
| [Quotely](https://github.com/arj4ng/Quotely) | REST APIs and dynamic masonry layouts |
| [Sylando](https://github.com/arj4ng/Sylando) | Repository abstraction and shopping workflows |
| [Code Snippets](https://github.com/arj4ng/Code-Snippets) | Firebase authentication and cloud persistence |

---

<div align="center">

### Developed by Arjang Khademi

Mobile Application Development · Software Engineering · UI/UX

<a href="https://github.com/arj4ng">
<img src="https://img.shields.io/badge/GitHub-arj4ng-181717?style=for-the-badge&logo=github" alt="GitHub"/>
</a>

<a href="https://www.linkedin.com/in/arjangkhdm/">
<img src="https://img.shields.io/badge/LinkedIn-Arjang_Khademi-0A66C2?style=for-the-badge&logo=linkedin" alt="LinkedIn"/>
</a>

<br><br>

<sub>Developed during mobile application development training at Syntax Institut, April 2026.</sub>

</div>
