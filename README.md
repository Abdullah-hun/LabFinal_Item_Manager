# Lab Final — Beauty Products Manager

## App description
This Flutter app manages a list of beauty products. It reuses the Assignment 1 Profile screen and the catalog idea, then adds a complete CRUD workflow for products.

## Data option
**Option A — REST API.** The app uses the public DummyJSON Products test API:
- Base URL: `https://dummyjson.com`
- Read all: `GET /products?limit=100`
- Read one: `GET /products/{id}`
- Create: `POST /products/add`
- Update: `PUT /products/{id}`
- Delete: `DELETE /products/{id}`

All URL construction uses `Uri.parse(...)`. Network access is contained in `ItemService`; the UI uses the `Item` model and never passes raw JSON maps to widgets.

**Important API note:** DummyJSON is a demo/test API. It returns successful create/update/delete responses to demonstrate CRUD, but it does not permanently change its shared server database. The app keeps successful changes in a local in-memory overlay during the current session so the list, detail and form remain synchronized. After a full app restart, the shared API returns its original sample data. Use the instructor-approved API/server if permanent server-side item persistence is required.

## Architecture
- `lib/models/item.dart`: `Item` model with `fromJson` and `toJson`.
- `lib/services/item_service.dart`: HTTP requests for all four CRUD operations.
- `lib/state/items_store.dart`: shared `ChangeNotifier` state and refresh handling.
- `lib/screens/items_screen.dart`: product list with `FutureBuilder`, loading, error + Retry, empty state, list/grid display.
- `lib/screens/item_detail_screen.dart`: single product details, edit, and delete confirmation.
- `lib/screens/item_form_screen.dart`: validated create/edit form.
- `lib/screens/profile_screen.dart`: retained Profile screen from Assignment 1.
- `lib/main.dart`: app theme, bottom-tab navigation, and persisted theme setting.

## Local persistence
The selected setting is the theme mode (`light` or `dark`). It is saved using `shared_preferences` and restored on app launch. Reads and writes are wrapped in `try/catch`; the app falls back to the system theme if preferences are unavailable.

## Run the app
1. Install Flutter SDK and Android Studio (or VS Code with Flutter extensions).
2. Extract the project ZIP.
3. Open the extracted `LabFinal_Item_Manager` folder.
4. Run:
   ```bash
   flutter pub get
   flutter run

   ## Screenshots

### Products list
![Products list](screenshots/list.png)

### Product form
![Product form](screenshots/form.png)

### Product details
![Product details](screenshots/detail.png)

### Loading or error state
![Loading or error state](screenshots/loading-or-error.png)

### Empty state
![Empty state](screenshots/empty.png)