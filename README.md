# QuickDelivery

A food delivery app for Android, built with Flutter and Firebase.

- **Customers** sign up, pick a restaurant, fill a cart, place an order,
  and follow it live (status + driver position on a map).
- **Drivers** see waiting orders, accept one, move it through the
  statuses and share their GPS position while delivering.

Firebase project: `delivery-app-5423e`.

## Adding a driver (done by hand by the admin)

Drivers cannot sign up in the app. To add one:

1. **Create the login.** Firebase console → **Authentication** → **Users**
   → **Add user**. Enter the driver's email and a password (6+ characters).
2. **Mark the account as a driver.** Firebase console →
   **Firestore Database** → collection **`drivers`** (create it the first
   time with **Start collection**) → **Add document** → keep the
   auto-generated ID and add two fields, both of type *string*:

   | Field   | Value                          |
   |---------|--------------------------------|
   | `email` | the same email, in lower case  |
   | `name`  | the driver's name, e.g. `Sami` |

When this person logs in, the app finds their email in `drivers` and
opens the driver interface. Everyone else gets the customer interface.

To remove a driver, delete their document in `drivers` (they become a
normal customer) and/or delete the user in Authentication (they can't
log in anymore).

> Passwords are only stored in Firebase Authentication, never in
> Firestore: with test-mode rules anyone could read the database.

## Firestore data

| Collection | One document is…                                         |
|------------|----------------------------------------------------------|
| `users`    | a customer profile (name, email, saved delivery location: `deliveryAddress`, `deliveryLat`, `deliveryLng`), id = the user's uid |
| `drivers`  | a driver (email, name), added by hand                    |
| `orders`   | an order: customer, restaurant, items, total, address, status, driver + driver position |

A customer can fill carts from several restaurants at once; each
restaurant's cart becomes its own order (one pickup per driver).
The delivery location is picked on a map, and the readable address is
looked up with OpenStreetMap's Nominatim service.

Order status goes: `pending` → `accepted` → `picked_up` → `on_the_way`
→ `delivered`.

Restaurants and menus are not in Firestore: they are written in
[lib/data/restaurants.dart](lib/data/restaurants.dart). Copy a block
there to add a restaurant.

**Firestore rules:** the database is in *test mode*, which stops working
on **14 Nov 2026**. After that, update the date in Firestore → Rules.

## Code organisation (`lib/`)

| Folder / file | What's inside |
|---------------|---------------|
| `main.dart` | Starts Firebase; `AuthGate` shows login, customer or driver screens |
| `data/` | The hard-coded restaurants and their menus |
| `models/` | Data classes: `Product`, `Restaurant`, `DeliveryOrder` |
| `services/` | Login (`auth_service`), orders in Firestore (`order_service`), cart, GPS |
| `screens/` | Login & sign-up, `customer/` screens, `driver/` screens |
| `widgets/` | The OpenStreetMap map and the order status widgets |

## Running it

```
flutter pub get
flutter run
```
