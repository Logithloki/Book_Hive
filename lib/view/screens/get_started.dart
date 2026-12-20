import 'package:flutter/material.dart';

import '../../themes/theme_manager.dart';
import 'login.dart';
import 'register.dart';

class GetStarted extends StatefulWidget {
  const GetStarted({
    super.key,
    this.preview = const bool.fromEnvironment('BOOKHIVE_PREVIEW'),
  });

  final bool preview;

  @override
  State<GetStarted> createState() => _GetStartedState();
}

class _GetStartedState extends State<GetStarted> {
  static const _pages = [
    (
      heading: 'Discover your next favourite book.',
      detail: 'Browse listings from readers across Sri Lanka.',
      image: 'pexels-rafael-cosquiere-1059286-2041540.jpg',
    ),
    (
      heading: 'Buy, sell and rent books.',
      detail: 'Find a copy to keep, or give a book from your shelf a new home.',
      image: 'pexels-technobulka-2908984.jpg',
    ),
    (
      heading: 'Exchange books with your community.',
      detail: 'Trade a finished read for a story you haven’t read yet.',
      image: 'homepage.jpg',
    ),
  ];

  int _step = 0;
  bool _finishedOnboarding = false;

  void _open(Widget screen) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final page = _pages[_step];
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 220);

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(builder: (context, viewport) {
          final expanded = viewport.maxWidth >= 760;
          final photo = ClipRRect(
            borderRadius: BorderRadius.circular(ThemeManager.cornerRadius),
            child: AnimatedSwitcher(
              duration: duration,
              child: Image.asset(
                'assets/images/${page.image}',
                key: ValueKey(page.image),
                width: double.infinity,
                height: expanded ? 460 : 224,
                cacheWidth: expanded ? 1080 : 720,
                fit: BoxFit.cover,
                excludeFromSemantics: true,
              ),
            ),
          );
          final content = Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Discover. Read. Exchange.',
                style:
                    theme.textTheme.labelLarge?.copyWith(color: colors.primary),
              ),
              const SizedBox(height: 8),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 368),
                  child: Text(
                    _finishedOnboarding
                        ? (widget.preview
                            ? 'BookHive web preview'
                            : 'Welcome to BookHive')
                        : page.heading,
                    style: theme.textTheme.displaySmall?.copyWith(height: 1.13),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                _finishedOnboarding
                    ? (widget.preview
                        ? 'Sign-in and the book catalog will be available when the BookHive API is connected.'
                        : 'Sign in or create an account to get started.')
                    : page.detail,
                style: theme.textTheme.bodyLarge
                    ?.copyWith(color: colors.onSurfaceVariant),
              ),
              const SizedBox(height: 24),
              if (_finishedOnboarding && widget.preview)
                FilledButton(
                  onPressed: () => setState(() {
                    _step = 0;
                    _finishedOnboarding = false;
                  }),
                  child: const Text('Restart onboarding'),
                )
              else if (_finishedOnboarding) ...[
                FilledButton(
                    onPressed: () => _open(const SignupPage()),
                    child: const Text('Create account')),
                const SizedBox(height: 8),
                TextButton(
                    onPressed: () => _open(const LoginPage()),
                    child: const Text('Sign in')),
              ] else ...[
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: List.generate(_pages.length, (index) {
                    final selected = index == _step;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: AnimatedContainer(
                        duration: duration,
                        height: 6,
                        width: selected ? 24 : 8,
                        decoration: BoxDecoration(
                          color:
                              selected ? colors.primary : colors.outlineVariant,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: () => setState(() {
                    if (_step == _pages.length - 1) {
                      _finishedOnboarding = true;
                    } else {
                      _step++;
                    }
                  }),
                  child: const Text('Continue'),
                ),
              ],
            ],
          );

          return SingleChildScrollView(
            padding: EdgeInsets.symmetric(
                horizontal: expanded ? 48 : 24, vertical: 16),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1056),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(children: [
                      Icon(Icons.auto_stories_outlined,
                          color: colors.primary, size: 24),
                      const SizedBox(width: 8),
                      Text('BookHive',
                          style: theme.textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.w800)),
                      const Spacer(),
                      if (!_finishedOnboarding)
                        TextButton(
                            onPressed: () =>
                                setState(() => _finishedOnboarding = true),
                            child: const Text('Skip')),
                    ]),
                    SizedBox(height: expanded ? 56 : 24),
                    if (expanded)
                      Row(children: [
                        Expanded(flex: 6, child: photo),
                        const SizedBox(width: 64),
                        Expanded(flex: 5, child: content),
                      ])
                    else ...[photo, const SizedBox(height: 24), content],
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
