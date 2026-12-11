import 'package:material_ui/material_ui.dart';

class SettingsSearchTarget extends InheritedWidget {
  final String anchor;

  const SettingsSearchTarget({
    super.key,
    required this.anchor,
    required super.child,
  });

  static String? of(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<SettingsSearchTarget>()
      ?.anchor;

  @override
  bool updateShouldNotify(SettingsSearchTarget oldWidget) =>
      anchor != oldWidget.anchor;
}

extension SettingsSearchAnchorExtension on Widget {
  Widget withSettingsSearchAnchor(String id) =>
      SettingsSearchAnchor(id: id, child: this);
}

class SettingsSearchAnchor extends StatelessWidget {
  final String id;
  final Widget child;

  const SettingsSearchAnchor({
    super.key,
    required this.id,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    if (SettingsSearchTarget.of(context) != id) return child;
    return _HighlightedSettingsRow(child: child);
  }
}

class _HighlightedSettingsRow extends StatefulWidget {
  final Widget child;

  const _HighlightedSettingsRow({required this.child});

  @override
  State<_HighlightedSettingsRow> createState() =>
      _HighlightedSettingsRowState();
}

class _HighlightedSettingsRowState extends State<_HighlightedSettingsRow> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      Scrollable.ensureVisible(
        context,
        alignment: 0.25,
        duration: const Duration(milliseconds: 300),
      );
    });
  }

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0.3, end: 0),
    duration: const Duration(seconds: 3),
    child: widget.child,
    builder: (context, opacity, child) => Material(
      animationDuration: Duration.zero,
      color: Theme.of(context).colorScheme.primary.withValues(alpha: opacity),
      child: child,
    ),
  );
}
