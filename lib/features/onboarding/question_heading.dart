import 'package:flutter/material.dart';

import '../../ui/widgets/whole_words.dart';

/// A question's title and what the answer is for, on the 24 px line. It
/// scrolls with the answers. The title grows at most one and a half times,
/// as Android's own scaling does for large type, so the first answers stay
/// in view at the largest text size; on a narrow phone with large text it is
/// a smaller title altogether (#2434).
class QuestionHeading extends StatelessWidget {
  const QuestionHeading({super.key, required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tight =
        MediaQuery.sizeOf(context).width < 360 &&
        MediaQuery.textScalerOf(context).scale(1) > 1.2;
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(24, 8, 24, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Semantics(
            header: true,
            namesRoute: true,
            child: WholeWords(
              child: Text(
                title,
                style: tight
                    ? theme.textTheme.titleLarge
                    : theme.textTheme.headlineMedium,
                textScaler: MediaQuery.textScalerOf(context)
                    .clamp(maxScaleFactor: 1.5),
              ),
            ),
          ),
          SizedBox(height: tight ? 4 : 12),
          WholeWords(
            child: Text(
              body,
              style: theme.textTheme.bodyLarge!.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
