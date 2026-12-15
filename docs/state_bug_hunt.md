# State bug hunt

## State model

Widgets are immutable configurations. A StatefulWidget creates a State object that can persist across widget updates when Flutter matches the widget's type and key. A StatelessWidget can still rebuild when its parent supplies new configuration or an inherited dependency changes.

Calling setState runs its callback synchronously and marks the associated element dirty for a later build. A rebuild can update descendant widgets. Layout and painting happen as needed, so a setState call does not automatically repaint the entire app.

## Findings and fixes

These are representative debugging cases for the control lab. The activity's interactive questions were not included in the overview.

### 1. Silent mutation

**Symptom** — Output changes in memory but the readout stays the same until another rebuild.

**Diagnosis** — Incrementing the field alone does not notify Flutter that the State needs rebuilding.

**Fix** — Update the field inside setState.

```dart
void activate() {
  setState(() => _level++);
}
```

**Project evidence** — `_activate` updates the level and activation count together. The activation test checks both values.

### 2. Theme state in the wrong widget

**Symptom** — A header toggle changes its own appearance while the rest of the screen keeps the previous theme.

**Diagnosis** — The header owns a value that the whole application needs.

**Fix** — Lift the theme value to the app and pass a callback to the header.

**Project evidence** — `WidgetWarsApp` owns `_dark`; `LabHeader` receives the current value and toggle callback. The theme test checks that the output survives the switch.

### 3. Callback runs during build

**Symptom** — A control activates immediately or triggers a build-time state error.

**Diagnosis** — Passing `activate()` invokes the function while constructing the widget.

**Fix** — Pass the function reference `activate` to the event handler.

### 4. Stuck pressed appearance

**Symptom** — The control remains visually depressed after a gesture is canceled.

**Diagnosis** — The pressed flag is cleared on tap up alone, leaving the cancellation path unhandled.

**Fix** — Clear the flag on both tap up and tap cancel.

**Project evidence** — `TactileButton` handles both paths. The canceled-press test checks that output remains unchanged.

### 5. Updating after disposal

**Symptom** — An asynchronous task calls setState after its screen has been removed.

**Diagnosis** — The task completes after the State has been disposed.

**Fix** — Cancel owned work in dispose where possible and check `mounted` before updating after an await.

```dart
final result = await loadValue();
if (!mounted) return;
setState(() => _value = result);
```

The setState callback itself must remain synchronous.

### 6. Output exceeds the limit

**Symptom** — Repeated activation pushes the output beyond the meter's range.

**Diagnosis** — The state update lacks a boundary check.

**Fix** — Guard the update at the state owner and disable the control at the limit.

**Project evidence** — `_activate` checks the limit and the limit test attempts another tap after reaching it.

## Review questions

- Why can the header be stateless? Its appearance comes from the supplied theme value, and it reports interaction through a callback.
- Why keep the pressed flag local? It is temporary visual state used by the button alone.
- Why does reset belong to the screen? The screen owns both output values and can reset them atomically in one setState call.
- What does setState rebuild? It schedules the associated State's element to rebuild. Flutter reconciles the returned widgets and performs layout and paint work where needed.
