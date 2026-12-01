# QuickDelivery

A food delivery app for Android, built with **Flutter** and **Firebase**,
with three roles: customers, drivers and admins.

## Features

**Customers**
- Sign up / log in with email and password.
- Browse restaurants and their menus (grouped by category).
- Fill carts from several restaurants at once: each restaurant's cart
  becomes its own order (one pickup per driver).
- Pick the delivery location on a map; the readable address is looked
  up automatically (OpenStreetMap Nominatim).
- Follow each order live: status + the driver's position on a map.
- Profile: change name, delivery location and password.

**Drivers**
- See the orders waiting for a driver and accept one (two drivers can't
  take the same order).
- Move the order through the statuses and share their GPS position
  while delivering.

**Admins**
- Add / delete restaurants and their dishes, with photos from the
  phone's gallery.
- Load or reset the 4 sample restaurants.
- Add / remove drivers.

Order status: `pending` → `accepted` → `picked_up` → `on_the_way` →
`delivered`.

## Tech stack

| Part | Used for |
|------|----------|
| Flutter (Dart) | The Android app |
| Firebase Authentication | Email + password login |
| Cloud Firestore | Database, live updates (`snapshots()` + `StreamBuilder`) |
| Firestore security rules | Who can read / write what ([firestore.rules](firestore.rules)) |
| `flutter_map` + OpenStreetMap | Maps (no Google Maps key needed) |
| Nominatim (OpenStreetMap) | Turning a map pin into an address |
| `geolocator` | The phone's GPS position |
| `image_picker` | Choosing photos (admin) |

Everything runs on the **free Firebase plan** (no Cloud Functions, no
Storage).

## Getting started

### 1. Requirements
- Flutter SDK (Dart `^3.13`) and Android Studio / the Android SDK.
- An Android phone or emulator.

### 2. Firebase project
The repo is configured for the Firebase project `delivery-app-5423e`
(`lib/firebase_options.dart`, `android/app/google-services.json`).
These files only identify the project; they are not secret. The data is
protected by the security rules.

To use **your own** Firebase project instead:
1. Create a project in the [Firebase console](https://console.firebase.google.com/).
2. Enable **Authentication → Email/Password** and create a
   **Firestore Database**.
3. Run `flutterfire configure` in this folder: it regenerates
   `firebase_options.dart` and `google-services.json`.

### 3. Security rules
Publish [firestore.rules](firestore.rules): paste the file into
Firebase console → **Firestore → Rules → Publish**, or run:

```
firebase deploy --only firestore:rules
```

### 4. Run the app
```
flutter pub get
flutter run
```

Or, to install the last built version on a USB-connected phone,
double-click `install_on_phone.bat` (Windows).

### 5. Create the first admin
Nobody can become admin from the app. In the Firebase console:

1. **Create the login** (skip if the account already exists):
   **Authentication → Users → Add user**.
2. **Mark it as admin:** **Firestore Database** → collection `admins` →
   **Add document** → **Document ID = the email in lower case**
   (not Auto-ID: the security rules need it) → two *string* fields:

   | Field   | Value                              |
   |---------|------------------------------------|
   | `email` | the account's email, in lower case |
   | `name`  | the admin's name                   |

When this account logs in, the app opens the **Admin** screens. From
there, the admin loads the sample restaurants and adds drivers.

## Roles and security

On login the app checks `admins`, then `drivers`; anyone else is a
customer. The same roles are enforced on the server by
[firestore.rules](firestore.rules):

| Role | Can |
|------|-----|
| Customer | Read/edit only their own profile; create orders for themselves; read only their own orders |
| Driver | Read waiting orders and their own deliveries; accept a waiting order; move their order one status forward; share their position |
| Admin | Edit restaurants and dishes; add/remove drivers; read and delete any order |

Admin and driver documents use the **lower-case email as their document
ID**: that's how the rules recognise the role. The app does this
automatically when an admin adds a driver.

Passwords are only stored in Firebase Authentication, never in
Firestore.

## Firestore data

| Collection | One document is… | Document ID |
|------------|------------------|-------------|
| `users` | a customer profile: `name`, `email`, delivery location (`deliveryAddress`, `deliveryLat`, `deliveryLng`) | the user's uid |
| `drivers` | a driver: `email`, `name` (added by an admin) | the email, lower case |
| `admins` | an admin: `email`, `name` (added in the console) | the email, lower case |
| `restaurants` | a restaurant: `name`, `image`, `tagline`, `rating`, `deliveryTime` and its `menu` (list of dishes: `id`, `name`, `price`, `image`, `category`) | auto / sample id |
| `orders` | an order: customer, restaurant, items, total, address + location, `status`, `createdAt`, driver + driver position | auto |

**Photos:** the sample restaurants use photo links from TheMealDB.
Photos chosen by the admin are shrunk (max 500 px) and saved as base64
text inside the Firestore document, because Firebase Storage needs the
paid plan.

## Code organisation (`lib/`)

| Folder / file | What's inside |
|---------------|---------------|
| `main.dart` | Starts Firebase; `AuthGate` shows the login, customer, driver or admin screens |
| `firebase_options.dart` | Firebase project settings (generated by FlutterFire) |
| `data/` | The 4 sample restaurants |
| `models/` | Data classes: `Product`, `Restaurant`, `DeliveryOrder`, `OrderStatus` |
| `services/` | Login & profile (`auth_service`), orders, restaurants, drivers, cart, GPS, address lookup, image picking |
| `screens/` | Login, sign-up, profile, and the `customer/`, `driver/` and `admin/` screens |
| `widgets/` | The OpenStreetMap map, order status widgets, dialogs, image display |

## Known limitations

- **Removing a driver** takes away driver access, but their login stays
  in Firebase Authentication (the free plan doesn't let an app delete
  someone else's account). Delete it in the console if needed.
- **Adding a driver with an email that already has an account** makes
  that existing account a driver and keeps its password. Only add
  emails you trust.
- Photos are stored in Firestore (base64) instead of Firebase Storage.
- Android only (iOS / web are not configured).
