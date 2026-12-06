import 'package:diff_match_patch/diff_match_patch.dart';
import 'package:flutter/widgets.dart' show TextSelection;

class MergeResult {
  const MergeResult(this.text, this.selection);

  final String text;
  final TextSelection selection;
}

/// Three-way merge of a remote edit into the text the user is typing.
///
/// [base] is the last text known to match the server, [remote] the new server
/// text and [local] what is in the editor now. The change `base -> remote` is
/// replayed onto [local], and the caret is moved so it stays at the same
/// place in the surrounding text.
class TextMerger {
  const TextMerger._();

  static MergeResult merge({
    required String base,
    required String remote,
    required String local,
    required TextSelection selection,
  }) {
    final dmp = DiffMatchPatch();
    final patches = dmp.patch(base, remote);
    final merged = dmp.patch_apply(patches, local)[0] as String;
    if (merged == local || !selection.isValid) {
      return MergeResult(merged, selection);
    }
    final diffs = dmp.diff(local, merged);
    return MergeResult(
      merged,
      TextSelection(
        baseOffset: _mapOffset(diffs, selection.baseOffset, merged.length),
        extentOffset: _mapOffset(diffs, selection.extentOffset, merged.length),
      ),
    );
  }

  /// Maps an offset in the old text to the matching offset in the new text.
  static int _mapOffset(List<Diff> diffs, int offset, int newLength) {
    var oldChars = 0;
    var newChars = 0;
    var lastOld = 0;
    var lastNew = 0;
    Diff? passed;
    for (final diff in diffs) {
      if (diff.operation != DIFF_INSERT) oldChars += diff.text.length;
      if (diff.operation != DIFF_DELETE) newChars += diff.text.length;
      if (oldChars > offset) {
        passed = diff;
        break;
      }
      lastOld = oldChars;
      lastNew = newChars;
    }
    final mapped = (passed != null && passed.operation == DIFF_DELETE) ? lastNew : lastNew + (offset - lastOld);
    return mapped.clamp(0, newLength);
  }
}
