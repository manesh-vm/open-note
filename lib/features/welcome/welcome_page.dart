import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:open_note/core/theme/tokens.dart';
import 'package:open_note/features/notes/domain/note_name.dart';
import 'package:open_note/features/welcome/info_sheets.dart';
import 'package:open_note/shared/app_config.dart';
import 'package:open_note/shared/external_link.dart';

class WelcomePage extends StatefulWidget {
  const WelcomePage({super.key, this.invalidName = false});

  /// True when the user landed here from a link with an invalid note name.
  final bool invalidName;

  @override
  State<WelcomePage> createState() => _WelcomePageState();
}

class _WelcomePageState extends State<WelcomePage> {
  static final String _nameRule = 'Use ${NoteName.minLength}-${NoteName.maxLength} letters, numbers, - or _';

  final TextEditingController _controller = TextEditingController();
  late String? _error = widget.invalidName ? 'That note name is not valid. $_nameRule' : null;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _open() {
    final name = NoteName.normalize(_controller.text);
    if (!NoteName.isValid(name)) {
      setState(() => _error = _nameRule);
      return;
    }
    setState(() => _error = null);
    context.go('/$name');
  }

  void _generate() {
    setState(() {
      _error = null;
      _controller.text = NoteName.generate();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 480),
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0, end: 1),
                      duration: AppMotion.normal * 2,
                      curve: AppMotion.curve,
                      builder: (context, t, child) => Opacity(
                        opacity: t,
                        child: Transform.translate(offset: Offset(0, (1 - t) * 12), child: child),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 56,
                            height: 56,
                            decoration: BoxDecoration(
                              color: scheme.primary,
                              borderRadius: BorderRadius.circular(AppRadius.lg),
                            ),
                            child: Icon(Icons.edit_note_rounded, size: 32, color: scheme.onPrimary),
                          ),
                          const SizedBox(height: AppSpacing.xl),
                          Text('Open Note', style: theme.textTheme.displaySmall, textAlign: TextAlign.center),
                          const SizedBox(height: AppSpacing.md),
                          Text(
                            'Copy text between your devices, instantly.',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyLarge?.copyWith(color: scheme.onSurfaceVariant),
                          ),
                          const SizedBox(height: AppSpacing.xxl + AppSpacing.sm),
                          TextField(
                            controller: _controller,
                            autocorrect: false,
                            enableSuggestions: false,
                            textInputAction: TextInputAction.go,
                            onChanged: (_) {
                              if (_error != null) setState(() => _error = null);
                            },
                            onSubmitted: (_) => _open(),
                            style: theme.textTheme.bodyLarge,
                            decoration: InputDecoration(
                              hintText: 'note-name',
                              hintStyle: theme.textTheme.bodyLarge?.copyWith(
                                color: scheme.onSurfaceVariant.withValues(alpha: 0.6),
                              ),
                              prefixIcon: Padding(
                                padding: const EdgeInsets.only(left: 24),
                                child: Align(
                                  widthFactor: 1,
                                  child: Text(
                                    '${AppConfig.displayHost}/',
                                    style: theme.textTheme.bodyLarge?.copyWith(color: scheme.onSurfaceVariant),
                                  ),
                                ),
                              ),
                              errorText: _error,
                              errorMaxLines: 2,
                              filled: true,
                              fillColor: scheme.surfaceContainerHigh,
                              contentPadding: const EdgeInsets.fromLTRB(24, 16, 8, 16),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(AppRadius.pill),
                                borderSide: BorderSide.none,
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(AppRadius.pill),
                                borderSide: BorderSide(color: scheme.primary, width: 2),
                              ),
                              errorBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(AppRadius.pill),
                                borderSide: BorderSide(color: scheme.error),
                              ),
                              focusedErrorBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(AppRadius.pill),
                                borderSide: BorderSide(color: scheme.error, width: 2),
                              ),
                              suffixIcon: Padding(
                                padding: const EdgeInsets.all(AppSpacing.xs),
                                child: IconButton.filled(
                                  tooltip: 'Open note',
                                  icon: const Icon(Icons.arrow_forward_rounded),
                                  onPressed: _open,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          TextButton.icon(
                            onPressed: _generate,
                            icon: const Icon(Icons.casino_outlined, size: 18),
                            label: const Text('Use a random name'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.lg),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Wrap(
                    alignment: WrapAlignment.center,
                    children: [
                      TextButton(onPressed: () => showHowItWorks(context), child: const Text('How it works')),
                      TextButton(onPressed: () => showDisclaimer(context), child: const Text('Disclaimer')),
                      TextButton(
                        onPressed: () => openExternalLink(AppConfig.repositoryUrl),
                        child: const Text('Source code'),
                      ),
                    ],
                  ),
                  Text(
                    'Designed and built by Manesh Mohanan',
                    style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant.withValues(alpha: 0.7)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
