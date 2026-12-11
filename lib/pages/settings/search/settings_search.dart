import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:extera_next/generated/l10n/l10n.dart';
import 'settings_search_registry.dart';

class SettingsSearch extends StatefulWidget {
  const SettingsSearch({super.key});

  @override
  State<SettingsSearch> createState() => _SettingsSearchState();
}

class _SettingsSearchState extends State<SettingsSearch> {
  final _controller = TextEditingController();
  List<String> _words = const [];

  void _updateQuery(String value) {
    final query = value.trim().toLowerCase();
    setState(() {
      _words = query.isEmpty ? const [] : query.split(RegExp(r'\s+'));
    });
  }

  void _open(SettingsSearchEntry entry) {
    FocusScope.of(context).unfocus();
    _controller.clear();
    _updateQuery('');
    final router = GoRouter.of(context);
    final current = router.routeInformationProvider.value.uri;
    final destination = entry.location;
    final alreadySelected =
        current.path == destination.path &&
        current.queryParameters['setting'] == entry.anchor;
    router.go(
      (alreadySelected
              ? destination.replace(
                  queryParameters: {
                    ...destination.queryParameters,
                    'refocus': current.queryParameters['refocus'] == '1'
                        ? '0'
                        : '1',
                  },
                )
              : destination)
          .toString(),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final results = _words.isEmpty
        ? const <SettingsSearchEntry>[]
        : settingsSearchEntries(
            context,
          ).where((entry) => entry.matches(context, _words)).toList();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        children: [
          TextField(
            controller: _controller,
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search),
              labelText: l10n.searchSettings,
              suffixIcon: _words.isEmpty
                  ? null
                  : IconButton(
                      tooltip: l10n.close,
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _controller.clear();
                        _updateQuery('');
                      },
                    ),
            ),
            textInputAction: TextInputAction.search,
            onChanged: _updateQuery,
            onSubmitted: (_) {
              if (results.isNotEmpty) _open(results.first);
            },
          ),
          if (_words.isNotEmpty && results.isEmpty)
            ListTile(title: Text(l10n.noSettingsFound)),
          for (final entry in results)
            ListTile(
              title: Text(entry.title),
              subtitle: entry.title == entry.subtitle
                  ? null
                  : Text(entry.subtitle),
              onTap: () => _open(entry),
            ),
        ],
      ),
    );
  }
}
