import 'package:floating_palette/floating_palette_legacy.dart';
import 'package:flutter/material.dart';

import '../events/text_selection_events.dart';
import '../theme/brand.dart';

/// Palette that displays the currently selected text with quick-action buttons.
///
/// Receives [TextUpdateEvent] from the host and shows the text. Action buttons
/// send [ReplaceTextEvent] back to the host, which replaces the selection in
/// the originating app.
class TextSelectionPalette extends StatefulWidget {
  const TextSelectionPalette({super.key});

  @override
  State<TextSelectionPalette> createState() => _TextSelectionPaletteState();
}

class _TextSelectionPaletteState extends State<TextSelectionPalette> {
  String _text = '';
  String _appName = '';

  @override
  void initState() {
    super.initState();
    if (PaletteContext.isInPalette) {
      PaletteContext.current.on<TextUpdateEvent>(_onTextUpdate);
    }
  }

  void _onTextUpdate(TextUpdateEvent event) {
    setState(() {
      _text = event.text;
      _appName = event.appName;
    });
  }

  void _replace(String text) {
    PaletteContext.current.emit(ReplaceTextEvent(text: text));
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(),
      home: PaletteScaffold(
        decoration: BoxDecoration(
          color: const Color(0xFF1E1E2E),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: const Color(0xFF3A3A4A),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.5),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: SizedBox(
          width: 320,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (_appName.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(
                      _appName,
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF888899),
                        fontWeight: FontWeight.w500,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                Text(
                  _text.isEmpty ? '...' : _text,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFFE0E0F0),
                    height: 1.4,
                  ),
                  maxLines: 4,
                  overflow: TextOverflow.ellipsis,
                ),
                if (_text.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  const Divider(color: Color(0xFF2A2A3A), height: 1),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      _ActionChip(
                        label: 'UPPERCASE',
                        onTap: () => _replace(_text.toUpperCase()),
                      ),
                      _ActionChip(
                        label: 'lowercase',
                        onTap: () => _replace(_text.toLowerCase()),
                      ),
                      _ActionChip(
                        label: 'Title Case',
                        onTap: () => _replace(_toTitleCase(_text)),
                      ),
                      _ActionChip(
                        label: 'Reverse',
                        onTap: () =>
                            _replace(String.fromCharCodes(_text.runes.toList().reversed)),
                      ),
                      _ActionChip(
                        label: 'Trim',
                        onTap: () => _replace(_text.trim()),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _toTitleCase(String text) {
    return text.replaceAllMapped(
      RegExp(r'\b\w'),
      (m) => m.group(0)!.toUpperCase(),
    );
  }
}

class _ActionChip extends StatefulWidget {
  final String label;
  final VoidCallback onTap;

  const _ActionChip({required this.label, required this.onTap});

  @override
  State<_ActionChip> createState() => _ActionChipState();
}

class _ActionChipState extends State<_ActionChip> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: _hovered
                ? FPColors.primary.withValues(alpha: 0.2)
                : const Color(0xFF2A2A3A),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
              color: _hovered ? FPColors.primary : const Color(0xFF3A3A4A),
            ),
          ),
          child: Text(
            widget.label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: _hovered ? FPColors.primary : const Color(0xFFAAAAAA),
            ),
          ),
        ),
      ),
    );
  }
}
