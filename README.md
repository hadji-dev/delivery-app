# QuickDelivery

A food delivery app for Android, built with Flutter and Firebase.

- **Customers** sign up, pick restaurants, fill carts, place orders,
  and follow them live (status + driver position on a map).
- **Drivers** see waiting orders, accept one, move it through the
  statuses and share their GPS position while delivering.
- **Admins** add/delete restaurants and their dishes, and add/remove
  drivers, from inside the app.

Firebase project: `delivery-app-5423e`.

## Making an account admin (once, in the Firebase console)

Nobody can become admin from the app. To make an admin:

1. **Create the login** (skip if the account already exists):
   Firebase console → **Authentication** → **Users** → **Add user**.
2. **Mark it as admin:** Firebase console → **Firestore Database** →
   **Start collection** `admins` (first time only; afterwards
   **Add document** inside `admins`) → **Auto-ID** → two fields, both of
   type *string*:

   | Field   | Value                         |
   |---------|-------------------------------|
   | `email` | the account's email, in lower case |
   | `name`  | the admin's name              |

When this account logs in, the app opens the **Admin** screens.

## What the admin does in the app

- **Restaurants tab:** `+ Restaurant` to add one (with a photo from the
  phone's gallery), 🗑️ to delete one, tap a restaurant to add/delete its
  dishes (also with a photo). When the list is empty, a button loads the
  4 sample restaurants from
  [lib/data/restaurants.dart](lib/data/restaurants.dart); at the bottom
  of the list, "Reset to the sample restaurants" replaces everything with
  them. Changes appear on every customer's phone immediately.

  **Photos:** the samples use photo links from TheMealDB (free food
  photos). Photos picked by the admin are shrunk (max 500 px) and saved
  as base64 text inside the Firestore document, because Firebase Storage
  needs the paid plan. Fine for a demo; a real app would use Storage.
- **Drivers tab:** `+ Driver` (name, email, password) creates the
  driver's login and gives them the driver interface. Removing a driver
  takes away driver access; their login stays in Firebase Authentication
  (the free Firebase plan doesn't let an app delete someone else's
  account), delete it there if needed.

> Passwords are only stored in Firebase Authentication, never in
> Firestore: with test-mode rules anyone could read the database.

## Firestore data

| Collection    | One document is…                                         |
|---------------|----------------------------------------------------------|
| `users`       | a customer profile (name, email, saved delivery location: `deliveryAddress`, `deliveryLat`, `deliveryLng`), id = the user's uid |
| `drivers`     | a driver (`email`, `name`), added by the admin           |
| `admins`      | an admin (`email`, `name`), added in the Firebase console |
| `restaurants` | a restaurant (name, emoji, tagline, rating, deliveryTime) and its `menu` (list of dishes: id, name, price, emoji, category) |
| `orders`      | an order: customer, restaurant, items, total, address, status, driver + driver position |

On login the app checks `admins`, then `drivers`; anyone else is a
customer.

A customer can fill carts from several restaurants at once; each
restaurant's cart becomes its own order (one pickup per driver).
The delivery location is picked on a map, and the readable address is
looked up with OpenStreetMap's Nominatim service.

Order status goes: `pending` → `accepted` → `picked_up` → `on_the_way`
→ `delivered`.

**Firestore rules:** the database is in *test mode*, which stops working
on **14 Nov 2026**. After that, update the date in Firestore → Rules.
Test mode also means anyone with the app could technically edit any
data, which is fine for a demo but not for a real launch.

## Code organisation (`lib/`)

| Folder / file | What's inside |
|---------------|---------------|
| `main.dart` | Starts Firebase; `AuthGate` shows login, customer, driver or admin screens |
| `data/` | The 10 sample restaurants (loaded into Firestore by the admin) |
| `models/` | Data classes: `Product`, `Restaurant`, `DeliveryOrder` |
| `services/` | Login & profile (`auth_service`), orders, restaurants, drivers, cart, GPS, address lookup |
| `screens/` | Login & sign-up, profile, `customer/`, `driver/` and `admin/` screens |
| `widgets/` | The OpenStreetMap map, order status widgets, dialogs |

## Running it

```
flutter pub get
flutter run
```

Or, to install the last built version on a USB-connected phone,
double-click `install_on_phone.bat`.
