import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:open_note/src/pages/welcome_page.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:diff_match_patch/diff_match_patch.dart';
import 'package:simple_ripple_animation/simple_ripple_animation.dart';
import '../models/note.dart';
import '../services/firestore_service.dart';
import '../utils/download.dart';

class NotePage extends StatefulWidget {
  final String noteName;

  const NotePage({super.key, required this.noteName});

  @override
  State<NotePage> createState() => _NotePageState();
}

class _NotePageState extends State<NotePage> {
  final TextEditingController _controller = TextEditingController();
  final FirestoreService _firestoreService = FirestoreService();
  final FocusNode _focusNode = FocusNode();

  StreamSubscription<Note?>? _subscription;
  Timer? _countdownTimer;

  bool _isLoading = true;
  bool _hasError = false;
  bool _pendingSave = false;

  // Collaborative Editing State
  String _baseText = ''; // The last known state from the server (or last saved state)
  int _secondsRemaining = 0;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _subscribeToNote();
  }

  void _subscribeToNote() {
    _subscription = _firestoreService.getNoteStream(widget.noteName).listen((note) {
      if (mounted) {
        if (_hasError) setState(() => _hasError = false);
        if (_isLoading) {
          // First load
          setState(() {
            _isLoading = false;
            if (note != null) {
              _controller.text = note.content;
              _baseText = note.content;
            }
          });
        } else if (note != null) {
          _handleRemoteUpdate(note.content);
        }
      }
    }, onError: (_) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _hasError = true;
        });
      }
    });
  }

  void _handleRemoteUpdate(String remoteContent) {
    if (remoteContent == _baseText) {
      // No change from what we expect, or echo from our own save
      return;
    }

    if (remoteContent == _controller.text) {
      // Content matches perfectly (converged), just update base
      _baseText = remoteContent;
      return;
    }

    // Perform Merge
    // 1. Calculate patches from Base -> Remote
    final dmp = DiffMatchPatch();
    final patches = dmp.patch(_baseText, remoteContent);

    // 2. Apply patches to Current Local Text
    // We try to preserve cursor/selection
    final currentSelection = _controller.selection;
    final currentText = _controller.text;

    final results = dmp.patch_apply(patches, currentText);
    final newText = results[0] as String;

    // 3. Update State
    _baseText = remoteContent; // Base is now the remote version

    // Only update controller if text actually changed
    if (newText != currentText) {
      // Heuristic for cursor mapping could be complex.
      // For now, we try to keep the cursor at the same relative offset
      // or at the end if it was at the end.

      // If the patch was an insertion *before* the cursor, we should shift cursor.
      // This is hard to calculate exactly without parsing patches deeply.
      // We will just clamp selection to new length.

      int newSelectionIndex = currentSelection.baseOffset;
      if (newText.length > currentText.length) {
        // Grew
        // If we were at the end, stay at end
        if (currentSelection.baseOffset == currentText.length) {
          newSelectionIndex = newText.length;
        }
      } else {
        // Shrank
        if (newSelectionIndex > newText.length) {
          newSelectionIndex = newText.length;
        }
      }

      _controller.value = TextEditingValue(
        text: newText,
        selection: TextSelection.collapsed(offset: newSelectionIndex),
      );
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    _countdownTimer?.cancel();
    // Best-effort flush of an edit still waiting for the debounce timer.
    if (_pendingSave) {
      _firestoreService.updateNote(widget.noteName, _controller.text).catchError((_) {});
    }
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onTextChanged(String value) {
    // Reset timer
    _pendingSave = true;
    setState(() {
      _secondsRemaining = 3;
    });

    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(milliseconds: 1000), (timer) {
      if (!mounted) return;
      setState(() {
        if (_secondsRemaining > 0) {
          _secondsRemaining--;
        }
      });

      if (_secondsRemaining == 0) {
        timer.cancel();
        _saveToDb();
      }
    });
  }

  Future<void> _saveToDb() async {
    final textToSave = _controller.text;
    _pendingSave = false;
    setState(() {
      _isSaving = true;
    });

    try {
      await _firestoreService.updateNote(widget.noteName, textToSave);
      // Remember what we saved so our own echo is not merged again.
      _baseText = textToSave;
      if (mounted) setState(() => _hasError = false);
    } catch (e) {
      _pendingSave = true;
      if (mounted) setState(() => _hasError = true);
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  void _downloadAsTxt() {
    final text = _controller.text;
    if (text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Nothing to download')));
      return;
    }
    downloadTextFile('${widget.noteName}.txt', text);
  }

  void _showQrCode() {
    String url = Uri.base.toString();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Share Note URL', style: TextStyle(fontSize: 18)),
        content: Column(
          mainAxisSize: .min,
          children: [
            Text('Scan the QR to open this note in another device'),
            SizedBox(height: 20),
            SizedBox(
              width: 250,
              height: 250,
              child: ClipRRect(
                borderRadius: .circular(8),
                child: QrImageView(backgroundColor: Colors.white, data: url, version: QrVersions.auto),
              ),
            ),
            SizedBox(height: 16),
            Row(
              mainAxisSize: .min,
              children: [
                SelectableText(url),
                IconButton(onPressed: () => _copyToClipboard(url), icon: Icon(Icons.copy_rounded)),
              ],
            ),
          ],
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close'))],
      ),
    );
  }

  Future<void> _copyToClipboard(String content) async {
    await Clipboard.setData(ClipboardData(text: content));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Copied to clipboard')));
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;

    return Scaffold(
      body: isMobile
          ? Column(
              children: [
                _buildSideBar(isMobile),
                Expanded(child: _buildTextArea()),
              ],
            )
          : Row(
              children: [
                Expanded(child: _buildTextArea()),
                _buildSideBar(isMobile),
              ],
            ),
    );
  }

  Widget _buildTextArea() {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Theme.of(context).scaffoldBackgroundColor,
      child: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : TextField(
              controller: _controller,
              focusNode: _focusNode,
              onChanged: _onTextChanged,
              inputFormatters: [LengthLimitingTextInputFormatter(Note.maxContentLength)],
              maxLines: null,
              expands: true,
              textAlignVertical: TextAlignVertical.top,
              style: GoogleFonts.roboto(fontSize: 16, height: 1.5),
              decoration: InputDecoration(
                hintText: 'Start typing...',
                hintStyle: TextStyle(color: Colors.grey.shade600),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: EdgeInsets.zero,
              ),
            ),
    );
  }

  Widget _buildSideBar(bool isMobile) {
    List<Widget> list = [
      Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(color: Theme.of(context).colorScheme.primaryContainer, shape: BoxShape.circle),
        child: Stack(
          children: [
            if (_hasError)
              Center(
                child: IconButton(
                  tooltip: 'Not saved. Tap to retry',
                  padding: EdgeInsets.zero,
                  icon: Icon(Icons.cloud_off_rounded, color: Theme.of(context).colorScheme.error, size: 20),
                  onPressed: _saveToDb,
                ),
              )
            else if (_isSaving || (_secondsRemaining > 0 && _secondsRemaining < 3)) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(40),
                child: RippleAnimation(
                  color: Colors.grey.shade600,
                  delay: const Duration(milliseconds: 0),
                  repeat: true,
                  minRadius: 10,
                  maxRadius: 60,
                  ripplesCount: 3,
                  duration: const Duration(milliseconds: 666),
                  child: SizedBox(height: 40, width: 40),
                ),
              ),
              Center(child: Icon(Icons.cloud_rounded, color: Colors.white70, size: 20)),
            ] else
              Center(child: Icon(Icons.cloud_done_rounded, color: Colors.white70, size: 20)),
          ],
        ),
      ),
      Tooltip(
        message: 'Copy Content',
        child: IconButton(icon: const Icon(Icons.copy), onPressed: () => _copyToClipboard(_controller.text)),
      ),
      Tooltip(
        message: 'Download as .txt',
        child: IconButton(icon: const Icon(Icons.download_rounded), onPressed: _downloadAsTxt),
      ),
      Tooltip(
        message: 'URL QR Code',
        child: IconButton(icon: const Icon(Icons.qr_code), onPressed: _showQrCode),
      ),
      Tooltip(
        message: 'Disclaimer',
        child: IconButton(icon: const Icon(Icons.info_outline), onPressed: () => showDisclaimerDialog(context)),
      ),
      Tooltip(
        message: 'Home',
        child: IconButton(icon: const Icon(Icons.home), onPressed: () => context.go('/')),
      ),
    ];

    if (isMobile) {
      return Container(
        height: 60,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
          border: Border(bottom: BorderSide(color: Theme.of(context).dividerColor)),
        ),
        child: Row(mainAxisSize: .max, mainAxisAlignment: .spaceAround, children: list),
      );
    } else {
      return Container(
        width: 70,
        padding: .symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
          border: Border(left: BorderSide(color: Theme.of(context).dividerColor)),
        ),
        child: Column(
          spacing: 16,
          children: list
            ..insert(list.length - 1, Spacer())
            ..insert(1, Divider(height: 1)),
        ),
      );
    }
  }
}
