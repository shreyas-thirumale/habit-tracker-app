# frontend

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

## Frontend / UI

New reusable UI components live under `lib/ui/**` and follow these guidelines:

```
lib/ui/
  avatars/user_avatar.dart        # Image/initials avatar
  buttons/primary_button.dart     # Common primary CTA
  chat/chat_bubble.dart           # Message bubble (mine/theirs)
  cards/habit_card.dart           # List card for habits
  cards/goal_card.dart            # Card with progress bar
  layout/app_scaffold.dart        # Thin Scaffold wrapper
  progress/goal_progress.dart     # Reusable linear progress
```

- Components are UI-only: receive data via constructors, no Provider reads.
- Prefer StatelessWidget; keep logic in screens and pass state down as props.
- Use `Theme.of(context)` for theming; avoid hard-coded colors unless existing design requires.
- Keep semantics (labels, keys) intact; add `Key(...)` for testability.
- Screens compose these widgets without changing routes, providers, or business logic.
