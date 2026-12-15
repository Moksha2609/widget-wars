# Widget Wars

A Flutter tactile control lab for Activity 04. Activate the control to raise the output from 0 to 5, reset the output, or switch between light and dark themes. The layout adapts to narrow and wide screens.

## Run

Install Flutter with Dart 3.13.7 or a compatible newer version, then run these commands from this directory.

```sh
flutter pub get
flutter run -d chrome
```

To check the project, run

```sh
flutter analyze
flutter test
```

## State ownership

| Widget | Kind | Responsibility |
| --- | --- | --- |
| WidgetWarsApp | StatefulWidget | Owns the theme and passes a toggle callback to the screen. |
| LabScreen | StatefulWidget | Owns output and activation count, and handles reset. |
| TactileButton | StatefulWidget | Owns the temporary pressed appearance. |
| LabHeader | StatelessWidget | Displays the current theme and invokes the supplied callback. |
| LabPanel, PanelTitle, LevelMeter | StatelessWidget | Render values supplied by their parents. |

The button responds to tap down, tap up, and cancellation. A completed tap activates the control. A canceled gesture clears the pressed appearance without changing output. The animation respects the platform's reduced-motion preference.

## Files

- `lib/main.dart` contains the app and reusable widgets.
- `test/widget_test.dart` covers activation, reset, the output limit, theme switching, and canceled presses.
- `docs/state_bug_hunt.md` records common state bugs and the corresponding fixes.
- `docs/submission_checklist.md` lists the remaining evidence and submission steps.

The original activity's interactive questions and grading rubric were not included in the supplied overview. The bug notes describe the implemented project and representative debugging cases.
