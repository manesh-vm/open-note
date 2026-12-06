import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../utils/note_name.dart';

class WelcomePage extends StatefulWidget {
  const WelcomePage({super.key});

  @override
  State<WelcomePage> createState() => _WelcomePageState();
}

class _WelcomePageState extends State<WelcomePage> {
  final TextEditingController _controller = TextEditingController();

  String? _error;

  void _navigateToNote() {
    final noteName = NoteName.normalize(_controller.text);
    if (!NoteName.isValid(noteName)) {
      setState(() => _error = 'Use ${NoteName.minLength}-${NoteName.maxLength} letters, numbers, - or _');
      return;
    }
    setState(() => _error = null);
    context.go('/$noteName');
  }

  void _generateRandom() {
    setState(() {
      _error = null;
      _controller.text = NoteName.generate();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Column(
            children: [
              Expanded(
                child: Center(
                  child: ListView(
                    shrinkWrap: true,
                    padding: const EdgeInsets.all(24),
                    children: [
                      Text(
                        'Open Note',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.displayMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Copy text between devices instantly.',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
                        ),
                      ),
                      const SizedBox(height: 48),
                      TextField(
                        controller: _controller,
                        onSubmitted: (_) => _navigateToNote(),
                        decoration: InputDecoration(
                          hintText: 'Enter note name (e.g., "mynote")',
                          errorText: _error,
                          suffixIcon: IconButton(icon: const Icon(Icons.arrow_forward), onPressed: _navigateToNote),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          TextButton.icon(
                            onPressed: _generateRandom,
                            icon: const Icon(Icons.shuffle),
                            label: const Text('Generate Random Name'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 30),
                      Wrap(
                        alignment: .center,
                        children: [
                          TextButton.icon(
                            style: TextButton.styleFrom(foregroundColor: Colors.grey.shade700),
                            onPressed: () => showDisclaimerDialog(context),
                            icon: const Icon(Icons.info_outline_rounded),
                            label: const Text('Disclaimer'),
                          ),
                          TextButton.icon(
                            style: TextButton.styleFrom(foregroundColor: Colors.grey.shade700),
                            onPressed: _showHowAppWorks,
                            icon: Container(
                              padding: .all(1.3),
                              decoration: BoxDecoration(
                                shape: .circle,
                                border: Border.all(color: Colors.grey.shade700, width: 1.5),
                              ),
                              child: const Icon(Icons.question_mark_rounded, size: 9),
                            ),
                            label: const Text('How this tool works?'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              Padding(
                padding: const EdgeInsets.all(8),
                child: Row(
                  mainAxisSize: .min,
                  children: [
                    Text(
                      'Designed & built by Manesh Mohanan using Flutter',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontSize: 12,
                        color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.3),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showHowAppWorks() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Container(
              padding: .all(2),
              decoration: BoxDecoration(
                shape: .circle,
                border: Border.all(color: Colors.white, width: 2),
              ),
              child: const Icon(Icons.question_mark_rounded, size: 12),
            ),
            const SizedBox(width: 8),
            const Text('How this tool works?', style: TextStyle(fontSize: 16)),
          ],
        ),
        content: Text(
          '''This web application is designed for quick text synchronization between your devices.

Start Sharing: On the Welcome page, you begin by giving your temporary shared space a unique name (e.g., mynote).

Access & Sync: This action generates the dedicated Note page, which contains a full-screen text editor (${Uri.base}mynote).

Cross-Device Copying: You can now open this unique URL on any of your devices. Anything typed or pasted into the text field on one device instantly appears on the others, allowing you to seamlessly copy text, links, or code snippets from, say, your desktop to your phone.

Remember: Since any text entered is stored and accessible by anyone with that specific note URL, do not share sensitive information.''',
          textAlign: .justify,
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close'))],
      ),
    );
  }
}

void showDisclaimerDialog(BuildContext context) {
  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: Row(
        children: [
          Icon(Icons.warning_rounded, color: Theme.of(context).colorScheme.error),
          const SizedBox(width: 8),
          const Text('Disclaimer', style: TextStyle(fontSize: 16)),
        ],
      ),
      content: const Text(
        'This tool is designed for temporary text sharing. Never share sensitive data like passwords, keys or financial data. The data can be accessed by anyone who has the Note URL.',
        textAlign: .justify,
      ),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close'))],
    ),
  );
}
