import 'dart:math';

import '../gallery/gallery_entry.dart';
import 'placement_page.dart';

/// Placement (#117), which follows setup for a course with something to
/// place.
final List<GalleryEntry> placementGalleryEntries = <GalleryEntry>[
  GalleryEntry(
    id: 'placement-check',
    section: GallerySection.profiles,
    label: 'Placement, checking', // ui-literal-ok: debug-only gallery
    note: 'The first question, in the review\'s screen', // ui-literal-ok: debug-only gallery
    builder: (_) => PlacementPage(
      languages: const <String>['hi'],
      onFinished: (_) {},
      random: Random(1),
    ),
  ),
];
