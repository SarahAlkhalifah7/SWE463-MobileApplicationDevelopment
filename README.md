# Taskarro 🌟

SWE463 – Mobile Application Development · Group 2

Taskarro is a task and reward app for families, built with Flutter.

**Problem:** Children often lose motivation to do daily tasks like homework or cleaning their room, and parents end up giving the same reminders every day.

**Solution:** Parents create tasks and rewards for each child. Children open the app with a 4-digit code, complete their tasks, earn stars, keep a daily streak, and work towards rewards chosen by their parents.

| Member | Student ID | Main part |
|---|---|---|
| Batool Alawami | 202160170 | Accounts and parent side |
| Ola Alhodar | 202283060 | Tasks and rewards |
| Sarah Alkhalifa | 202276880 | Child side |

- Repository: https://github.com/SarahAlkhalifah7/SWE463-MobileApplicationDevelopment
- Final version: Git tag `final-submission`

---

## Features

### Essential features

| Feature | Status |
|---|---|
| Parent sign up and login (with email and password validation) | Completed |
| Multiple child profiles per parent, each with a unique 4-digit code | Completed |
| Add, edit, and delete children | Completed |
| Create, edit, delete, and prioritize tasks | Completed |
| Task due date and time, and repeating tasks (daily, weekly, or custom days) | Completed |
| Child logs in with the access code and completes tasks to earn stars | Completed |
| Parent-defined rewards with a star cost; parent gives the reward when the child has enough stars | Completed |
| Character and reward progress (reward journey) | Completed |
| Separate Parent Mode and Child Mode | Completed |

### Optional features

| Feature | Status |
|---|---|
| Daily streak | Completed |
| Weekly challenge with a parent-defined weekly reward | Completed |
| Parent progress view for each child | Completed |
| Achievement badges | Completed |
| Child profile where the child chooses their character | Completed |
| Profile photo for a child (camera or gallery) | Completed |
| Cloud sync between devices | Not completed (see Known limitations) |

---

## Screenshots

Screenshots of the final app (Android emulator and iPhone), following the main flow: the parent sets up the family, creates tasks and rewards, the child completes the tasks, and the parent gives the reward.

### Parent Mode: accounts and children

| Welcome | Sign up validation | Parent dashboard |
|:---:|:---:|:---:|
| <img src="docs/screenshots/01-welcome.png" width="220" alt="Welcome screen with Parent Mode and Child Mode"> | <img src="docs/screenshots/02-signup-email-validation.png" width="220" alt="Sign up rejects an invalid email"> | <img src="docs/screenshots/03-parent-dashboard.png" width="220" alt="Parent dashboard with two children"> |

| Parent profile | Edit child |
|:---:|:---:|
| <img src="docs/screenshots/11-parent-profile.png" width="220" alt="Parent profile with account details and children"> | <img src="docs/screenshots/12-edit-child.png" width="220" alt="Edit child with access code and Delete Child"> |

### Parent Mode: tasks and rewards

| Add task | Task list | Rewards |
|:---:|:---:|:---:|
| <img src="docs/screenshots/04-add-task.png" width="220" alt="Add Task form with priority, due date and time"> | <img src="docs/screenshots/05-task-list.png" width="220" alt="Task list with priorities and a daily task"> | <img src="docs/screenshots/06-rewards.png" width="220" alt="Rewards with weekly reward and star reward"> |

| Weekly challenge reward | Give reward | Reward given |
|:---:|:---:|:---:|
| <img src="docs/screenshots/07-weekly-reward.png" width="220" alt="Adding a weekly challenge reward"> | <img src="docs/screenshots/09-give-reward.png" width="220" alt="Confirmation before giving a reward"> | <img src="docs/screenshots/10-reward-given.png" width="220" alt="Stars go to 0 and the reward shows Given"> |

### Child Mode

| Child home | Reward journey | Weekly challenge |
|:---:|:---:|:---:|
| <img src="docs/screenshots/08-child-home.png" width="220" alt="Child home after completing tasks"> | <img src="docs/screenshots/13-child-progress.png" width="220" alt="Child reward progress and streak"> | <img src="docs/screenshots/14-child-challenges.png" width="220" alt="Weekly challenge progress"> |

| Badges | Child profile |
|:---:|:---:|
| <img src="docs/screenshots/15-child-badges.png" width="220" alt="Unlocked and locked badges"> | <img src="docs/screenshots/16-child-profile.png" width="220" alt="Child profile with stats and character choice"> |

---:|:---:|:---:|
| <img src="docs/screenshots/01-welcome.png" width="220" alt="Welcome screen with Parent Mode and Child Mode"> | <img src="docs/screenshots/02-signup-email-validation.png" width="220" alt="Sign up rejects an invalid email"> | <img src="docs/screenshots/03-parent-dashboard.png" width="220" alt="Parent dashboard with two children"> |

| Add task | Task list | Rewards |
|:---:|:---:|:---:|
| <img src="docs/screenshots/04-add-task.png" width="220" alt="Add Task form with priority, due date and time"> | <img src="docs/screenshots/05-task-list.png" width="220" alt="Task list with priorities and a daily task"> | <img src="docs/screenshots/06-rewards.png" width="220" alt="Rewards with weekly reward and star reward"> |

| Weekly challenge reward | Child home | Give reward |
|:---:|:---:|:---:|
| <img src="docs/screenshots/07-weekly-reward.png" width="220" alt="Adding a weekly challenge reward"> | <img src="docs/screenshots/08-child-home.png" width="220" alt="Child home after completing tasks"> | <img src="docs/screenshots/09-give-reward.png" width="220" alt="Confirmation before giving a reward"> |

| Reward given |
|:---:|
| <img src="docs/screenshots/10-reward-given.png" width="220" alt="Stars go to 0 and the reward shows Given"> |

---

## Setup and run

**Requirements**

- Flutter 3.50 or newer (Dart 3.13 or newer)
- An Android emulator or device (also tested on iPhone)

No API keys, environment variables, or other configuration are needed. All data is stored on the device.

**Run the app**

```bash
cd taskarro
flutter pub get
flutter run
```

To run on a specific device, use `flutter devices` to see its id, then `flutter run -d <device-id>`.

**Build the release APK**

```bash
cd taskarro
flutter build apk --release
```

The APK is created at `taskarro/build/app/outputs/flutter-apk/app-release.apk`.

---

## Packages

| Package | Why we use it | License |
|---|---|---|
| [shared_preferences](https://pub.dev/packages/shared_preferences) | Saves parent accounts, children, tasks, and rewards on the device | BSD-3-Clause |
| [image_picker](https://pub.dev/packages/image_picker) | Lets the parent take or choose a profile photo for a child | BSD-3-Clause (includes aFileChooser under Apache-2.0) |
| flutter_test (dev) | Automated widget and unit tests | BSD-3-Clause |
| flutter_lints (dev) | Recommended lint rules for `flutter analyze` | BSD-3-Clause |

---

## How it works

### Project structure

```text
taskarro/
├── lib/
│   ├── main.dart
│   ├── models/        Parent, Child, Task, Reward (with JSON conversion)
│   ├── screens/       All parent and child screens
│   ├── services/      Saving data and shared logic
│   ├── widgets/       Reusable widgets (load error view)
│   └── utils/         Form validators
└── test/              Unit and widget tests
```

### Data and persistence

- All data is saved locally with **SharedPreferences** as JSON strings: parent accounts with their children, tasks, and rewards.
- Tasks and rewards are linked to a child by the child's **access code**. This lets Child Mode find the child's data with only the code.
- Each task keeps a **completion history**. Repeating tasks become pending again on their next scheduled day, and the history keeps the stars already earned.
- **Stars are not stored as a number.** They are calculated from the completion history minus the stars spent on given rewards, so the total always matches the saved data.
- If saving fails, the storage classes throw a `StorageException`, and the screens show a message instead of failing silently.

### Services

| Service | Responsibility |
|---|---|
| AccountStorage | Parent accounts and children |
| TaskStorage | Tasks, and resetting repeating tasks on their next day |
| RewardStorage | Rewards, the next star reward, and the weekly reward |
| StarService | Earned and available stars |
| StreakService | Days in a row with at least one completed task |
| ChallengeService | Days completed this week for the weekly challenge |
| ChildService | Deleting a child with all their data, and changing the child's character |

### State management

- Each screen is a `StatefulWidget` and uses `setState` for its own state (selected tab, filters, form input, loading and error states).
- `FutureBuilder` is used on the dashboard where values load from storage.
- Shared data (tasks, rewards, stars, streaks) always comes from the services. Every screen loads it from storage when it opens, so the parent and child screens always show the same values.
- In Phase 2 we planned to use Provider. During development we found that loading from the shared services kept all screens in sync without a global state layer, so we kept the simpler approach.

### Navigation

- The Welcome screen opens Parent Mode (login) or Child Mode (code login).
- Each mode has a bottom navigation bar:
  - Parent: Home, Tasks, Rewards, Profile
  - Child: Home, Progress, Challenges, Badges, Profile
- Forms (Add/Edit Task, Edit Child) open as new pages and return a result. Reward forms and confirmations open as dialogs.

### Changes from the Phase 2 design

- State management uses setState and services instead of Provider (see above).
- The child's Profile tab is simpler than the Figma design: character choice, stats, and exit. There are no sound settings.
- The child's character can be set by the parent (when adding the child) and changed by the child (in Profile).
- A weekly challenge reward was added to the Rewards screen, so the parent can set the bigger weekly reward from the proposal.
- Delete child and a "Try again" error view were added.

---

## Testing

### Automated tests

```bash
cd taskarro
flutter analyze
flutter test
```

`flutter analyze` reports no errors or warnings. With Flutter 3.50 it shows information notes that `package:flutter/material.dart` is deprecated. This comes from the new Flutter version and does not affect the app.

`flutter test` runs 36 tests:

| Test file | What it checks |
|---|---|
| task_card_layout_test.dart | Tasks and Rewards screens do not overflow on a small phone (320 wide) |
| task_reward_models_test.dart | Task and Reward JSON, due labels, scheduling, repeating task reset, reward progress |
| storage_services_test.dart | Saving and deleting tasks and rewards, next reward, stars, weekly reward, days this week |
| child_service_test.dart | Deleting a child removes only their tasks and rewards; changing the character is saved |
| validators_test.dart | Valid and invalid email addresses |
| load_error_view_test.dart | The error view shows a message and the "Try again" button works |
| widget_test.dart | Welcome screen, navigation to login and sign up, empty login validation |

### Manual test of the main flow

1. Choose **Parent Mode** and create an account with one child. Note the child's 4-digit code on the dashboard.
2. Try to sign up with an invalid email such as `name@gmail`. An error message is shown.
3. In **Tasks**, add a task with 30 stars. It appears as Pending.
4. In **Rewards**, add a reward for 50 stars and a weekly challenge reward.
5. Go back and choose **Child Mode**. Enter the code. The task appears on Home with the next reward.
6. Tap **Complete**. Stars become 30 and the streak becomes 1 day.
7. Open **Challenges**. It shows 1 of 5 days and the weekly reward name.
8. Open **Profile** and choose a new character. It appears on all tabs.
9. Go back to **Parent Mode**. The dashboard shows 30 stars, a 1-day streak, and 1 / 1 missions.
10. Close the app completely and open it again. All data is still there.

---

## Known limitations

- **Data is saved on one device only.** The parent and child must use the same phone. There is no cloud sync or backup.
- **Passwords are saved on the device as plain text** in SharedPreferences. This is acceptable for a class prototype, but a real app would hash passwords or use a login service.
- There is no password reset.
- The streak counts a day when the child completes **at least one** task, not all tasks of that day.
- Each child can have only one weekly challenge reward.
- If a child's profile photo is deleted from the phone, the app shows the child's character instead.
- Dates use the phone's local time.

---

## Team contributions

| Member | Main work | Evidence |
|---|---|---|
| **Batool Alawami** | Login and sign up, account created screen, parent dashboard, add and edit child, child codes and copy, parent profile and logout, parent progress view, streak tracking, connecting the dashboard to real data, widget tests | 14 commits, e.g. `7c5857a`, `cb71fa1`, `81d4264`, `f73735f`, `0d94397`, `7be9f11`, `aadf87a`, `c51bbd5` |
| **Ola Alhodar** | Task and Reward models, TaskStorage, RewardStorage, StarService, Tasks screen, Add/Edit Task with priority, due date, and recurrence, Rewards screen with add, edit, delete, and give, weekly challenge reward, repeating task reset, error handling and the load error view, email validation, child Profile tab, delete child, unit and layout tests, README, build and layout fixes | 38 commits, e.g. `1809275`, `443e891`, `417f691`, `2e5810f`, `b3203d3`, `f2ed41e`, `a5939ae`, `5ec9492`, `e43911a`, `ce53f97`, `6d75c83`, `5299566` |
| **Sarah Alkhalifa** | Project setup and navigation, child code login, child Home and task completion, Progress (reward journey), Challenges, and Badges screens, connecting child screens to saved tasks | 9 commits, e.g. `50448e4`, `75cf78c`, `bd0ce39`, `a0df05a`, `2287898`, `e563cbf`, `66260c7`, `0d243f8` |

All commits can be seen in the repository history (`git log`).

---

## Sources and licenses

- **Design:** our own Taskarro Figma prototype from Phase 2.
- **Icons:** Material Icons included with Flutter (Apache-2.0).
- **Characters and task icons:** standard emoji drawn by the phone's system font. No image files are included in the app.
- **Packages:** listed in the Packages section with their licenses.
- No code, images, or datasets were copied from other projects or tutorials.

## AI use disclosure

The team designed Taskarro, created the Figma prototype, and planned the features, screens, and data model. We applied what we learned in the lectures, such as widgets, layouts, forms, validation, navigation, setState, and SharedPreferences.

We used Claude (an AI assistant) as a coding assistant to:

- help write and connect code between screens, models, and services
- implement the more complex logic, such as repeating tasks, completion history, stars, streaks, and the weekly reward
- add error handling, write unit tests, and fix bugs
- explain code and Flutter concepts

We reviewed and tested all AI-assisted code on the Android emulator and on iPhone, and each member can explain how their part of the app works.
