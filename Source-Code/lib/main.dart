import 'package:material_ui/material_ui.dart';

import 'theme/paw_pulse_colors.dart';
import 'theme/paw_pulse_styles.dart';
import 'theme/paw_pulse_theme.dart';
import 'widgets/paw_pulse_components.dart';
import 'widgets/paw_pulse_logo.dart';

void main() {
  runApp(const MyApp());
}

/// Root PawPulse application, styled with the shared Material 3 theme.
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PawPulse',
      theme: PawPulseTheme.light,
      darkTheme: PawPulseTheme.dark,
      themeMode: ThemeMode.system,
      home: const MyHomePage(title: 'PawPulse Home Page'),
    );
  }
}

/// Home screen: PawPulse branding around the Common Template counter demo.
class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  int _counter = 0;

  void _incrementCounter() {
    setState(() {
      _counter++;
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: PawPulseLogo(
          size: 30,
          tagline: 'Pet care companion',
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.pets_rounded),
            tooltip: 'About PawPulse',
            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('PawPulse - gentle care for every pet')),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(PawPulseSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _PawPulseHero(title: widget.title),
              const SizedBox(height: PawPulseSpacing.lg),
              PawPulseSectionHeader(title: 'Daily care'),
              const SizedBox(height: PawPulseSpacing.sm),
              Row(
                children: [
                  const Expanded(
                    child: PawPulseCareTile(
                      icon: Icons.favorite_rounded,
                      label: 'Wellness',
                      value: 'Happy',
                      tint: PawPulseColors.coralSoft,
                    ),
                  ),
                  const SizedBox(width: PawPulseSpacing.sm),
                  const Expanded(
                    child: PawPulseCareTile(
                      icon: Icons.directions_walk_rounded,
                      label: 'Activity',
                      value: 'Active',
                    ),
                  ),
                  const SizedBox(width: PawPulseSpacing.sm),
                  const Expanded(
                    child: PawPulseCareTile(
                      icon: Icons.medical_services_rounded,
                      label: 'Checkups',
                      value: 'On track',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: PawPulseSpacing.lg),
              PawPulseSectionHeader(title: 'PawPulse check-in'),
              const SizedBox(height: PawPulseSpacing.sm),
              PawPulseCard(
                icon: Icons.pets_rounded,
                title: 'Your pet care pulse',
                subtitle: 'A friendly place to track little moments',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('You have pushed the button this many times:'),
                    const SizedBox(height: PawPulseSpacing.xs),
                    Text(
                      '$_counter',
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            color: scheme.primary,
                          ),
                    ),
                    const SizedBox(height: PawPulseSpacing.md),
                    PawPulsePrimaryButton(
                      label: 'Log a happy moment',
                      icon: Icons.favorite_border_rounded,
                      expanded: true,
                      onPressed: _incrementCounter,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _incrementCounter,
        tooltip: 'Increment',
        child: const Icon(Icons.add),
      ),
    );
  }
}

/// Teal brand banner with a subtle paw watermark and tagline.
class _PawPulseHero extends StatelessWidget {
  const _PawPulseHero({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(PawPulseRadii.lg),
        gradient: const LinearGradient(
          colors: [PawPulseColors.teal, PawPulseColors.tealDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(PawPulseRadii.lg),
        child: Stack(
          children: [
            Positioned(
              right: -18,
              top: -18,
              child: IgnorePointer(
                child: Opacity(
                  opacity: 0.16,
                  child: SizedBox.square(
                    dimension: 150,
                    child: CustomPaint(
                      painter: PawPulsePawPainter(
                        color: PawPulseColors.white,
                        accentColor: PawPulseColors.coral,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(PawPulseSpacing.xl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title.toUpperCase(),
                    style: const TextStyle(
                      color: PawPulseColors.mint,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.4,
                    ),
                  ),
                  const SizedBox(height: PawPulseSpacing.sm),
                  PawPulseLogo(
                    size: 46,
                    tagline: 'Gentle care for every wag & purr',
                    color: PawPulseColors.white,
                    wordmarkColor: PawPulseColors.white,
                    accentColor: PawPulseColors.coral,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
