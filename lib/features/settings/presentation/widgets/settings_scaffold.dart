import 'package:flutter/material.dart';
import 'settings_language_section.dart';

/// The layout the talent's settings and the client's account share: the
/// [header], who is signed in, the app language, then the account [actions].
class SettingsScaffold extends StatelessWidget {
  const SettingsScaffold({
    super.key,
    required this.header,
    required this.identity,
    this.actions = const [],
    this.drawer,
  });
  final Widget header, identity;
  final List<Widget> actions;
  final Widget? drawer;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.white,
    drawer: drawer,
    body: SafeArea(
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 430),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
            children: [
              header,
              const SizedBox(height: 16),
              identity,
              const SizedBox(height: 24),
              const SettingsLanguageSection(),
              if (actions.isNotEmpty) const SizedBox(height: 32),
              ...actions,
            ],
          ),
        ),
      ),
    ),
  );
}
