import 'package:flutter/material.dart';

void main() => runApp(const WidgetWarsApp());

class WidgetWarsApp extends StatefulWidget {
  const WidgetWarsApp({super.key});

  @override
  State<WidgetWarsApp> createState() => _WidgetWarsAppState();
}

class _WidgetWarsAppState extends State<WidgetWarsApp> {
  bool _dark = false;

  void _toggleTheme() => setState(() => _dark = !_dark);

  @override
  Widget build(BuildContext context) {
    final brightness = _dark ? Brightness.dark : Brightness.light;
    return MaterialApp(
      title: 'Widget Wars',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: brightness,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xff087e83),
          brightness: brightness,
        ),
        scaffoldBackgroundColor: _dark
            ? const Color(0xff111c24)
            : const Color(0xfff3f1eb),
      ),
      home: LabScreen(dark: _dark, onToggleTheme: _toggleTheme),
    );
  }
}

class LabScreen extends StatefulWidget {
  const LabScreen({super.key, required this.dark, required this.onToggleTheme});

  final bool dark;
  final VoidCallback onToggleTheme;

  @override
  State<LabScreen> createState() => _LabScreenState();
}

class _LabScreenState extends State<LabScreen> {
  static const int maxLevel = 5;
  int _level = 0;
  int _activations = 0;

  void _activate() {
    if (_level >= maxLevel) return;
    setState(() {
      _level++;
      _activations++;
    });
  }

  void _reset() => setState(() {
    _level = 0;
    _activations = 0;
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1050),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    LabHeader(
                      dark: widget.dark,
                      onToggleTheme: widget.onToggleTheme,
                    ),
                    const SizedBox(height: 32),
                    Text(
                      'Tactile control lab',
                      style: Theme.of(context).textTheme.headlineLarge
                          ?.copyWith(
                            fontWeight: FontWeight.w800,
                            letterSpacing: -1.5,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Press the control to raise the output. Watch the state update live.',
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    const SizedBox(height: 24),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final wide = constraints.maxWidth >= 680;
                        final control = LabPanel(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              const PanelTitle(
                                number: '01',
                                title: 'Control surface',
                              ),
                              const SizedBox(height: 24),
                              Center(
                                child: TactileButton(
                                  enabled: _level < maxLevel,
                                  onPressed: _activate,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                _level == maxLevel
                                    ? 'Output limit reached. Reset to start again.'
                                    : 'Hold to feel the press. Release to activate.',
                                textAlign: TextAlign.center,
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            ],
                          ),
                        );
                        final readout = LabPanel(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              const PanelTitle(
                                number: '02',
                                title: 'Live readout',
                              ),
                              const SizedBox(height: 20),
                              LevelMeter(level: _level, maxLevel: maxLevel),
                              const SizedBox(height: 18),
                              Text('Activations: $_activations'),
                              const SizedBox(height: 12),
                              OutlinedButton.icon(
                                onPressed: _activations == 0 ? null : _reset,
                                icon: const Icon(Icons.restart_alt),
                                label: const Text('Reset output'),
                              ),
                            ],
                          ),
                        );
                        if (wide) {
                          return Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(child: control),
                              const SizedBox(width: 20),
                              Expanded(child: readout),
                            ],
                          );
                        }
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            control,
                            const SizedBox(height: 16),
                            readout,
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'STATE NOTES',
                      style: TextStyle(
                        color: colors.primary,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.5,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'The control owns its pressed appearance. The screen owns the output. '
                      'The app owns the theme and passes the toggle down.',
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class LabHeader extends StatelessWidget {
  const LabHeader({super.key, required this.dark, required this.onToggleTheme});

  final bool dark;
  final VoidCallback onToggleTheme;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Row(
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: colors.primary,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(Icons.bolt, color: colors.onPrimary),
        ),
        const SizedBox(width: 12),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'WIDGET WARS',
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.4,
                ),
              ),
              Text(
                'Activity 04  /  Flutter studio',
                style: TextStyle(fontSize: 12),
              ),
            ],
          ),
        ),
        IconButton.filledTonal(
          tooltip: dark ? 'Switch to light theme' : 'Switch to dark theme',
          onPressed: onToggleTheme,
          icon: Icon(
            dark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
          ),
        ),
      ],
    );
  }
}

class LabPanel extends StatelessWidget {
  const LabPanel({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: child,
    );
  }
}

class PanelTitle extends StatelessWidget {
  const PanelTitle({super.key, required this.number, required this.title});
  final String number;
  final String title;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Row(
      children: [
        Text(
          number,
          style: TextStyle(color: colors.primary, fontWeight: FontWeight.w800),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            title,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }
}

class TactileButton extends StatefulWidget {
  const TactileButton({
    super.key,
    required this.enabled,
    required this.onPressed,
  });
  final bool enabled;
  final VoidCallback onPressed;

  @override
  State<TactileButton> createState() => _TactileButtonState();
}

class _TactileButtonState extends State<TactileButton> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    return AnimatedContainer(
      duration: reducedMotion
          ? Duration.zero
          : const Duration(milliseconds: 110),
      curve: Curves.easeOut,
      margin: EdgeInsets.only(top: _pressed ? 6 : 0, bottom: _pressed ? 0 : 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: _pressed
            ? const []
            : [
                BoxShadow(
                  color: colors.primary.withValues(alpha: 0.35),
                  offset: const Offset(0, 6),
                  blurRadius: 2,
                ),
              ],
      ),
      child: Material(
        color: widget.enabled ? colors.primary : colors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTapDown: widget.enabled ? (_) => _setPressed(true) : null,
          onTapUp: widget.enabled ? (_) => _setPressed(false) : null,
          onTapCancel: widget.enabled ? () => _setPressed(false) : null,
          onTap: widget.enabled ? widget.onPressed : null,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 20),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.bolt,
                  color: widget.enabled
                      ? colors.onPrimary
                      : colors.onSurfaceVariant,
                ),
                const SizedBox(width: 8),
                Text(
                  widget.enabled ? 'Activate' : 'At limit',
                  style: TextStyle(
                    color: widget.enabled
                        ? colors.onPrimary
                        : colors.onSurfaceVariant,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class LevelMeter extends StatelessWidget {
  const LevelMeter({super.key, required this.level, required this.maxLevel});
  final int level;
  final int maxLevel;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$level / $maxLevel',
          style: Theme.of(context).textTheme.headlineMedium
              ?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 10),
        Semantics(
          label: 'Output level',
          value: '$level of $maxLevel',
          child: Row(
            children: [
              for (int i = 0; i < maxLevel; i++) ...[
                if (i > 0) const SizedBox(width: 6),
                Expanded(
                  child: Container(
                    height: 12,
                    decoration: BoxDecoration(
                      color: i < level
                          ? colors.primary
                          : colors.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
