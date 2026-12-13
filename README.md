# Parallax Orders

A Flutter app for merchants to follow the shipping progress of their customer
orders. Built for the Parallax Technologies **Mobile App Developer selection test**.

- **Platform tested:** Android (iOS code is not configured or tested)
- **State management:** BLoC / Cubit (`flutter_bloc`)
- **Backend:** Postman mock server, live at https://63ba9000-adf4-4bc2-9fbd-b813b7900568.mock.pstmn.io
  (collection included in `postman/`, setup steps in section 3)
- **Push notifications:** Firebase Cloud Messaging

---

## 1. Requirement coverage

| Requirement | Status | Notes |
|---|---|---|
| Loading (splash) page | Covered | Shown while the app starts |
| Login with email and password | Covered | Validation, Remember Me (token in secure storage), forgot password |
| Dashboard: order, finance and status statistics | Covered | Loaded from the API, plus a Status Statistics page |
| View orders by status | Covered | My Orders grid, then a list filtered by status |
| Download orders as Excel | Covered | Saved with the system "Save as" dialog; a copy is also stored in Firestore |
| View and add remarks | Covered | General Remark tab of the order details dialog |
| Order location tracking | Covered | Map with the route, parcel position and delivery timeline |
| Push notifications on status change | Covered | Firebase Cloud Messaging, triggered by a script |
| Navigation drawer | Covered | Side menu on the main pages to move between Dashboard and My Orders, and to log out |
| Pull to refresh | Covered | Dashboard, My Orders and the orders list reload when pulled down |
| Postman mock server | Covered | Collection in `postman/` |
| Unit tests | Covered | `flutter test` (models, repositories, cubits, login) |

See **section 8** for the limitations of the mock server and other known gaps.

---

## 2. Prerequisites

- Flutter 3.27 or newer (stable channel) and the Android SDK
- An Android phone, or an emulator **with Google Play services** (needed for push notifications)
- A Postman account (free) to create the mock server
- Node.js, only to run the push notification script
- A Firebase project (see section 4)

---

## 3. Mock server setup (Postman)

The app reads all its data from a Postman mock server.

**Live mock server:** https://REPLACE-WITH-YOUR-MOCK-ID.mock.pstmn.io

The app is already set to this URL (`baseUrl` in `AppConfig`), so you can run it without any
backend setup. To check that the server is up, open this in a browser:

```
https://REPLACE-WITH-YOUR-MOCK-ID.mock.pstmn.io/orders
```

It should return a JSON list of orders. If you want to use your own copy of the backend (or
the server above stops responding), follow the steps below.

1. Open Postman and click **Import**. Choose
   `postman/parallax_orders.postman_collection.json`.
2. Right-click the imported collection **Parallax Orders API (mock)** and choose
   **Mock collection**.
3. Give it any name. **Leave "Make mock server private" unticked**, otherwise the app
   gets `401` errors. Create the mock server.
4. Copy the mock server URL. It looks like `https://xxxxxxxx-xxxx.mock.pstmn.io`
   (no `/` at the end).
5. In the app, set that URL as `baseUrl` in `AppConfig` (the `AppConfig` class in
   `lib/core`).

> The live server above belongs to the author's Postman account, and Postman limits the
> calls of free accounts. If it stops working, create your own mock server from the
> collection as shown above.

### Endpoints

| Method and path | Used for |
|---|---|
| `POST /auth/login` | Login. Returns a token and the user |
| `POST /auth/forgot-password` | Forgot password |
| `GET /dashboard/stats` | Dashboard order and finance cards |
| `GET /status-stats` | Status Statistics page |
| `GET /orders/summary` | My Orders grid (a count per status) |
| `GET /orders` and `GET /orders?status=confirmed` | Orders list, with an optional status filter |
| `GET /orders/{id}` | Order details (merchant, customer, order and invoice history) |
| `GET /orders/{id}/remarks` | Remarks of an order |
| `POST /orders/{id}/remarks` | Add a remark |
| `GET /orders/{id}/tracking` | Route, parcel position and events for the map |
| `PATCH /orders/{id}/status` | Update an order status (example only, see section 5) |

Demo orders are `CFC0060300` to `CFC0060306`.

### Login details

- Any valid email and a password of at least 6 characters work, for example
  `merchant@parallax.lk` / `123456`. The mock does not check them.
- To see the error message for a wrong password, send the header
  `x-mock-response-code: 401` with the login request.

---

## 4. Run the app

```bash
git clone <this-repository-url>
cd parallax_orders
flutter pub get
```

### Firebase (needed for push notifications)

If `lib/firebase_options.dart` and `android/app/google-services.json` are already in the
repository, you can skip to "Run". To use your own Firebase project:

```bash
npm install -g firebase-tools
firebase login
dart pub global activate flutterfire_cli
flutterfire configure --platforms=android
```

Choose your Firebase project when asked. This creates both files.

### Run

```bash
flutter run
```

The first Android build takes several minutes.

### Android notes

- `minSdk` is 23 (a Firebase requirement).
- Core library desugaring is enabled in `android/app/build.gradle.kts`
  (required by `flutter_local_notifications`).
- `INTERNET` and `POST_NOTIFICATIONS` permissions are declared in `AndroidManifest.xml`.

---

## 5. Push notifications

The app subscribes to the Firebase topic `orders`. A message with the data
`{ orderId, status }` sent to that topic shows a system notification, and tapping it opens
the tracking screen of that order. It works with the app open, in the background, or
closed.

Postman's mock server only returns saved answers and cannot call Firebase, so the status
update is simulated by a small script, `tools/send_status_update.js`:

1. In the Firebase console open **Project settings, Service accounts, Generate new private
   key**. Save the file as `tools/service-account.json`. **Never commit this file**
   (it is in `.gitignore`).
2. Install and run:

```bash
cd tools
npm install firebase-admin
node send_status_update.js CFC0060300 delivered
```

The notification reads "Order CFC0060300 is now Delivered". Run it with the app open,
in the background and closed to see each case.

A Postman alternative is in `postman/parallax_fcm.postman_collection.json`. It calls the
Firebase `messages:send` API and needs a short-lived access token
(`gcloud auth print-access-token`).

---

## 6. Run the tests

```bash
flutter test
```

The tests cover the formatters, JSON models, the dashboard, orders and login
repositories (with a fake network, so no internet is needed), the cubits and the add
remark flow. For a coverage report run `flutter test --coverage`.

---

## 7. Walk through the app

1. **Login** with `merchant@parallax.lk` / `123456`.
2. **Dashboard** shows order, finance and status cards. Pull down to refresh the numbers.
   Tap **show details** to open Status Statistics and expand each status.
3. Open the **navigation drawer** (menu icon, top left), then tap **My Orders** (pull down to
   refresh the counts). Tap a
   tile such as **Confirmed** to see those orders (pull down to refresh the list too). Tap
   **Draft** to see the empty state.
4. Tap an **order** to open its details. Switch between **Order History**, **Invoice
   History** and **General Remark**. In General Remark tap **Add remark**.
5. Tap the **three dots** on an order: **Remarks** opens the remarks tab, **Track order**
   opens the map with the route. The parcel moves along the route every 2 seconds.
6. Tap the **download icon** on the orders list to save an Excel file.
7. Run the push script (section 5) to receive a notification.

---

## 8. Implementation approach

### Architecture

Feature-first folders. Each feature has `domain` (models and repository interfaces),
`data` (repository implementations that call the API) and `presentation` (pages, widgets
and cubits). Business logic never lives in widgets.

```
lib/
├── main.dart
├── core/
│   ├── di/              service locator setup
│   ├── network/         Dio client and the guarded() error helper
│   ├── state/           ViewState and LoadCubit shared by all screens
│   ├── router/          go_router routes
│   ├── notifications/   Firebase push handling
│   ├── theme/           colours, radius and app theme from the Figma file
│   ├── utils/           number and date formatting
│   └── widgets/         app bar, drawer, footer, avatar, view state builder
└── features/
    ├── auth/            login, forgot password
    ├── splash/
    ├── dashboard/       dashboard and status statistics
    └── orders/          my orders, orders list, details dialog, tracking, Excel export
```

### Key decisions

- **BLoC / Cubit.** `AuthBloc` handles login. Every "load from API" screen uses one
  `LoadCubit` and one `ViewState` (loading, loaded or failure), and a shared
  `ViewStateBuilder` widget shows the spinner, the error with a **Retry** button, or the
  data. This keeps the screens small and the behaviour the same everywhere.
- **Navigation.** `go_router` defines the routes. A shared `AppDrawer` (side menu) is used on
  the main pages. It lists Dashboard, My Orders and Status Statistics, highlights the current
  page and has a Logout button. Detail screens (orders list, tracking) are opened with `push`,
  so the back arrow returns to the previous page.
- **Pull to refresh.** The Dashboard, My Orders and the orders list use `RefreshIndicator`,
  which calls the same cubit `load()` method as the first load.
- **Error handling.** A Dio interceptor turns network problems into friendly messages
  (timeout, no internet). The `guarded()` helper turns every failure, including
  unexpected JSON, into an `AppException`, so the UI only ever shows a readable message.
- **Repository pattern.** The UI depends on repository interfaces, so the tests replace
  the network with a fake and the mock server could be replaced by a real API.
- **Design system.** Colours, corner radius and shadows are defined once in the theme from
  the Figma file. Reusable widgets (`AppTopBar`, `AppDrawer`, `PoweredByFooter`,
  `UserAvatar`) are shared between pages.
- **Timelines.** Order details and tracking use the `timeline_tile` package.
- **Excel export.** `excel` builds the `.xlsx`, and the system "Save as" dialog
  (`flutter_file_dialog`) lets the user choose where it goes, with no storage permission.
  A copy is stored in the Firestore collection `order_exports`.
- **Map.** `flutter_map` with OpenStreetMap tiles. See the limitations below.

### Dependencies (main ones)

`flutter_bloc`, `go_router`, `dio`, `get_it`, `flutter_secure_storage`, `timeline_tile`,
`flutter_map`, `latlong2`, `excel`, `flutter_file_dialog`, `firebase_core`,
`firebase_messaging`, `flutter_local_notifications`, `cloud_firestore`.

---

## 9. Challenges and limitations

### Challenges faced

- **The mock server does not store data.** Postman only returns saved examples. A remark
  added in the app is shown while the order is open but is gone after reopening it, and
  no order status can really change. I kept the app code the same as it would be for a
  real API, and documented this instead of adding fake local storage.
- **Status updates and notifications.** Because the mock cannot call Firebase, the
  "update an order status" step is a script that sends the push message.
- **Showing push notifications.** My first version showed the incoming message in a
  `SnackBar`. That was not suitable: a SnackBar only exists inside the running app, so
  nothing was shown when the app was in the background or closed, and it is not a real
  push notification. I moved to system notifications. Firebase shows them by itself when the
  app is in the background or closed, but not while the app is open on Android, so
  `flutter_local_notifications` shows the same notification in that case. Now the
  behaviour is the same in every app state, and tapping it opens the order.
- **Google Maps needs a billing account.** I used OpenStreetMap so the project runs
  without any API key. Swapping to Google Maps only means replacing the map widget.
- **Keeping the app and the mock in sync.** Paths and JSON field names had to match
  exactly on both sides. The tests check the endpoints that the repositories call.
- **Package and SDK versions.** `flutter_local_notifications` and the `firebase-admin`
  script both changed their APIs between versions, so the versions are pinned.

### Known limitations

- Remarks and order statuses are not saved by the mock server (see above).
- Tracking has no real GPS. The route is a fixed set of points from the mock server, and
  the parcel is moved along it by a timer to show how delivery would look.
- The Excel file contains the order number and status, which is all the list API returns.
- The Firestore copy of the Excel file is limited by the 1 MiB document size.
- Only Android is configured and tested.
- The notification bell and the **see more** button of Status Statistics are placeholders.
- Only unit tests are included. There are no widget or integration tests.