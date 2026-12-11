# Parallax Orders (Flutter)

Merchant app to track shipping progress of customer orders.

## Setup
1. `flutter create .` (once, to generate android/ios folders if missing)
2. `flutter pub get`
3. Set your Postman Mock Server URL in `lib/core/config/app_config.dart`
4. `flutter run`

## Mock server (Postman)
### POST /auth/login
Request: `{ "email": "demo@merchant.com", "password": "123456" }`

Response 200:
```json
{ "token": "mock-jwt-token", "user": { "id": "1", "name": "Demo Merchant", "email": "demo@merchant.com" } }
```
Add a second example with status 401 and body `{ "message": "Invalid credentials" }` to test the error state.

## Architecture
Feature-first, Bloc for state management, get_it for DI, go_router for navigation, dio for networking.

## Progress
| Feature | Status |
|---|---|
| Splash / loading | Done |
| Login (Bloc, validation, errors) | Done |
| Dashboard | Not started |
| Orders, remarks, Excel export | Not started |
| Tracking map | Not started |
| Push notifications | Not started |
| Unit tests | Auth bloc only |
