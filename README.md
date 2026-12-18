# Movie Explore
**Hamzhya Salsatinnov Hairy**

Movie Explore: iOS Native App buat cari film lewat [TMDB](https://www.themoviedb.org/).
Fitur Utama: list genre, lihat film per genre, buka detail movie, baca review,
search film, plus trailer.
Techstack: **UIKit + XIB** dan **Swift**

**Design file:** [Movie Explore Design di Figma](https://www.figma.com/design/eLLCCGC0fduZF5CJWyo6DK/Movie-Explore-Design?node-id=0-1&t=5UGkoX0h73klyYqk-1)

---

## Screenshots

| Genres Grid | Genres List | Movies |
| :---: | :---: | :---: |
| <img src="screenshots/01-genres-grid.png" width="250" alt="Genres Grid" /> | <img src="screenshots/02-genres-list.png" width="250" alt="Genres List" /> | <img src="screenshots/03-movies-grid.png" width="250" alt="Movies Grid" /> |

| Movie Detail | Reviews | Search |
| :---: | :---: | :---: |
| <img src="screenshots/04-movie-detail.png" width="250" alt="Movie Detail" /> | <img src="screenshots/05-reviews.png" width="250" alt="Reviews" /> | <img src="screenshots/06-search.png" width="250" alt="Search" /> |

---

## Fitur

- **Genres**: lihat semua genre film ada 2 mode grid atau list. Bisa sort A-Z / Z-A, pull to refresh, dan ada state loading, empty, error.
- **Movies**: pilih genre dan sort. Film di-load per halaman, kalau scroll dekat bawah otomatis ngeload lagi. Kalau gagal load more, ada button retry.
- **Movie Detail**: ada backdrop gede, title, tagline, tahun, durasi, chip genre, bintang, votes, status, synopsis, card trailer, dan preview 3 review. Header-nya translucent dan nutup area status bar.
- **Reviews**: list review untuk film. Review panjang bisa dibuka pake "Read more" dan ditutup lagi pake "Show less". Ada load more, pull to refresh, dan state loading / empty / error.
- **Search**: entry point instagram-like Explore. fitur search, clear field buat balik ke Explore. Hasilnya grid poster 3 kolom dan load more waktu scroll.
- **Trailer**: buka fullscreen hitam -> YouTube player pake `WKWebView`.
- **Bottom Sheet**: sheet overlay kecil buat pilih opsi kaya view mode, sort, atau genre.

---

## Tech Stack

| Item | Used |
| --- | --- |
| Bahasa | Swift |
| UI | UIKit + XIB |
| Design-Pattern | VIPER per fitur: View, Presenter, Interactor, Entity, Router |
| Networking | `URLSession` + `async/await`, `URLComponents`, `JSONDecoder` |
| Data Source | TMDB API v3 |
| Trailer | `WKWebView` + iframe YouTube |
| Font | Inter (regular, medium, semibold) |
| Testing | Swift Testing + `StubURLProtocol` / `MockMovieService` |
| Xcode / iOS | Xcode 27.2, iOS 17 keatas |

Di Xcode 27, default actor isolation app ini `MainActor`, jadi UI code jalan di main thread secara default. Beberapa model ditandai `nonisolated` biar aman buat decoding dan dipake di luar UI. Beberapa class UI juga tetap pake `@MainActor` eksplisit biar jelas aja.

---

## API dari mana?

Semua data film diambil dari **TMDB API v3**:

- Base URL: `https://api.themoviedb.org/3`
- Image poster: `https://image.tmdb.org/t/p/w500`
- Image backdrop: `https://image.tmdb.org/t/p/w780`
- API key: `TMDB_API_KEY` di `Config/Base.xcconfig`. Nanti masuk ke `Info.plist` as `TMDBAPIKey`, terus dibaca app lewat `AppConfig.apiKey`.

```xcconfig
TMDB_API_KEY = your_tmdb_v3_api_key_here
```

### Endpoint yang dipake

| Buat | Endpoint |
| --- | --- |
| List genre | `GET /genre/movie/list` |
| Movie per genre | `GET /discover/movie?with_genres=...` |
| Explore | `GET /discover/movie?sort_by=popularity.desc` |
| Search | `GET /search/movie?query=...` |
| Detail | `GET /movie/{id}` |
| Video / trailer | `GET /movie/{id}/videos` |
| Review | `GET /movie/{id}/reviews` |

### Cara API call-nya

Simpel aja. Cuma pake bawaan Xcode:

1. `APIEndpoint` nyimpen path dan query item tiap request, termasuk nambahin `api_key` ke URL.
2. `APIClient` cek API key dan URL, terus panggil `URLSession.shared.data(from:)`.
3. Kalau gagal, errornya dibungkus jadi `APIError`: missing key, invalid URL, transport/network, status code, decoding, atau invalid response.
4. Kalau sukses, JSON didecode pake `JSONDecoder` jadi struct Swift.
5. `MovieService` jadi wrapper yang isinya function gampang kaya `movies(genreID:sort:page:)`.
6. Tiap Interactor manggil `MovieService`. Buat test, networknya diganti pake `StubURLProtocol`.

full flow:

1. Request app user: **View -> Presenter -> Interactor -> MovieService -> APIClient -> URLSession -> TMDB**.
2. Response balik ke UI: **TMDB -> URLSession -> APIClient (decode / map error) -> MovieService -> Interactor -> Presenter (update state + panggil `onChange`) -> View (render ulang / reload data)**.
3. Navigasi: **Presenter -> Router -> pindah screen**. Router yang urus push / pop, Presenter cuma minta pindah.

Entity dipake buat model datanya, misal `MovieSummary`, `Genre`, `Review`, dan `MovieDetail`.

---

## Struktur Project

```text
movie-project/
├── App/
│   ├── AppDelegate.swift
│   ├── SceneDelegate.swift
│   ├── AppContainer.swift
│   ├── AppRouter.swift
│   └── RootTabBarController.swift
├── Core/
│   ├── Models/        # Model data kaya MovieSummary, Page, Review
│   ├── Networking/    # APIClient, APIEndpoint, APIError
│   ├── Services/      # MovieService
│   └── Support/       # AppConfig, TextFormatting
├── DesignSystem/
│   ├── Theme/         # Warna, font, spacing, surface style
│   └── Components/    # Komponen UI bersama: badge, button, chip, feedback,
│                      # header, input, label, tab bar, bottom sheet, cell
├── Features/
│   ├── Genres/        # Entity, Interactor, Presenter, Router, View + XIB
│   ├── Movies/        # Entity, Interactor, Presenter, Router, View + XIB
│   ├── MovieDetail/   # Entity, Interactor, Presenter, Router, View + XIB
│   ├── Reviews/       # Entity, Interactor, Presenter, Router, View + XIB
│   └── Search/        # Entity, Interactor, Presenter, Router, View + XIB
├── Resources/Fonts/   # File font Inter
└── Assets.xcassets

Config/
├── Base.xcconfig
└── Info.plist

movie-projectTests/
├── APIClientTests.swift
└── Support/TestSupport.swift

screenshots/
movie-project.xcodeproj/
```

Tiap Fitur dipisah pake pola yang sama biar enak dicari:

- **View**: screen dan cell. Layout, outlet, sama constraint ada di XIB. Styling, data source, dan action ada di Swift.
- **Presenter**: pegang state screen dan kasih tau View kapan harus update.
- **Interactor**: kerjaan data pake `MovieService`.
- **Entity**: model yang dipake fitur itu.
- **Router**: ngatur pindah halaman.

---

## Kenapa Design System dibikin dulu?

Dalam bikin apps, diriku kebiasaan nyiapin bagian kecil dulu sebelum bikin screen.

Pertama bikin token dasar:

- warna
- font
- spacing, border, corner radius

Habis itu bikin komponen UI yang dipake:

- button, chip, badge, search field
- header, tab bar, bottom sheet
- view buat loading, empty, error, banner, retry
- poster card dan review card

note: biasanya emg bikin dulu base component, atomic components, bikin screen jadi lebih cepat dan konsisten. Waktu migrasi SwiftUI ke UIKit juga kebantu karena banyak komponennya udah ada jadi tinggal dipake ulang.

---

## Branch

| Branch | Buat apa |
| --- | --- |
| `main` | Branch stabil, ready to build |
| `SwiftUI-to-uikit-migration` | Branch development versi UIKit + XIB. Ini yang paling update buat kode UIKit |
| `archived-swiftui-version` | Backup versi SwiftUI sebelum migrasi |

Kode UIKit paling baru ada di `SwiftUI-to-uikit-migration`.

---

## Alur Pengerjaan Project

1. **Setup project**: bikin Xcode project, config, setup API key.
2. **Explore design dulu**: explore patokan design di Figma, finalisasi design dulu sebelum ngoding fitur.
3. **Start coding**: setelah design final, mulai bikin flow app, API layer, design system, dan screennya.
4. **Constraint SwiftUI ke UIKit**:
   - Awalnya project ini dikerjain pake SwiftUI. Fitur2 utamanya udah jalan.
   - Tanggal **Kamis, 17 Desember 2026 jam 07:30 WIB**, dapet kabar kalau project ini ga boleh pake SwiftUI dan harus UIKit.
   - Jadi fitur SwiftUI yang udah jadi backup dulu ke branch `archived-swiftui-version`.
   - Terus branch out dari `main` ke branch `SwiftUI-to-uikit-migration` buat migrasi ke UIKit + XIB pelan2.
   - Semua screen dipindah ke UIKit + XIB: Genres, Movies, MovieDetail, Reviews, Search. Setelah itu semua file dan import SwiftUI dihapus.
5. **Kondisi sekarang**: app UIKit + XIB, total 12 file XIB, `grep -R "import SwiftUI" movie-project` hasilnya kosong, build lolos, 82 unit test lolos.

---

## Cara Build & Run

- Xcode 27.2
- Simulator iPhone (buat testing pake iPhone 18 Pro, iOS 27.2)
- API key TMDB v3 di `Config/Base.xcconfig`

### Di Xcode

1. Buka `movie-project.xcodeproj`.
2. Pilih scheme `movie-project`.
3. Pilih simulator, lalu Run.
4. Buat test, pilih scheme `movie-projectTests` atau `Command + U`.

### Lewat terminal

```bash
DEVELOPER_DIR=/Applications/Xcode-27.2.0.app/Contents/Developer \
xcodebuild build \
  -project movie-project.xcodeproj \
  -scheme movie-project \
  -destination 'platform=iOS Simulator,name=iPhone 18 Pro'

DEVELOPER_DIR=/Applications/Xcode-27.2.0.app/Contents/Developer \
xcodebuild test \
  -project movie-project.xcodeproj \
  -scheme movie-projectTests \
  -destination 'platform=iOS Simulator,name=iPhone 18 Pro'
```

---

## Testing

### Yang udah ada

Sekarang ada **82 unit test** di 11 suite. Semua pake Swift Testing dan gak manggil network beneran (`StubURLProtocol` buat API client, `MockMovieService` buat fitur).

Yang dites:

- `APIClientTests` (9): decode response genre, status code 401/404/429/500, JSON rusak, network offline, API key kosong, pesan error.
- `GenresPresenterTests` (9): load genre sukses, empty, error, refresh gagal tetap simpan data + banner, sort, reset filter, featured image lazy dan fallback, route ke Movies.
- `MoviesInteractorTests` (6) dan `MoviesPresenterTests` (10): halaman pertama, paging, dedupe, next page kosong/duplikat jadi end, error footer + retry, refresh gagal tetap simpan movie + banner, pilih genre/sort reload dari halaman 1, route ke detail.
- `MovieDetailPresenterTests` (8) dan `TrailerPickerTests` (4): load detail/trailer/review independen, fallback summary kalau detail gagal, trailer kosong, bintang 0 sampai 5, toggle synopsis, refresh gagal sebagian + banner, retry detail, ranking trailer.
- `ReviewsInteractorTests` (4) dan `ReviewsPresenterTests` (7): halaman pertama, paging, dedupe, next page kosong/duplikat jadi end, error footer + retry, refresh gagal tetap simpan review + banner, tutup banner.
- `SearchPresenterTests` (9): Explore vs keyword, query di-trim, clear query balik ke Explore, paging + dedupe, error footer + retry, refresh gagal + banner, route ke detail.
- `AppRouterTests` (5): push, pop, pop aman kalau path kosong, popToRoot, route tiap fitur.
- `FormattingTests` (11): format rating, tahun, jumlah vote, halaman, runtime, rating review, tanggal, inisial, HTML review jadi teks biasa.

Tiap test function dikasih komentar singkat yang jelasin apa yang lagi dites. Jalankan pake `xcodebuild test -scheme movie-projectTests`. 82 test-nya lolos semua.

### Yang belum

