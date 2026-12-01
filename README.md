# MyAnime

A small Flutter app for browsing anime from Kitsu. Create an account on the
device, search and filter the list, and keep a separate favourites list for
each username.

## Run it

```sh
flutter pub get
flutter run
```

The app uses Dio, go_router, and shared_preferences. Passwords are stored in
shared_preferences only as a course exercise; this is not safe authentication
for a real app.

## What's covered

- Safe anime parsing, fallback text and images, and readable API errors.
- One Dio client, sparse fields, 20-item pages, retry, and pull-to-refresh.
- Search and upcoming anime filters.
- Local accounts and favourites, with a single batched Kitsu request for the
  saved anime IDs.
- Home and Favourites are separate GoRouter pages (no ShellRoute).

## A6: release build and internet permission

The main Android manifest did not declare `android.permission.INTERNET`. The
debug manifest had that permission, which is why the debug app could make
requests; release builds do not include the debug manifest. The permission is
now in `android/app/src/main/AndroidManifest.xml`, so it is included in release
builds too.

Build an APK with:

```sh
flutter build apk
```

I could not run Flutter or produce an APK in the current workspace because the
Flutter SDK is not installed here. Kitsu also returned Cloudflare HTTP 403
responses to the REST Client requests in this environment, so live API loading
still needs to be checked on a device with access to Kitsu.

## Screenshots and recording

Capture the Login, Home, and Favourites screens and save them in
`screenshots/login.png`, `screenshots/home.png`, and
`screenshots/favourites.png`. Add the 1–2 minute screen recording as
`screenshots/demo.mp4`. The recording should show offline retry, upcoming
anime fallbacks, an empty search, and two accounts with different favourites.

These media files could not be captured in this workspace because there is no
Flutter SDK or running emulator.

## Part C: what happens to Home?

### 1. Test 1 (`context.go`)

`go` replaces the current route instead of keeping Home underneath Favourites.
Going back to `/home` creates a new Home page, which reads the saved favourite
IDs again. The console prints `Home: initState` again for that new page.

### 2. Test 2 (`context.push` and pop)

Before the fix, `push` kept the existing Home page alive underneath Favourites.
Removing a favourite changed the saved list, but Home still had its old local
set of IDs, so its heart stayed filled. The console did not print another
`Home: initState` because that Home page was never rebuilt from scratch.

### 3. Which screen had the current favourites?

Favourites had the current list because it reloaded the saved IDs when it
opened. Home was showing its old in-memory copy of the IDs.
The stored preferences were correct; only Home's displayed state was stale.

### 4. How was Test 2 fixed?

Home waits for the pushed Favourites page to close, then reloads the IDs and
calls `setState`. The heart is correct when Home appears again, including when
the system back button is used. It is a little awkward because Home has to know
when another screen might have changed its data.

### 5. Would that fix work for ten screens?

Not very well. Each screen would need its own callback or reload rule, and it
would be easy to forget one. With more screens this repeated coordination
becomes hard to maintain, which is the problem the next state-management
section will address.
