import 'package:flutter/material.dart';

/// Compact liquid-glass search, recreated natively from the
/// GlassSearch demo: a 48px glass pill field; when focused or
/// typing, droplet layer chips bud out below it (Sections /
/// Companies / Questions) and results grow underneath.
enum SearchScope { sections, companies, questions }

class GlassSearch extends StatefulWidget {
  const GlassSearch({
    super.key,
    required this.controller,
    required this.scope,
    required this.onScopeChanged,
  });

  final TextEditingController controller;
  final SearchScope scope;
  final ValueChanged<SearchScope> onScopeChanged;

  @override
  State<GlassSearch> createState() => _GlassSearchState();
}

class _GlassSearchState extends State<GlassSearch> {
  bool _focused = false;

  static const _layers = <(SearchScope, String)>[
    (SearchScope.sections, 'Sections'),
    (SearchScope.companies, 'Companies'),
    (SearchScope.questions, 'Questions'),
  ];

  @override
  Widget build(BuildContext context) {
    final showLayers = _focused || widget.controller.text.isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: 48,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF232327), Color(0xFF121214)],
            ),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
                color: Colors.white.withValues(alpha: _focused ? 0.4 : 0.22)),
          ),
          child: Focus(
            onFocusChange: (f) => setState(() => _focused = f),
            child: TextField(
              controller: widget.controller,
              style: const TextStyle(color: Color(0xFFF6F6F7), fontSize: 14),
              cursorColor: const Color(0xFFD8D8DC),
              decoration: InputDecoration(
                hintText: 'Search questions',
                hintStyle: const TextStyle(color: Color(0xFF99999F)),
                prefixIcon: const Icon(Icons.search_rounded,
                    color: Color(0xFF99999F), size: 20),
                suffixIcon: widget.controller.text.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.close_rounded, size: 18),
                        color: const Color(0xFF99999F),
                        onPressed: widget.controller.clear),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
          alignment: Alignment.topLeft,
          child: !showLayers
              ? const SizedBox.shrink()
              : Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Row(
                    children: [
                      for (var i = 0; i < _layers.length; i++) ...[
                        // Droplets bud out one after another.
                        TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0, end: 1),
                          duration: Duration(milliseconds: 220 + i * 90),
                          curve: Curves.easeOutBack,
                          builder: (_, t, child) => Transform.scale(
                              scale: t.clamp(0, 1),
                              alignment: Alignment.topLeft,
                              child: child),
                          child: _DropletChip(
                            label: _layers[i].$2,
                            selected: widget.scope == _layers[i].$1,
                            onTap: () => widget.onScopeChanged(_layers[i].$1),
                          ),
                        ),
                        if (i != _layers.length - 1) const SizedBox(width: 8),
                      ],
                    ],
                  ),
                ),
        ),
      ],
    );
  }
}

class _DropletChip extends StatelessWidget {
  const _DropletChip(
      {required this.label, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          height: 32,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            gradient: selected
                ? const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFF3A3A40), Color(0xFF17171A)],
                  )
                : null,
            color: selected ? null : const Color(0xFF111113),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
                color: Colors.white.withValues(alpha: selected ? 0.4 : 0.16)),
          ),
          child: Text(label,
              style: TextStyle(
                  color: selected
                      ? const Color(0xFFF6F6F7)
                      : const Color(0xFF99999F),
                  fontSize: 12.5,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500)),
        ),
      );
}
