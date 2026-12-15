# Lightning defense

The app separates configuration from mutable state. The header and meter render the values they receive. The screen owns the output and reset behavior, while the control owns its temporary pressed appearance.

When the control is pressed, its local state changes the depth of the surface. Releasing a completed tap invokes the screen's callback. Canceling the gesture restores the surface without increasing the output.

The app owns the theme because it affects the entire interface. The header receives the current theme and a callback. Switching themes preserves the screen's output because the screen retains its State object.

Each setState call updates local values and schedules the corresponding element to rebuild. Small state owners and reusable stateless widgets keep the update paths clear. The control uses a short animation and respects reduced-motion settings.

The widget tests cover activation and reset, the output limit, theme switching, and gesture cancellation.
