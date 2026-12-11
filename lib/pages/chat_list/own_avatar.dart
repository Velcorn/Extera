import 'package:material_ui/material_ui.dart';
import 'package:matrix/matrix.dart';

import 'package:extera_next/widgets/avatar.dart';
import 'package:extera_next/widgets/matrix.dart';

/// Avatar of the currently active client, used as settings entry point.
class OwnAvatar extends StatelessWidget {
  final double size;

  const OwnAvatar({this.size = 24, super.key});

  @override
  Widget build(BuildContext context) {
    final matrix = Matrix.of(context);
    return ListenableBuilder(
      listenable: matrix.activeClientChanges,
      builder: (context, _) {
        final client = matrix.client;
        return FutureBuilder<Profile>(
          key: ObjectKey(client),
          future: client.fetchOwnProfile(),
          builder: (context, snapshot) => Avatar(
            mxContent: snapshot.data?.avatarUrl,
            name: snapshot.data?.displayName ?? client.userID?.localpart,
            size: size,
            client: client,
            borderRadius: BorderRadius.circular(size / 2),
          ),
        );
      },
    );
  }
}
