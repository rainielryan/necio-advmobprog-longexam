# yourspace (NECIO ADVMOBPROG Long Exam)

A Flutter Facebook-style social app that uses [DummyJSON](https://dummyjson.com/) for users, posts, and comments.

## How models, services, and screens work together

The app is split into three layers. Data moves in one direction:

**API (DummyJSON) → Models → Services → Screens (UI)**

### 1. Models (`lib/models/`)

Models are Dart classes that match the JSON from DummyJSON.

- `user.dart` — logged-in user (id, name, username, image, tokens)
- `post.dart` — a post (id, userId, title, body, likes)
- `comment.dart` — a comment and its nested `CommentUser`

Each model has:

- `fromJson()` — turns API JSON into an object the app can use
- `toJson()` — turns the object back into JSON (needed to save the user in `shared_preferences`)

Screens never parse raw JSON. They only receive `User`, `Post`, and `Comment` objects.

### 2. Services (`lib/services/`)

Services talk to the internet and to local storage. Screens call services; services return models.

- `user_service.dart`
  - `POST /auth/login` to sign in
  - saves / loads / clears the user with `shared_preferences`
- `post_service.dart`
  - `GET /posts` for the newsfeed
  - `GET /posts/user/{userId}` for Profile posts
- `comment_service.dart`
  - `GET /comments/post/{postId}` to load comments
  - `POST /comments/add` to add a comment

Example flow for login:

1. `LogInScreen` calls `UserService.login(username, password)`
2. The service sends the request to DummyJSON
3. The JSON response is converted with `User.fromJson()`
4. The `User` is saved locally
5. The screen navigates to Home

### 3. Screens (`lib/screens/`)

Screens are the UI. They call services, then display the models.

| Screen | Uses | What it shows |
|---|---|---|
| `splash_screen.dart` | `UserService` | Checks if a session exists, then goes to Home or Login |
| `login_screen.dart` | `UserService` + `User` | Sign in (Enhancement 1) |
| `newsfeed_screen.dart` | `PostService` + `UserService` | DummyJSON posts on the feed |
| `profile_screen.dart` | `UserService` + `PostService` | Posts for the logged-in `userId` (Enhancement 2) |
| `settings_screen.dart` | `UserService` + `ThemeProvider` | Dark mode + Sign Out (Enhancement 2) |
| `detail_screen.dart` | `CommentService` + `UserService` | Comments, like, add comment (Enhancement 3) |

`PostCard` (`lib/widgets/post_card.dart`) sits between the feed/profile and `DetailScreen`. Tapping a post passes the `postId` so comments can be loaded for that post.

### Full example: opening comments

1. **Screen:** user taps a post on the newsfeed or profile
2. **Screen:** `DetailScreen` receives `postId`
3. **Service:** `CommentService.getCommentsByPost(postId)` calls DummyJSON
4. **Model:** each JSON item becomes a `Comment` through `Comment.fromJson()`
5. **Screen:** the comment list is built from those `Comment` objects
6. Adding a comment repeats the same path with `addComment()`, then the new `Comment` is inserted into the list

### Providers

`lib/providers/theme_provider.dart` is not an API service. It only saves the dark/light preference with `shared_preferences` and tells `MaterialApp` which theme to use.

## Enhancements

1. **Auth + splash** — DummyJSON login, save user, route to Home or Login
2. **Profile posts + settings** — posts by `userId`, dark mode, Sign Out
3. **Comments + likes** — comments per post, clickable like, add comment

## How to run

```bash
flutter pub get
flutter run
```

Test login (DummyJSON): `emilys` / `emilyspass`
