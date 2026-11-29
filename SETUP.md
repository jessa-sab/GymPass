# Connecting GymPass to Firebase

The code is complete, but it is **not connected to a Firebase project yet**. These steps need
your Google account, so they must be done by a group member. Everything stays on the free
**Spark** plan.

## 1. Create the Firebase project

1. Open <https://console.firebase.google.com> → **Add project** (e.g. `gympass-cc105`).
   You can turn Google Analytics **off** (the plan says Skip).
2. **Build → Authentication → Get started → Sign-in method → Email/Password → Enable.**
3. **Build → Firestore Database → Create database** → location **asia-southeast1 (Singapore)**
   → start in **production mode**.

## 2. Connect the app

### Option A – manual, no command line (recommended)

1. Firebase console → ⚙ **Project settings** → **Your apps** → Android icon.
2. Android package name: **`com.cc105.gympass`** (must match exactly). Nickname: `GymPass`.
   Skip the SHA-1. Click **Register app**.
3. Download **`google-services.json`** and put it in **`app/android/app/`**
   (next to `build.gradle.kts`). Skip the console's "Add Firebase SDK" steps; the
   project is already set up for them.
4. Rebuild: `flutter clean` then `flutter run`.

### Option B – FlutterFire CLI

Install the tools once (needs Node.js for the Firebase CLI):

```bash
npm install -g firebase-tools
dart pub global activate flutterfire_cli
firebase login
```

Then, inside the `app/` folder:

```bash
flutterfire configure --project=<your-project-id> --platforms=android
```

Use Android package name **`com.cc105.gympass`** if asked. This replaces
`lib/firebase_options.dart` (currently a placeholder) and adds
`android/app/google-services.json`.

## 3. Deploy the security rules and indexes

Still inside `app/`:

```bash
firebase use <your-project-id>
firebase deploy --only firestore:rules,firestore:indexes
```

No CLI? Paste `firestore.rules` into **Firestore → Rules → Publish**, and create the two
indexes from `firestore.indexes.json` under **Firestore → Indexes → Composite**:

| Collection | Fields |
| --- | --- |
| `bookings` | `uid` Ascending, `classStartsAt` Descending |
| `checkins` | `uid` Ascending, `checkedInAt` Descending |

(If an index is missing, the app shows "missing index" and the debug console prints a link that
creates it in one click.)

## 4. Create a staff account

The app never lets anyone pick the staff role (security). To make a staff account:

1. Register normally in the app (e.g. `staff@gympass.test`).
2. In **Firestore → users → (that user's uid)**, change `role` from `member` to `staff`.
3. The app switches to the staff tabs (Scan, Classes, History) right away.

## 5. Change or renew a membership plan

New members get a **7-day Trial**. To give a real plan, edit **Firestore → memberships →
(uid)**: set `plan` (e.g. `Monthly`) and `expiresAt` (a timestamp). To test the *Expired*
state, set `expiresAt` to a past date.

## 6. Run it

```bash
flutter run        # Android phone with USB debugging, or an emulator
```

Suggested demo: staff adds a class → member books it (slot count drops on both phones) →
member cancels (slot count goes back up) → member opens Home → staff scans the QR → Confirm
check-in → member sees the visit under History.
