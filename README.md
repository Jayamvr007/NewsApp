# 📰 NewsApp — iOS News Reader

A feature-rich News Reader app built with **UIKit**, **MVVM + Combine**, and **CoreData**. Fetches live headlines from [NewsAPI.org](https://newsapi.org), supports offline reading, bookmarks, trending highlights, deep linking, and a mock comment system.

## Screenshots
*(Add screenshots here after running the app)*

---

## Architecture

```
┌──────────────────────────────────────────────┐
│                    Views                      │
│  FeedVC / SearchVC / BookmarksVC / DetailVC   │
│  (Storyboard + Programmatic Cells)            │
├──────────────────────────────────────────────┤
│                 ViewModels                    │
│  FeedVM / SearchVM / BookmarksVM / DetailVM   │
│  (Combine @Published → UI bindings)           │
├──────────────────────────────────────────────┤
│                Services Layer                 │
│  NetworkManager / GraphQLService              │
│  ImageLoader / NotificationService            │
│  TrendingManager / MockCommentService         │
├──────────────────────────────────────────────┤
│              Persistence Layer                │
│  CoreDataStack / BookmarkStore                │
│  ArticleCacheStore (offline mode)             │
└──────────────────────────────────────────────┘
```

### Pattern: MVVM + Combine
- **Models** — Codable structs (`Article`, `NewsResponse`, `Comment`) map directly to JSON
- **ViewModels** — each screen has its own VM that owns business logic and publishes state via `@Published`
- **Views** — UIKit view controllers observe VM state through `Combine.sink`, keeping UI code minimal
- **Networking** — `NetworkManager` uses `URLSession.dataTaskPublisher` behind a `NetworkServiceProtocol` for testability
- **Persistence** — CoreData handles both bookmarks (`BookmarkStore`) and offline cache (`ArticleCacheStore`)

### Key Design Decisions
1. **Protocol-based networking** — `NetworkServiceProtocol` allows swapping in `MockNetworkService` (tests) or `GraphQLService` (custom backend)
2. **Reactive bookmarks** — `BookmarkStore` publishes changes via `CurrentValueSubject`, so all screens stay in sync
3. **Offline fallback** — API responses are cached per category/page; served from CoreData when network is unavailable
4. **Debounced search** — 400ms debounce prevents excessive API calls while typing
5. **Dependency injection** — ViewModels accept a `NetworkServiceProtocol`, making them fully testable and backend-agnostic

---

## Features

### Core
- [x] **News feed** with pagination (infinite scroll)
- [x] **Category filters** — General, Business, Technology, Sports, Health, Science, Entertainment
- [x] **Article detail** — share, bookmark, and "Open in Safari" with reader mode
- [x] **Keyword search** with debounced input
- [x] **Bookmark articles** locally with CoreData
- [x] **Offline mode** — cached articles served when network is unavailable
- [x] **Pull-to-refresh**
- [x] **Error handling** with retry option and free-tier API limit handling (HTTP 426)

### Bonus
- [x] 🔔 **Local notifications** — daily trending news reminder at 9 AM + breaking news alerts
- [x] 📈 **Trending highlights** — articles viewed 2+ times show a "🔥 Trending" badge
- [x] 🔗 **Deep linking** — open articles from external links via `newsapp://article?url=...`
- [x] 💬 **Comments section** — mock comment system with realistic data on article detail
- [x] 🔌 **Custom API / GraphQL** — swappable `GraphQLService` backend (protocol-based, drop-in replacement)
- [x] 🌙 **Dark mode** & Dynamic Type support
- [x] 📱 **Adaptive layout** — works on iPhone and iPad

---

## Project Structure

```
NewsApp/
├── Models/
│   ├── Article.swift              # Article & Source models
│   ├── NewsResponse.swift         # API response wrapper
│   └── Comment.swift              # Comment model
├── Networking/
│   ├── APIEndpoint.swift          # Endpoint URL builder
│   ├── NetworkManager.swift       # REST API client (NewsAPI)
│   ├── GraphQLService.swift       # GraphQL client (custom backend)
│   └── NetworkError.swift         # Typed error cases
├── ViewModels/
│   ├── FeedViewModel.swift        # Feed logic, pagination, caching
│   ├── SearchViewModel.swift      # Debounced search
│   ├── BookmarksViewModel.swift   # Bookmark management
│   └── DetailViewModel.swift      # Article detail + comments
├── Controllers/
│   ├── FeedViewController.swift   # Main feed + category bar
│   ├── SearchViewController.swift # Search with live results
│   ├── BookmarksViewController.swift
│   └── DetailViewController.swift # Article detail + comments UI
├── Views/
│   ├── ArticleTableViewCell.swift # Programmatic cell with trending badge
│   ├── CategoryCollectionViewCell.swift
│   └── CommentCell.swift          # Comment display cell
├── Services/
│   ├── ImageLoader.swift          # Async image loading + NSCache
│   ├── NotificationService.swift  # Local notifications
│   ├── TrendingManager.swift      # View count tracking
│   └── MockCommentService.swift   # Mock comment data
├── CoreData/
│   ├── CoreDataStack.swift        # Persistent container
│   ├── BookmarkStore.swift        # Bookmark CRUD + publisher
│   └── ArticleCacheStore.swift    # Offline article cache
├── Extensions/
│   ├── Date+Formatting.swift
│   └── UIViewController+Alerts.swift
├── Utilities/
│   └── Constants.swift            # API keys, config, feature toggles
├── AppDelegate.swift              # Notification delegate + setup
└── SceneDelegate.swift            # Deep link handler
```

---

## Setup

1. Clone the repo
2. Open `NewsApp.xcodeproj` in Xcode 15+
3. Replace the API key in `Constants.swift` with your [NewsAPI.org](https://newsapi.org) key
4. Build & run on iOS 15+ simulator or device

### CoreData Model Setup

Create `NewsApp.xcdatamodeld` with two entities:

**BookmarkedArticle:**
| Attribute | Type |
|-----------|------|
| title | String |
| articleDescription | String |
| url | String |
| imageURL | Optional String |
| publishedAt | Date |
| sourceName | String |
| author | Optional String |
| content | Optional String |
| savedAt | Date |

**CachedArticle:**
| Attribute | Type |
|-----------|------|
| title | String |
| articleDescription | String |
| url | String |
| imageURL | Optional String |
| publishedAt | Date |
| sourceName | String |
| author | Optional String |
| content | Optional String |
| category | String |
| page | Integer 16 |
| cachedAt | Date |

---

## Deep Linking

The app registers the `newsapp://` URL scheme. To test:

```bash
# From Terminal (with simulator running)
xcrun simctl openurl booted "newsapp://article?url=https://www.bbc.com/news"
```

This opens the target article in an in-app Safari reader view.

---

## Testing

```bash
# Run unit tests
xcodebuild test -scheme NewsApp -destination 'platform=iOS Simulator,name=iPhone 16'
```

**11 tests** covering:
- `NetworkManagerTests` — endpoint URL construction, mock responses, error handling
- `FeedViewModelTests` — article loading, error state, `[Removed]` filtering, category switching
- `SearchViewModelTests` — debounce behavior, empty query handling, error propagation

---

## Tech Stack

| Layer | Technology |
|-------|-----------|
| UI | UIKit (Storyboard + Programmatic) |
| Architecture | MVVM |
| Reactive | Combine |
| Networking | URLSession / GraphQL-ready |
| Persistence | CoreData |
| Image Caching | NSCache |
| Notifications | UNUserNotificationCenter |
| Deep Linking | Custom URL Scheme (`newsapp://`) |
| API | NewsAPI.org |
| Min Target | iOS 15+ |

---

## License

This project is for educational and portfolio purposes.
