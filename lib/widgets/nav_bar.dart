import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import '../theme/app_theme.dart';

class NavBar extends StatefulWidget {
  final ScrollController scrollController;
  final List<GlobalKey> sectionKeys;
  final int activeIndex;

  const NavBar({
    super.key,
    required this.scrollController,
    required this.sectionKeys,
    required this.activeIndex,
  });

  @override
  State<NavBar> createState() => _NavBarState();
}

class _NavBarState extends State<NavBar> {
  bool _hireHovered = false;
  bool _ghHovered = false;

  /// Must match the order of `sectionKeys` passed in by HomeScreen.
  static const navItems = [
    'showcase',
    'process',
    'skills',
    'experience',
    'apps',
    'education',
    'contact',
  ];

  /// Below this width the inline links don't fit; show a menu instead.
  static const _inlineLinksMinWidth = 1180.0;

  void _scrollTo(int index) {
    final key = widget.sectionKeys[index];
    final ctx = key.currentContext;
    if (ctx == null) return;
    Scrollable.ensureVisible(ctx,
        duration: const Duration(milliseconds: 600), curve: Curves.easeInOut);
  }

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    return Container(
      height: 68,
      color: AppTheme.bg.withOpacity(0.92),
      child: Container(
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: AppTheme.border)),
        ),
        padding: EdgeInsets.symmetric(horizontal: w < 600 ? 16 : 40),
        child: Row(
          children: [
            // Logo
            Text(
              '{ AK.dev }',
              style: GoogleFonts.jetBrainsMono(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppTheme.accent,
                letterSpacing: 0.08,
              ),
            ),
            const Spacer(),

            // Nav links (inline on wide screens, menu otherwise)
            if (w >= _inlineLinksMinWidth)
              ...navItems.asMap().entries.map((e) {
                return _NavLink(
                  label: e.value,
                  active: widget.activeIndex == e.key,
                  onTap: () => _scrollTo(e.key),
                );
              })
            else
              _buildMenu(),

            const SizedBox(width: 16),

            // GitHub button
            if (w > 600)
              MouseRegion(
                onEnter: (_) => setState(() => _ghHovered = true),
                onExit: (_) => setState(() => _ghHovered = false),
                cursor: SystemMouseCursors.click,
                child: GestureDetector(
                  onTap: () =>
                      launchUrl(Uri.parse(AppData.github)),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 9),
                    decoration: BoxDecoration(
                      color: _ghHovered
                          ? AppTheme.surface2
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(
                        color: _ghHovered
                            ? AppTheme.border2
                            : AppTheme.border,
                      ),
                    ),
                    child: Text(
                      '⌥ GitHub',
                      style: GoogleFonts.jetBrainsMono(
                        fontSize: 11,
                        color: _ghHovered
                            ? AppTheme.textPrimary
                            : AppTheme.textSecondary,
                        letterSpacing: 0.06,
                      ),
                    ),
                  ),
                ),
              ),

            const SizedBox(width: 10),

            // Hire me button
            MouseRegion(
              onEnter: (_) => setState(() => _hireHovered = true),
              onExit: (_) => setState(() => _hireHovered = false),
              cursor: SystemMouseCursors.click,
              child: GestureDetector(
                onTap: () =>
                    launchUrl(Uri.parse('mailto:${AppData.email}')),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 9),
                  decoration: BoxDecoration(
                    color:
                        _hireHovered ? AppTheme.accent : Colors.transparent,
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: AppTheme.accent),
                  ),
                  child: Text(
                    './hire_me',
                    style: GoogleFonts.jetBrainsMono(
                      fontSize: 11,
                      color:
                          _hireHovered ? AppTheme.bg : AppTheme.accent,
                      letterSpacing: 0.08,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenu() {
    final active = widget.activeIndex;
    return PopupMenuButton<int>(
      tooltip: 'Sections',
      offset: const Offset(0, 48),
      color: AppTheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: const BorderSide(color: AppTheme.border2),
      ),
      onSelected: _scrollTo,
      itemBuilder: (_) => [
        for (var i = 0; i < navItems.length; i++)
          PopupMenuItem<int>(
            value: i,
            height: 40,
            child: Text(
              '${i == active ? '▸' : ' '} ${navItems[i]}',
              style: GoogleFonts.jetBrainsMono(
                fontSize: 12,
                color: i == active ? AppTheme.accent : AppTheme.textSecondary,
              ),
            ),
          ),
      ],
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: AppTheme.border),
        ),
        child: Text(
          active >= 0 ? '≡ ${navItems[active]}' : '≡ menu',
          style: GoogleFonts.jetBrainsMono(
            fontSize: 11,
            color: active >= 0 ? AppTheme.accent : AppTheme.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _NavLink extends StatefulWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _NavLink(
      {required this.label, required this.active, required this.onTap});

  @override
  State<_NavLink> createState() => _NavLinkState();
}

class _NavLinkState extends State<_NavLink> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final highlighted = _hovered || widget.active;
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onTap,
        child: Container(
          margin: const EdgeInsets.only(right: 28),
          padding: const EdgeInsets.only(bottom: 2),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: highlighted ? AppTheme.accent : Colors.transparent,
                width: 1,
              ),
            ),
          ),
          child: Text(
            widget.label,
            style: GoogleFonts.jetBrainsMono(
              fontSize: 11,
              color: highlighted
                  ? AppTheme.accent
                  : AppTheme.textSecondary,
              letterSpacing: 0.06,
            ),
          ),
        ),
      ),
    );
  }
}
