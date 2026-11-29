# GymPass – Gym Management System

CC 105 Final Project. Android app (Flutter + Dart) where gym members check their
membership, book classes and check in at the front desk with a personal QR code.

Firebase services used (Spark plan only): **Firebase Authentication** and **Cloud Firestore**.
Not integrated: Cloud Messaging and Crashlytics (Later), Cloud Storage and Google Analytics (Skip).

> First time? Follow **[SETUP.md](SETUP.md)** to connect Firebase. Until you do,
> the app opens on a "Firebase is not connected" screen.

## Screens

| Screen | Who | What it does |
| --- | --- | --- |
| Login / Register | everyone | Email + password. New accounts are members with a 7-day Trial plan. |
| Home | members | Membership card: name, plan, expiry date, Active/Expired, personal QR code. |
| Classes | members, staff | Upcoming classes with live slot counts. Members Book / Cancel. Staff add classes. |
| Scan | staff only | Camera with scanning frame → member preview → Confirm check-in. |
| History | members, staff | Members: own gym visits and class bookings. Staff: latest check-ins. |

Bottom navigation: members see **Home, Classes, History**; staff see **Scan, Classes, History**.
The account button (top right) shows the profile and **Log out**.

## Project structure (component-based)

```
lib/
  main.dart                 starts Firebase, shows setup screen if it is missing
  app.dart                  creates services + providers, MaterialApp
  firebase_options.dart     PLACEHOLDER until `flutterfire configure` replaces it
  core/
    constants/              collection names, roles, trial length, limits
    errors/                 AppException (user-friendly error)
    utils/                  validators, date formatting, QR payload
  theme/                    colors, spacing, Material theme
  models/                   AppUser, Membership, GymClass, Booking, Checkin
  services/                 Firebase access only (auth, users, classes, check-ins)
  providers/                state: AuthProvider, BookingProvider, ScanProvider
  routes/                   named routes
  ui/
    atoms/                  AppButton, StatusBadge, InitialsAvatar, AppLoader, SectionTitle
    molecules/              AppTextField, InfoRow, ClassCard, HistoryTile, MessageView, StreamView, NoticeBanner
    organisms/              LoginForm, RegisterForm, MembershipCard, QrScannerView,
                            MemberPreviewCard, ScanResultCard, AddClassForm, AccountSheet
    templates/              AuthTemplate, PageTemplate
    pages/                  AuthGate, Login, Register, MainShell, Home, Classes, Scan,
                            History, AddClass, SetupRequired
test/
  unit/                     validators, models, providers (with fake services)
  widget/                   forms, class card, membership card, member preview
firestore.rules             security rules
firestore.indexes.json      composite indexes for History and Scan
```

Data flow: **page → provider → service → Firestore**. Pages never call Firebase directly.

## Firestore data model

| Path | Fields | Written by |
| --- | --- | --- |
| `users/{uid}` | fullName, email, role (`member`/`staff`), createdAt | the user at registration (role is always `member`) |
| `memberships/{uid}` | plan, startedAt, expiresAt | the user once (Trial only); renewals by admin in the console |
| `classes/{classId}` | name, instructor, startsAt, durationMinutes, capacity, bookedCount, createdAt | staff (create); members change `bookedCount` only through a booking |
| `bookings/{classId}_{uid}` | classId, uid, memberName, className, instructor, classStartsAt, status (`booked`/`cancelled`), updatedAt | the member |
| `checkins/{autoId}` | uid, memberName, plan, staffUid, staffName, checkedInAt | staff |

**No duplicate bookings:** the booking id is `classId_uid`, so one member has at most one
booking per class. **No overbooking:** Book and Cancel run in a Firestore transaction that
changes the booking and `bookedCount` together, and the rules reject any `bookedCount` change
that does not match a booking change or goes above `capacity`.

The member QR code contains only `gympass:<uid>`; staff look the member up in Firestore.

## Commands

```bash
flutter pub get
flutter analyze
flutter test
flutter run            # with an Android phone or emulator connected
flutter build apk      # release APK (signed with debug keys for now)
```
