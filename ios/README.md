# cosme_advmobprog — Lab Activity 2: API

Flutter article reader for Lab Activity 2. This version replaces JSONPlaceholder display content with a curated collection of real Philippine public-interest sources supplied for the activity.

## Required enhancements implemented

1. Search bar above the article list.
2. Article detail page when a card is tapped.
3. Settings page containing the dark/light mode switch.

## Additional UI improvements

- Material 3 light and dark themes.
- Topic filter chips: Governance, Technology & Society, Poverty, Agriculture.
- Clear labels that distinguish articles, analyses, reports, and petitions.
- Source directory page.
- Like and local-comment demo widgets.
- Live source image/metadata preview on the detail page.
- Button to open the complete publication on the original publisher's website.

## API integration

The curated list is stored in the project so the application remains usable even if a publisher blocks automated requests. When an article detail page is opened, the app calls the configured Microlink metadata API to request normalized metadata for that exact source URL (title, description, publisher, author, and image when available). Results are cached during the current app session.

The API endpoint is configured in:

`assets/.env`

```env
METADATA_API=https://api.microlink.io
```

The application deliberately does not copy complete third-party articles. It shows short app summaries and metadata, then directs the user to the original source for the full publication.

## Selected sources

- East Asia Forum
- Change.org
- Action Network
- INQUIRER.net
- Philippine News Agency
- UP Center for Integrative and Development Studies
- Catholic Connect Foundation
- Asian Development Bank
- DOST-PCAARRD ISP Platform
- The New Humanitarian

## Run

From the project root:

```bash
flutter clean
flutter pub get
flutter run
```

If VS Code still shows old dependency errors after `flutter pub get`, run **Dart: Restart Analysis Server** from the Command Palette or reopen the project folder.
