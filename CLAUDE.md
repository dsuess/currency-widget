# Currency Widget

macOS WidgetKit app displaying live currency exchange rates from the ECB via the Frankfurter API.

## Build

```bash
xcodegen generate                    # Generate .xcodeproj from project.yml
xcodebuild -project CurrencyWidget.xcodeproj -scheme CurrencyWidget -configuration Debug build
xcodebuild -project CurrencyWidget.xcodeproj -scheme RateWidgetExtension -configuration Debug build
```

## Architecture

- **CurrencyWidget/** — Main SwiftUI host app (required for widget extensions)
- **RateWidgetExtension/** — WidgetKit extension (small + medium families)
- **Shared/** — Models, networking, caching (compiled into both targets)

## Workflow

- Always run `just rebuild` after making changes to verify the build and restart the app.
- Always update both the small and medium widget views together when making UI changes.

## Key Details

- API: `https://api.frankfurter.dev/v1/latest` (free, no key required)
- Widget refreshes hourly via TimelineProvider
- Caching via UserDefaults (no App Groups needed)
- macOS 14.0+ deployment target, Swift 5
- Build config managed via XcodeGen (`project.yml`)
