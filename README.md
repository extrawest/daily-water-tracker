# Flutter BLoC Project Starter

A new Flutter application starter bundled with BLoC library for state management.

## 1. Setup Tutorial

In order to use this starter in your project, do the following step-by-step:

**1. Clone this repo to your folder:**

`git clone https://gitlab.extrawest.com/andriy.gulak/flutter_bloc_project_starter.git`

**2. Change directory to the previously cloned folder**

`cd flutter_bloc_project_starter/ `

**3. Remove existing .git folder**

`rm -rf .git `

**4. [Change the app name, package name and bundleId (Android & iOS)](https://gitlab.extrawest.com/internal/knowledge-base/-/blob/master/mobile-dev/flutter/tips_and_tricks.md)** -- Follow **Change the app name, package name and bundleId (Flutter, Android & iOS)** section

**4.1  Remove this 'Setup Tutorial' section from the README.md file. Leave only what's related to 'Instructions on how to build, run and config' section below**

**5. Initialize empty folder with git**

`git init`

**6. Set remote url to your empty repository**

`git remote add origin https://gitlab.extrawest.com/user.name/your_empty_repository.git`

**7. Add all files to git**

`git add .`

**8. Commit all the files with 'initial commit' commit message**

`git commit -m "initial commit"`

**9. Push to remote repository**

`git push -u origin main`

## Project is targeting Flutter SDK 3.32.0 & Dart 3.8

## Instructions on how to build, run and config
## Localization

### 1. Update en.json and other json dictionaries under the assets/i18n folder

### 2. Load assets and generate static keys for translations

```shell
sh ./scripts/generate_l10n.sh
```

## Models and other assets

### 1. Generate boilerplate (Freezed, Mockito, images etc.)

```shell
sh ./scripts/generate_runner.sh
```

### Generate all 

```shell
sh ./scripts/generate.sh
```

## CREATE CREDENTIALS FILES FOR DEVELOPMENT AND PRODUCTION MODE

Create `credentials_production.json` and `credentials_development.json` inside the `assets` folder.
Do not add these files to GIT!
Files should have the following structure:

```json
{
  "appName": "",
  "apiBaseUrl": ""
}
```
Where:
- Value for `appName` should be according to your project
- Value for `apiBaseUrl`, can be obtained on the backend

## FLAVORS CONFIGURATION - both LOCAL and CODEMAGIC 

1. Service account (CODEMAGIC ONLY - Skip this step if you setup locally): 
For Codemagic setup via flutterfire cli you need to create google service account:

- 1.1 Go to https://console.cloud.google.com/iam-admin/serviceaccounts and select your project
- 1.2 Click Create Service Account
- 1.3 Enter name(e.g. CUSTOM_SERVICE_ACCOUNT_CODEMAGIC_FLUTTERFIRE) 
- 1.4 Grant this service account access to the project -> Select role -> 
"Firebase App Distribution Admin"(be careful as we need only minimal required role). 
You can also set "Firebase hosting admin role" if you want to use same service account for 
deploying web app to Firebase hosting -> click DONE.
- 1.5 Open menu(click three dots) in service account -> Manage keys -> Add Key -> Create new key -> JSON -> Create -> (file should be saved)
- 1.6 Open your Codemagic app settings, and go to the Environment variables tab.
- 1.7 Enter `FIREBASE_SERVICE_ACCOUNT` to variable_name.
- 1.8 Run this command putting the service account path like:

```shell 
cat service_account.json | base64 | pbcopy
```
It will save base64 encoded service account to your clipboard!
Copy and paste the clipboard saved content as Variable value(IMPORTANT: Make sure the Secure option is selected as service account is a secret)
Click the Add button to add the variable.
Detailed on env var: https://docs.codemagic.io/yaml-basic-configuration/configuring-environment-variables/

Do it for every flavor(dev, prod, etc) codemagic workflow.
Detailed on service account/codemagic: https://docs.codemagic.io/partials/firebase-authentication-service-account/

2. Firebase login(one time needed)
LOCAL: Run command and log in via cli
CODEMAGIC: Put in Post-clone script to log in via service account

```shell
sh ./scripts/flutterfire_initial_setup.sh
```

3.
 - Open `configure_firebase_dev.sh` or `configure_firebase_prod.sh` and replace needed params in script and commit it in GIT:
`{flavor}` - could `dev`, `prod`, etc. 
 - `{firebase_project_id}` - https://console.firebase.google.com/ -> Choose project -> Project settings -> Project ID
 - `{android_package_name}` - Android package name
 - `{ios_bundle_id}` - iOS bundle id
 - `{web_app_id}` - https://console.firebase.google.com/ -> Choose project -> Project settings -> 
                  Web apps > App ID. If you dont use web, leave `web_app_id`, 
                  but once you need it, you also need to modify `configure_envs.sh`: 
                  add `web` to `platforms` and uncomment `web-app-id`, like that:

```shell
--platforms=ios,android,web \
--web-app-id=$WEB_APP_ID \
```

LOCAL: Run command
CODEMAGIC: Put script(according to env) in Post-clone script.

dev:
```shell
sh ./configure_envs_dev.sh
```

prod:
```shell
sh ./configure_envs_prod.sh
```


Do 3rd step everytime you update something like crashlytics/analytics/messaging, etc.
Once configured, you don't need to run the command when switching between `dev` and `prod`, etc, and vice versa.

NOTE: If you face any issues running the app, make sure the GoogleService-Info.plist files are in the config/dev and config/prod folders.
Same for google-services.json files for Android.

#### Web
LOCAL: When you need to use different flavor for `webenv/` folder, you need to run `copy_webenv.sh`
manually when switching between flavors to move the needed flavor folder to the main `/web` folder.


Detailed on `configure_envs.sh`: https://github.com/invertase/flutterfire_cli

### Firebase Hosting Web deploy
LOCAL: Run command
CODEMAGIC: Put script(according to env) in Post-build script.

```shell
sh ./scripts/firebase_hosting_deploy.sh
```

Also create env var `$FB_PROJECT_ID` - https://console.firebase.google.com/ -> Choose project -> Project settings -> Project ID


## RUN THE APP IN DEVELOPMENT OR PRODUCTION MODE

App supports 2 flavors: `dev` and `prod`.

To use flavor value in app, use next variable

```dart
flutterFlavor
```

In order to run in production mode provide an additional flavor argument to the run
command:

- For Android/IOS:  `--flavor=prod`

```shell
flutter run --flavor=prod
```

- For Web: `--dart-define FLAVOR=prod`

```shell
flutter run --dart-define FLAVOR=prod
```


Important! To create the production build of the app you should also provider an
additional flavor argument:

- For Android/IOS:  `--flavor=prod`

```shell
flutter build ipa --flavor=prod
```

- For Web: `--dart-define FLAVOR=prod`

```shell
flutter build web --dart-define FLAVOR=prod
```


## Release notes:

For `DEV` build(so that you don't need translated-user-friendly release notes) you can add this script to 
`Post-clone` script in CodeMagic to generate `release_notes.txt`
based on the commit history(since the last successful build on the same branch)
If you need to do it locally, change `CM_PREVIOUS_COMMIT` to your commit id.
```shell
sh ./scripts/generate_changelog.sh
```

Details: https://docs.codemagic.io/knowledge-codemagic/codemagic-cli-tools/#generate-a-changelog-text-from-git-history


For `PROD` build(user should see translated-user-friendly release notes),
put your release notes to `release_notes.json` according to all the languages you have for every build you make.

Details: https://docs.codemagic.io/yaml-notification/publish-release-notes/#one-file-per-language-used

## Launcher icons based on flavors

Ios/Android:
1. Update icons in `assets/launcher/icons/` for dev/prod or other flavors. 
You can review config in `flutter_launcher_icons_dev.yaml` and `flutter_launcher_icons_prod.yaml`.
Pay attention to provided sizes/padding outside - add some spacing for ios, and much more spacing for android_foreground.
Instead of adaptive_icon_background image asset you could also use just a color E.g. "#FFFFFF"

2. Run command which generates icons for all selected flavors:
```shell
flutter pub run flutter_launcher_icons
```


Web:
flutter_launcher_icons doesn't support flavors for web, so there is a special complicated procedure.
Lets try to setup `dev` icons:

1. Remove(temporarily) and keep only single file for specific flavor.
Remove `flutter_launcher_icons_prod.yaml`, but keep only `flutter_launcher_icons_dev.yaml`

2. Run command above to generate icons.

3. Go to `/web/icons` and copy all the icons to `/webenv/dev/icons`.
Do the same for `/web/favicon.png` to copy to `/webenv/dev/`.

Rollback `flutter_launcher_icons_prod.yaml` file, and do the same for other flavors.

List of web icon files:
`Icon-192.png`,
`Icon-512.png`,
`Icon-maskable-192.png`,
`Icon-maskable-512.png`
`favicon.png`.


Details on https://pub.dev/packages/flutter_launcher_icons.

## Implemented Features

- MVVM (BLoC Feature Based) state sharing and state managing solution
- Fully featured localization / internationalization (i18n):
    - Pluralization support
    - Supports both languageCode (en) and languageCode_countryCode (en_US) locale formats
    - Automatically save & restore the selected locale
    - Full support for right-to-left locales
    - Fallback locale support in case the system locale is unsupported
    - Supports both inline or nested JSON
- NOSQL database integration (HIVE)
- Light/Dark theme configuration
- Dynamic Themes changing
- API client configuration
- DEV/PROD flavors configuration (native flavors included)
- Multilevel configurable logger
- Static analysis tool integration (flutter_lints package + custom rules config)
- Common widgets sharing and reusing example
- Web Socket Client for real time updates
- App update feature - block UI and force user to update the app comparing the 
  semantic version of the app
- Open Source Licenses screen
- Resolution-aware images (1x,2x,3x sizes)
- .PNGs and .SVGs precache
- Network connectivity listener with lookup feature
- Launcher icons based on flavors.

### Contributing

1. Fork it!
1. Create your feature branch: `git checkout -b new-cool-tip`
1. Commit your changes: `git commit -am 'Added new tip'`
1. Push to the branch: `git push origin new-cool-tip`
1. Submit a pull request.

---
Created by Extrawest Mobile Team
[Extrawest.com](https://www.extrawest.com), 2024
---
