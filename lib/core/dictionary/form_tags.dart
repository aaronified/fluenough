/// The tags of a form row that a learner can read: Wiktionary's own error
/// markers (`error-unrecognized-form` and any other tag starting `error-`)
/// are dropped, and the form keeps its other tags, or none.
List<String> shownFormTags(List<String> tags) => <String>[
  for (final tag in tags)
    if (!tag.startsWith('error-')) tag,
];
