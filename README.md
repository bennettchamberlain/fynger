# fynger

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

## Style Guide

### Icon Buttons

All icon buttons throughout the application should follow a consistent pattern using `InkWell` widgets with square/rounded rectangle highlights.

#### Standard Icon Button Pattern

```dart
Transform.translate(
  offset: Offset(0, -2), // Optional: shifts button slightly higher
  child: Material(
    color: Colors.transparent,
    child: InkWell(
      onTap: () {
        // Your action here
      },
      borderRadius: BorderRadius.circular(8), // Small border radius for square/rounded rectangle
      child: Container(
        width: 40, // Standard size, adjust as needed
        height: 40, // Standard size, adjust as needed
        alignment: Alignment.center,
        child: Icon(
          CupertinoIcons.icon_name, // Always use Cupertino icons
          color: Colors.black,
          size: 24, // Consistent icon size
        ),
      ),
    ),
  ),
)
```

#### Key Guidelines:

1. **Always use `Material` + `InkWell`** instead of `IconButton` for consistent hover/click feedback
2. **Border radius**: Use `BorderRadius.circular(8)` for a subtle rounded rectangle highlight
3. **Container sizing**: Use fixed width/height containers (typically 40x40 or 48x48) to ensure consistent highlight areas
4. **Transform.translate**: Optionally shift buttons slightly higher with `Offset(0, -2)` for better visual alignment
5. **Full space coverage**: The Container should fill the allocated space (`width: double.infinity` when using Expanded)

#### Example Locations:
- AppBar leading/actions buttons
- Bottom navigation bar items
- Post interaction buttons (like, comment, send, bookmark)
- Any interactive icon throughout the app

### Icons

**Always prefer Cupertino icons** when available. Use Material icons only when a Cupertino equivalent doesn't exist.

#### Icon Guidelines:

1. **Primary choice**: `CupertinoIcons.*` from `package:flutter/cupertino.dart`
2. **Fallback**: `Icons.*` from `package:flutter/material.dart` only when Cupertino doesn't have an equivalent
3. **Consistent sizing**: Use standard sizes (24px for most icons, 28px for larger emphasis)
4. **Color**: Black for default state, grey for unselected/secondary states, red for liked/favorite states

#### Common Icon Mappings:
- Home: `CupertinoIcons.house` or `CupertinoIcons.house_fill`
- Search: `CupertinoIcons.search`
- Camera: `CupertinoIcons.camera` or `CupertinoIcons.camera_circle`
- Heart/Like: `CupertinoIcons.heart` (outline) / `CupertinoIcons.heart_fill` (filled)
- Chat/Comment: `CupertinoIcons.chat_bubble` or `CupertinoIcons.chat_bubble_2`
- Send: `CupertinoIcons.paperplane`
- Bookmark: `CupertinoIcons.bookmark` / `CupertinoIcons.bookmark_fill`
- Profile/Person: `CupertinoIcons.person`
- More menu: `CupertinoIcons.ellipsis`
- Gallery/Photos: `CupertinoIcons.photo_on_rectangle`

### Responsive Design

#### Bottom Navigation Bar
- **Max content width**: 600px
- **Responsive threshold**: 700px screen width
- **Below threshold**: Content fills full screen width
- **Above threshold**: Content constrained to max width with spacers on left/right to center

#### Form Screens (Login/Signup)
- **Max content width**: 500px
- Content should fit without scrolling when keyboard is hidden
- Automatically scrolls to keep focused input above keyboard when it appears
# fynger
