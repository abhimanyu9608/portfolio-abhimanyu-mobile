import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

// ─── SKILLS ───────────────────────────────────────────────────────────────────
class SkillsSection extends StatelessWidget {
  const SkillsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final skills = AppData.skills;

    return Container(
      color: AppTheme.bg2,
      padding: EdgeInsets.symmetric(
          horizontal: w * 0.06, vertical: AppTheme.sectionV(w)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(number: '01', title: 'Technical Skills')
              .animate()
              .fadeIn()
              .slideY(begin: 0.3, end: 0),
          const SizedBox(height: 20),
          // Legend for the highlighted tags (replaces self-rated % bars).
          Row(
            children: [
              const TechTag(label: 'Flutter', featured: true),
              const SizedBox(width: 10),
              Text(
                '= core stack, used in production daily',
                style: GoogleFonts.jetBrainsMono(
                    fontSize: 11, color: AppTheme.textSecondary),
              ),
            ],
          ),
          const SizedBox(height: 28),
          for (var start = 0; start < skills.length; start += _cols(w)) ...[
            if (start > 0) const SizedBox(height: 16),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = start;
                      i < start + _cols(w) && i < skills.length;
                      i++) ...[
                    if (i > start) const SizedBox(width: 16),
                    SizedBox(
                      width: _cardWidth(w),
                      child: RevealOnScroll(
                        delay: Duration(milliseconds: (i - start) * 80),
                        child: _SkillCard(data: skills[i]),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  int _cols(double w) => w > 1100 ? 3 : (w > 700 ? 2 : 1);

  double _cardWidth(double w) {
    final cols = _cols(w);
    return (w * 0.88 - 16 * (cols - 1)) / cols;
  }
}

class _SkillCard extends StatefulWidget {
  final Map<String, dynamic> data;
  const _SkillCard({required this.data});

  @override
  State<_SkillCard> createState() => _SkillCardState();
}

class _SkillCardState extends State<_SkillCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final featured = List<String>.from(widget.data['featured'] ?? []);
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: _hovered ? AppTheme.border2 : AppTheme.border,
          ),
          boxShadow: _hovered
              ? [
                  BoxShadow(
                      color: AppTheme.accent.withOpacity(0.08), blurRadius: 30)
                ]
              : [],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: AppTheme.accentDim,
                borderRadius: BorderRadius.circular(9),
                border: Border.all(color: AppTheme.border),
              ),
              child: Center(
                child: Text(
                  widget.data['icon'] ?? '',
                  style: const TextStyle(fontSize: 17),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              widget.data['label'] ?? '',
              style: GoogleFonts.syne(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 5,
              runSpacing: 5,
              children: (widget.data['tags'] as List<dynamic>).map((t) {
                return TechTag(
                  label: t.toString(),
                  featured: featured.contains(t.toString()),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── EXPERIENCE ───────────────────────────────────────────────────────────────
class ExperienceSection extends StatelessWidget {
  const ExperienceSection({super.key});

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final exps = AppData.experience;

    return Container(
      color: AppTheme.bg,
      padding: EdgeInsets.symmetric(
          horizontal: w * 0.06, vertical: AppTheme.sectionV(w)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          const SectionHeader(number: '02', title: 'Experience')
              .animate()
              .fadeIn()
              .slideY(begin: 0.3, end: 0),
          const SizedBox(height: 32),
          ...exps.asMap().entries.map((e) {
            final isLast = e.key == exps.length - 1;
            return RevealOnScroll(
              // Each card triggers on its own visibility, so no per-index
              // delay (it made later cards lag up to 400ms behind).
              slideFrom: const Offset(0.05, 0),
              child: _ExpItem(
                data: e.value,
                isFirst: e.key == 0,
                isLast: isLast,
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _ExpItem extends StatelessWidget {
  final Map<String, dynamic> data;
  final bool isFirst;
  final bool isLast;

  const _ExpItem({
    required this.data,
    required this.isFirst,
    required this.isLast,
  });

  @override
  Widget build(BuildContext context) {
    final isCurrent = data['current'] == true;

    // IntrinsicHeight lets the timeline line stretch to the card's real
    // height, so consecutive dots are always connected.
    return IntrinsicHeight(
      child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Left: dot + vertical line
        SizedBox(
          width: 30,
          child: Column(
            children: [
              Container(
                width: 14,
                height: 14,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isCurrent ? AppTheme.accent : AppTheme.surface,
                  border: Border.all(color: AppTheme.accent, width: 2),
                  boxShadow: isCurrent
                      ? [
                          BoxShadow(
                            color: AppTheme.accent.withOpacity(0.5),
                            blurRadius: 12,
                          )
                        ]
                      : [],
                ),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 1,
                    color: AppTheme.border2,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(width: 16),
        // Right: card
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 20),
            child: _ExpCard(data: data),
          ),
        ),
      ],
      ),
    );
  }
}

class _ExpCard extends StatefulWidget {
  final Map<String, dynamic> data;
  const _ExpCard({required this.data});

  @override
  State<_ExpCard> createState() => _ExpCardState();
}

class _ExpCardState extends State<_ExpCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final tags = List<String>.from(widget.data['tags'] ?? []);
    final points = List<String>.from(widget.data['points'] ?? []);

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: _hovered ? AppTheme.border2 : AppTheme.border,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Role + period
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    widget.data['role'] ?? '',
                    style: GoogleFonts.syne(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppTheme.accentDim,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppTheme.border2),
                  ),
                  child: Text(
                    widget.data['period'] ?? '',
                    style: GoogleFonts.jetBrainsMono(
                      fontSize: 10,
                      color: AppTheme.accent,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            // Company
            Row(
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppTheme.green,
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    '${widget.data['company']}'
                    '${widget.data['location'] != '' ? ' · ${widget.data['location']}' : ''}',
                    style: GoogleFonts.jetBrainsMono(
                      fontSize: 12,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            // Bullet points
            ...points.map(
              (p) => Padding(
                padding: const EdgeInsets.only(bottom: 7),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        '\u25b8 ',
                        style: TextStyle(fontSize: 9, color: AppTheme.accent),
                      ),
                    ),
                    Expanded(child: _highlightMetrics(p)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            // Tags
            Wrap(
              spacing: 5,
              runSpacing: 5,
              children: tags
                  .map(
                    (t) => Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppTheme.bg3,
                        borderRadius: BorderRadius.circular(3),
                        border: Border.all(color: AppTheme.border),
                      ),
                      child: Text(
                        t,
                        style: GoogleFonts.jetBrainsMono(
                          fontSize: 10,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }

  // Numbers like "50,000+", "4.4★", "6 months" and "Zero critical" are the
  // most persuasive part of each bullet, so render them bold and bright.
  static final _metric = RegExp(
      // A bare number (e.g. "Sections 3 & 5") isn't a metric: require a
      // "+", "★" or a unit after it.
      r'(\d[\d,.]*(\+|★|\s(months?|years?|live apps|native Android apps|additional live apps))|Zero critical)');

  Widget _highlightMetrics(String text) {
    final base = GoogleFonts.syne(
      fontSize: 13.5,
      color: AppTheme.textSecondary,
      height: 1.6,
    );
    final bold = base.copyWith(
      color: AppTheme.textPrimary,
      fontWeight: FontWeight.w700,
    );
    final spans = <TextSpan>[];
    var last = 0;
    for (final m in _metric.allMatches(text)) {
      if (m.start > last) {
        spans.add(TextSpan(text: text.substring(last, m.start)));
      }
      spans.add(TextSpan(text: m.group(0), style: bold));
      last = m.end;
    }
    if (last < text.length) spans.add(TextSpan(text: text.substring(last)));
    return Text.rich(TextSpan(style: base, children: spans));
  }
}

// ─── APPS ─────────────────────────────────────────────────────────────────────
class AppsSection extends StatelessWidget {
  const AppsSection({super.key});

  static const _accentColors = [
    AppTheme.accent,
    AppTheme.green,
    AppTheme.amber,
    AppTheme.pink,
    AppTheme.purple,
    AppTheme.accent,
    AppTheme.green,
    AppTheme.amber,
  ];

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final apps = AppData.apps;

    return Container(
      color: AppTheme.bg2,
      padding: EdgeInsets.symmetric(
          horizontal: w * 0.06, vertical: AppTheme.sectionV(w)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          const SectionHeader(number: '03', title: 'Live Applications')
              .animate()
              .fadeIn()
              .slideY(begin: 0.3, end: 0),
          const SizedBox(height: 32),
          // Rows instead of a Wrap so every card in a row gets the same
          // height and the footers line up.
          for (var start = 0; start < apps.length; start += _cols(w)) ...[
            if (start > 0) const SizedBox(height: 16),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = start;
                      i < start + _cols(w) && i < apps.length;
                      i++) ...[
                    if (i > start) const SizedBox(width: 16),
                    SizedBox(
                      width: _cardWidth(w),
                      child: RevealOnScroll(
                        delay: Duration(milliseconds: (i - start) * 70),
                        child: _AppCard(
                          data: apps[i],
                          accentColor:
                              _accentColors[i % _accentColors.length],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  int _cols(double w) => w > 1100 ? 3 : (w > 700 ? 2 : 1);

  double _cardWidth(double w) {
    final cols = _cols(w);
    return (w * 0.88 - 16 * (cols - 1)) / cols;
  }
}

class _AppCard extends StatefulWidget {
  final Map<String, dynamic> data;
  final Color accentColor;
  const _AppCard({required this.data, required this.accentColor});

  @override
  State<_AppCard> createState() => _AppCardState();
}

class _AppCardState extends State<_AppCard> {
  bool _hovered = false;
  double _tiltX = 0;
  double _tiltY = 0;

  void _onHover(PointerEvent event) {
    final box = context.findRenderObject() as RenderBox?;
    if (box == null) return;
    final local = box.globalToLocal(event.position);
    final size = box.size;
    setState(() {
      _tiltX = -(local.dy / size.height - 0.5) * 0.12;
      _tiltY = (local.dx / size.width - 0.5) * 0.12;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() {
        _hovered = false;
        _tiltX = 0;
        _tiltY = 0;
      }),
      onHover: _onHover,
      child: Transform(
        alignment: Alignment.center,
        transform: Matrix4.identity()
          ..setEntry(3, 2, 0.001)
          ..rotateX(_tiltX)
          ..rotateY(_tiltY),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          padding: const EdgeInsets.all(24),
          transform: Matrix4.translationValues(0, _hovered ? -6 : 0, 0),
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: _hovered
                ? widget.accentColor.withOpacity(0.4)
                : AppTheme.border,
          ),
          boxShadow: _hovered
              ? [
                  BoxShadow(
                      color: Colors.black.withOpacity(0.4), blurRadius: 40)
                ]
              : [],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top colour bar on hover. Always laid out (just faded) so
            // hovering doesn't change the card's height.
            AnimatedOpacity(
              duration: const Duration(milliseconds: 200),
              opacity: _hovered ? 1 : 0,
              child: Container(
                height: 2,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [widget.accentColor, Colors.transparent],
                  ),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            // Icon + live badge
            Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    color: widget.accentColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppTheme.border),
                  ),
                  child: widget.data['iconAsset'] != null
                      ? Image.asset(
                          widget.data['iconAsset'] as String,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => _emojiIcon(),
                        )
                      : _emojiIcon(),
                ),
                const Spacer(),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppTheme.green.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: AppTheme.green.withOpacity(0.25),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _PulsingDot(color: AppTheme.green),
                      const SizedBox(width: 4),
                      Text(
                        widget.data['rating'] == 'Live'
                            ? 'LIVE'
                            : 'LIVE \u00b7 ${widget.data['rating']}',
                        style: GoogleFonts.jetBrainsMono(
                          fontSize: 9,
                          color: AppTheme.green,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              widget.data['name'] ?? '',
              style: GoogleFonts.syne(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              widget.data['desc'] ?? '',
              style: GoogleFonts.syne(
                fontSize: 12,
                color: AppTheme.textSecondary,
                height: 1.6,
              ),
            ),
            // Pushes the footer to the bottom so footers align across a row.
            const Spacer(),
            const SizedBox(height: 14),
            const Divider(color: AppTheme.border, height: 1),
            const SizedBox(height: 12),
            Row(
              children: [
                Text(
                  widget.data['users'] ?? '',
                  style: GoogleFonts.jetBrainsMono(
                    fontSize: 10,
                    color: AppTheme.green,
                  ),
                ),
                const Spacer(),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppTheme.bg3,
                    borderRadius: BorderRadius.circular(3),
                    border: Border.all(color: AppTheme.border),
                  ),
                  child: Text(
                    'Android',
                    style: GoogleFonts.jetBrainsMono(
                      fontSize: 9,
                      color: AppTheme.textMuted,
                    ),
                  ),
                ),
              ],
            ),
            if ((widget.data['url'] as String? ?? '').isNotEmpty) ...[
              const SizedBox(height: 12),
              _PlayStoreButton(
                url: widget.data['url'] as String,
                accentColor: widget.accentColor,
              ),
            ],
          ],
        ),
        ),
      ),
    );
  }

  Widget _emojiIcon() => Center(
        child: Text(
          widget.data['icon'] ?? '',
          style: const TextStyle(fontSize: 22),
        ),
      );
}

class _PlayStoreButton extends StatefulWidget {
  final String url;
  final Color accentColor;
  const _PlayStoreButton({required this.url, required this.accentColor});

  @override
  State<_PlayStoreButton> createState() => _PlayStoreButtonState();
}

class _PlayStoreButtonState extends State<_PlayStoreButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: () => launchUrl(
          Uri.parse(widget.url),
          mode: LaunchMode.externalApplication,
        ),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            color: _hovered
                ? widget.accentColor.withOpacity(0.12)
                : AppTheme.bg3,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
              color: _hovered
                  ? widget.accentColor.withOpacity(0.5)
                  : AppTheme.border,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '▶',
                style: TextStyle(
                  fontSize: 9,
                  color: _hovered ? widget.accentColor : AppTheme.textMuted,
                ),
              ),
              const SizedBox(width: 7),
              Text(
                'View on Play Store',
                style: GoogleFonts.jetBrainsMono(
                  fontSize: 10,
                  color: _hovered ? widget.accentColor : AppTheme.textMuted,
                  letterSpacing: 0.04,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PulsingDot extends StatefulWidget {
  final Color color;
  const _PulsingDot({required this.color});

  @override
  State<_PulsingDot> createState() => _PulsingDotState();
}

class _PulsingDotState extends State<_PulsingDot>
    with SingleTickerProviderStateMixin {
  late AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (_, __) => Container(
        width: 4,
        height: 4,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: widget.color,
          boxShadow: [
            BoxShadow(
              color: widget.color.withOpacity(_c.value * 0.8),
              blurRadius: 6,
            ),
          ],
        ),
      ),
    );
  }
}

// ─── EDUCATION ────────────────────────────────────────────────────────────────
class EducationSection extends StatelessWidget {
  const EducationSection({super.key});

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    return Container(
      color: AppTheme.bg,
      padding: EdgeInsets.symmetric(
          horizontal: w * 0.06, vertical: AppTheme.sectionV(w)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          const SectionHeader(number: '04', title: 'Education')
              .animate()
              .fadeIn()
              .slideY(begin: 0.3, end: 0),
          const SizedBox(height: 32),
          Wrap(
            spacing: 16,
            runSpacing: 16,
            children: AppData.education.asMap().entries.map((e) {
              return SizedBox(
                width: _cardWidth(w),
                child: _EduCard(data: e.value)
                    .animate(delay: (e.key * 100).ms)
                    .fadeIn()
                    .slideY(begin: 0.3, end: 0),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  double _cardWidth(double w) {
    // With a single entry, a half-width card looks intentional; a third-width
    // one looked like something was missing.
    final cols = AppData.education.length == 1 ? 2 : 3;
    if (w > 900) return (w * 0.88 - 16 * (cols - 1)) / cols;
    if (w > 600) return (w * 0.88 - 16) / 2;
    return w * 0.88;
  }
}

class _EduCard extends StatefulWidget {
  final Map<String, String> data;
  const _EduCard({required this.data});

  @override
  State<_EduCard> createState() => _EduCardState();
}

class _EduCardState extends State<_EduCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(22),
        transform: Matrix4.translationValues(0, _hovered ? -3 : 0, 0),
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: _hovered ? AppTheme.border2 : AppTheme.border,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              widget.data['degree'] ?? '',
              style: GoogleFonts.syne(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              widget.data['school'] ?? '',
              style: GoogleFonts.jetBrainsMono(
                fontSize: 12,
                color: AppTheme.textSecondary,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              widget.data['score'] ?? '',
              style: GoogleFonts.jetBrainsMono(
                fontSize: 14,
                color: AppTheme.accent,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── CONTACT ──────────────────────────────────────────────────────────────────
class ContactSection extends StatelessWidget {
  const ContactSection({super.key});

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final isMobile = w < 800;

    return Container(
      color: AppTheme.bg2,
      padding: EdgeInsets.symmetric(
          horizontal: w * 0.06, vertical: AppTheme.sectionV(w)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          const SectionHeader(number: '05', title: 'Get In Touch')
              .animate()
              .fadeIn()
              .slideY(begin: 0.3, end: 0),
          const SizedBox(height: 48),
          if (isMobile) ...[
            _buildLinks(context),
            const SizedBox(height: 32),
            _buildAvailCard(context),
          ] else
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _buildLinks(context)),
                const SizedBox(width: 48),
                Expanded(child: _buildAvailCard(context)),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildLinks(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          "Actively looking for Senior Flutter & Android roles in Noida, Delhi NCR. "
          "8+ years, 20+ shipped apps, 50K+ users. Let's build something great.",
          style: GoogleFonts.syne(
            fontSize: 15,
            color: AppTheme.textSecondary,
            height: 1.85,
          ),
        ).animate().fadeIn(delay: 200.ms),
        const SizedBox(height: 32),
        _ContactLink(
          iconData: Icons.mail_outline_rounded,
          label: 'abhik9608@gmail.com',
          url: 'mailto:abhik9608@gmail.com',
          copyValue: 'abhik9608@gmail.com',
        ).animate(delay: 300.ms).fadeIn().slideX(begin: -0.1, end: 0),
        _ContactLink(
          iconData: Icons.phone_outlined,
          label: '+91 8766389395',
          url: 'tel:+918766389395',
          copyValue: '+91 8766389395',
        ).animate(delay: 380.ms).fadeIn().slideX(begin: -0.1, end: 0),
        _ContactLink(
          icon: 'in',
          label: 'linkedin/abhimanyu-kumar-1768bb110',
          url: 'https://linkedin.com/in/abhimanyu-kumar-1768bb110',
        ).animate(delay: 460.ms).fadeIn().slideX(begin: -0.1, end: 0),
        _ContactLink(
          iconData: Icons.location_on_outlined,
          label: 'Noida, Uttar Pradesh, India',
          url: '',
        ).animate(delay: 540.ms).fadeIn().slideX(begin: -0.1, end: 0),
      ],
    );
  }

  Widget _buildAvailCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              _PulsingDot(color: AppTheme.green),
              const SizedBox(width: 8),
              Text(
                'Open to opportunities',
                style: GoogleFonts.jetBrainsMono(
                  fontSize: 11,
                  color: AppTheme.green,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'Senior / Lead Flutter Developer',
            style: GoogleFonts.syne(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: AppTheme.textPrimary,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Looking for product companies and MNCs with interesting mobile engineering challenges. '
            'Immediate joiner. Noida / Delhi NCR preferred.',
            style: GoogleFonts.syne(
              fontSize: 13,
              color: AppTheme.textSecondary,
              height: 1.7,
            ),
          ),
          const SizedBox(height: 22),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              'Flutter / Dart',
              'Android Native',
              'Fintech',
              'Biometric / KYC',
              'BLoC \u00b7 Riverpod',
              'Team Lead',
            ]
                .map(
                  (t) => Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                    decoration: BoxDecoration(
                      color: AppTheme.bg3,
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: AppTheme.border),
                    ),
                    child: Text(
                      t,
                      style: GoogleFonts.jetBrainsMono(
                        fontSize: 10,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 22),
          SizedBox(
            width: double.infinity,
            child: GlowButton(
              icon: Icons.mail_outline_rounded,
              label: 'Send a Message',
              onTap: () => launchUrl(Uri.parse('mailto:abhik9608@gmail.com')),
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.2, end: 0);
  }
}

class _ContactLink extends StatefulWidget {
  final String label, url;

  /// Short text badge (e.g. "in"). Ignored when [iconData] is set.
  final String icon;

  /// Material icon for the badge; preferred over symbol characters, which
  /// render as empty boxes until a fallback font loads.
  final IconData? iconData;

  /// When set, shows a "copy" button that puts this value on the clipboard
  /// (for visitors without a mail/phone app set up).
  final String? copyValue;
  const _ContactLink({
    this.icon = '',
    this.iconData,
    required this.label,
    required this.url,
    this.copyValue,
  });

  @override
  State<_ContactLink> createState() => _ContactLinkState();
}

// ─── PROCESS ──────────────────────────────────────────────────────────────────
class ProcessSection extends StatelessWidget {
  const ProcessSection({super.key});

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final isMobile = w < 800;
    final steps = AppData.process;

    return Container(
      color: AppTheme.bg2,
      padding: EdgeInsets.symmetric(
          horizontal: w * 0.06, vertical: AppTheme.sectionV(w)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          RevealOnScroll(
            child: const SectionHeader(number: '→', title: 'How I Build'),
          ),
          const SizedBox(height: 32),
          if (isMobile)
            Column(
              children: steps.asMap().entries.map((e) {
                return RevealOnScroll(
                  delay: Duration(milliseconds: e.key * 100),
                  child: _ProcessStep(
                      data: e.value, isLast: e.key == steps.length - 1),
                );
              }).toList(),
            )
          else
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: steps.asMap().entries.map((e) {
                return Expanded(
                  child: RevealOnScroll(
                    delay: Duration(milliseconds: e.key * 100),
                    child: _ProcessStep(
                        data: e.value,
                        isLast: e.key == steps.length - 1,
                        horizontal: true),
                  ),
                );
              }).toList(),
            ),
        ],
      ),
    );
  }
}

class _ProcessStep extends StatefulWidget {
  final Map<String, dynamic> data;
  final bool isLast;
  final bool horizontal;

  const _ProcessStep(
      {required this.data, required this.isLast, this.horizontal = false});

  @override
  State<_ProcessStep> createState() => _ProcessStepState();
}

class _ProcessStepState extends State<_ProcessStep> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final tags = List<String>.from(widget.data['tags'] ?? []);
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: Padding(
        padding: widget.horizontal
            ? const EdgeInsets.only(right: 12)
            : const EdgeInsets.only(bottom: 16),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: _hovered ? AppTheme.surface2 : AppTheme.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: _hovered ? AppTheme.border2 : AppTheme.border,
            ),
            boxShadow: _hovered
                ? [
                    BoxShadow(
                        color: AppTheme.accent.withOpacity(0.06),
                        blurRadius: 24)
                  ]
                : [],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Text(widget.data['step'] ?? '',
                      style: GoogleFonts.jetBrainsMono(
                          fontSize: 10, color: AppTheme.accent)),
                  const Spacer(),
                  Text(widget.data['icon'] ?? '',
                      style: const TextStyle(fontSize: 20)),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                widget.data['title'] ?? '',
                style: GoogleFonts.syne(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary),
              ),
              const SizedBox(height: 8),
              Text(
                widget.data['desc'] ?? '',
                style: GoogleFonts.syne(
                    fontSize: 12,
                    color: AppTheme.textSecondary,
                    height: 1.65),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 5,
                runSpacing: 5,
                children: tags
                    .map((t) => Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppTheme.accentDim,
                            borderRadius: BorderRadius.circular(3),
                            border: Border.all(color: AppTheme.border2),
                          ),
                          child: Text(t,
                              style: GoogleFonts.jetBrainsMono(
                                  fontSize: 9, color: AppTheme.accent)),
                        ))
                    .toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── PHONE SHOWCASE ───────────────────────────────────────────────────────────
class PhoneShowcaseSection extends StatefulWidget {
  const PhoneShowcaseSection({super.key});

  @override
  State<PhoneShowcaseSection> createState() => _PhoneShowcaseSectionState();
}

class _PhoneShowcaseSectionState extends State<PhoneShowcaseSection>
    with TickerProviderStateMixin {
  late PageController _pageCtrl;
  late AnimationController _autoCtrl;
  int _currentPage = 0;

  // All screenshots are bundled locally: the Play Store CDN links we used to
  // hotlink expired (HTTP 400) and left the phone screen blank.
  static const _kSlides = [
    (
      name: 'Capricorn Customer',
      color: Color(0xFF00D4FF),
      shots: [
        'assets/screenshots/capricorn_1.webp',
        'assets/screenshots/capricorn_2.webp',
        'assets/screenshots/capricorn_3.webp',
      ],
    ),
    (
      name: 'eSign.Digital',
      color: Color(0xFF00FF88),
      shots: ['assets/screenshots/esign.webp'],
    ),
    (
      name: 'AuthTech Authenticator',
      color: Color(0xFFFFAA00),
      shots: ['assets/screenshots/authtech.webp'],
    ),
    (
      name: 'Locker.Digital',
      color: Color(0xFFFF4488),
      shots: ['assets/screenshots/locker.webp'],
    ),
  ];
  static final _kCount = _kSlides.length;
  static final _kColors = [for (final s in _kSlides) s.color];

  bool _precached = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Decode every screenshot up front so slide/screenshot changes never
    // flash an empty screen.
    if (!_precached) {
      _precached = true;
      for (final s in _kSlides) {
        for (final path in s.shots) {
          precacheImage(AssetImage(path), context);
        }
      }
    }
  }

  @override
  void initState() {
    super.initState();
    _pageCtrl = PageController();
    _autoCtrl =
        AnimationController(vsync: this, duration: const Duration(seconds: 4))
          ..addStatusListener((s) {
            if (s == AnimationStatus.completed && mounted) {
              final next = (_currentPage + 1) % _kCount;
              _pageCtrl.animateToPage(next,
                  duration: const Duration(milliseconds: 500),
                  curve: Curves.easeInOut);
              setState(() => _currentPage = next);
              _autoCtrl.reset();
              _autoCtrl.forward();
            }
          });
    _autoCtrl.forward();
  }

  @override
  void dispose() {
    _pageCtrl.dispose();
    _autoCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final isMobile = w < 900;

    return Container(
      color: AppTheme.bg,
      padding: EdgeInsets.symmetric(
          horizontal: w * 0.06, vertical: AppTheme.sectionV(w) - 12),
      child: isMobile
          ? Column(mainAxisSize: MainAxisSize.min, children: [
              _buildLabel(),
              const SizedBox(height: 48),
              _buildPhone(w),
            ])
          : Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(flex: 5, child: _buildLabel()),
                const SizedBox(width: 40),
                Expanded(flex: 4, child: Center(child: _buildPhone(w))),
              ],
            ),
    );
  }

  Widget _buildLabel() {
    return RevealOnScroll(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('// showcase',
              style: GoogleFonts.jetBrainsMono(
                  fontSize: 11, color: AppTheme.accent, letterSpacing: 0.1)),
          const SizedBox(height: 12),
          ShaderMask(
            shaderCallback: (b) => const LinearGradient(
              colors: [Colors.white, AppTheme.accent],
            ).createShader(b),
            child: Text(
              'Apps That\nShip & Scale',
              style: GoogleFonts.syne(
                  fontSize: 36,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  height: 1.1),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            '8 years of production mobile apps — fintech, digital identity, e-commerce, entertainment and enterprise.',
            style: GoogleFonts.syne(
                fontSize: 14,
                color: AppTheme.textSecondary,
                height: 1.8),
          ),
          const SizedBox(height: 24),
          // Dot indicators
          Row(
            children: List.generate(_kCount, (i) {
              return GestureDetector(
                onTap: () {
                  _pageCtrl.animateToPage(i,
                      duration: const Duration(milliseconds: 400),
                      curve: Curves.easeInOut);
                  setState(() => _currentPage = i);
                  _autoCtrl.reset();
                  _autoCtrl.forward();
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  margin: const EdgeInsets.only(right: 8),
                  width: i == _currentPage ? 24 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: i == _currentPage
                        ? AppTheme.accent
                        : AppTheme.textMuted,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildPhone(double w) {
    const phoneW = 240.0;
    const phoneH = 480.0;

    return RevealOnScroll(
      slideFrom: const Offset(0, 0.1),
      child: SizedBox(
        width: phoneW + 40,
        height: phoneH + 40,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Glow behind phone
            Container(
              width: phoneW,
              height: phoneH,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(36),
                boxShadow: [
                  BoxShadow(
                    color: _kColors[_currentPage].withOpacity(0.15),
                    blurRadius: 60,
                    spreadRadius: 10,
                  ),
                ],
              ),
            ),
            // Phone body
            Container(
              width: phoneW,
              height: phoneH,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(36),
                color: AppTheme.surface,
                border: Border.all(
                  color: _kColors[_currentPage].withOpacity(0.35),
                  width: 2,
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(34),
                child: Column(
                  children: [
                    // Notch bar
                    Container(
                      height: 28,
                      color: AppTheme.surface2,
                      child: Center(
                        child: Container(
                          width: 60,
                          height: 10,
                          decoration: BoxDecoration(
                            color: AppTheme.bg,
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                    ),
                    // Screen
                    Expanded(
                      child: PageView.builder(
                        controller: _pageCtrl,
                        onPageChanged: (i) =>
                            setState(() => _currentPage = i),
                        itemCount: _kCount,
                        itemBuilder: (_, i) => _AppScreenshots(
                          urls: _kSlides[i].shots,
                          color: _kSlides[i].color,
                          name: _kSlides[i].name,
                        ),
                      ),
                    ),
                    // Home bar
                    Container(
                      height: 24,
                      color: AppTheme.surface2,
                      child: Center(
                        child: Container(
                          width: 72,
                          height: 5,
                          decoration: BoxDecoration(
                            color: AppTheme.textMuted,
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Side button
            Positioned(
              right: 10,
              top: 120,
              child: Container(
                  width: 3,
                  height: 40,
                  decoration: BoxDecoration(
                      color: AppTheme.surface3,
                      borderRadius: BorderRadius.circular(2))),
            ),
          ],
        ),
      ),
    );
  }

}

// ──────────────────── Phone showcase: real Play Store screenshots ─────────────

class _AppScreenshots extends StatefulWidget {
  final List<String> urls;
  final Color color;
  final String name;

  const _AppScreenshots(
      {required this.urls, required this.color, required this.name});

  @override
  State<_AppScreenshots> createState() => _AppScreenshotsState();
}

class _AppScreenshotsState extends State<_AppScreenshots> {
  int _current = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    if (widget.urls.length > 1) {
      _timer = Timer.periodic(const Duration(milliseconds: 2000), (_) {
        if (mounted) {
          setState(
              () => _current = (_current + 1) % widget.urls.length);
        }
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  ImageProvider _provider(String url) => url.startsWith('assets/')
      ? AssetImage(url) as ImageProvider
      : NetworkImage(url);

  @override
  Widget build(BuildContext context) {
    final url = widget.urls[_current];
    return Stack(
      fit: StackFit.expand,
      children: [
        // Container + DecorationImage reliably fills any tight constraints
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 700),
          child: Container(
            key: ValueKey(_current),
            decoration: BoxDecoration(
              color: AppTheme.surface,
              image: DecorationImage(
                image: _provider(url),
                fit: BoxFit.cover,
                onError: (_, __) {},
              ),
            ),
          ),
        ),
        // Bottom gradient: app name + screenshot dot indicators
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: Container(
            padding: const EdgeInsets.fromLTRB(10, 28, 10, 10),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
                colors: [
                  Colors.black.withOpacity(0.88),
                  Colors.transparent,
                ],
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    widget.name,
                    style: GoogleFonts.jetBrainsMono(
                        fontSize: 8,
                        fontWeight: FontWeight.w700,
                        color: widget.color),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (widget.urls.length > 1)
                  Row(
                    children: List.generate(
                      widget.urls.length,
                      (i) => AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        width: i == _current ? 14 : 5,
                        height: 5,
                        margin: const EdgeInsets.only(left: 3),
                        decoration: BoxDecoration(
                          color: i == _current
                              ? widget.color
                              : Colors.white38,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}


class _ContactLinkState extends State<_ContactLink> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: MouseRegion(
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        cursor: widget.url.isNotEmpty
            ? SystemMouseCursors.click
            : SystemMouseCursors.basic,
        child: GestureDetector(
          onTap: widget.url.isNotEmpty
              ? () => launchUrl(Uri.parse(widget.url))
              : null,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            transform: Matrix4.translationValues(_hovered ? 6 : 0, 0, 0),
            decoration: BoxDecoration(
              color: AppTheme.surface,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: _hovered ? AppTheme.accent : AppTheme.border,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: AppTheme.accentDim,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppTheme.border),
                  ),
                  child: Center(
                    child: widget.iconData != null
                        ? Icon(widget.iconData,
                            size: 16, color: AppTheme.accent)
                        : Text(
                            widget.icon,
                            style: GoogleFonts.jetBrainsMono(
                              fontSize: 12,
                              color: AppTheme.accent,
                            ),
                          ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    widget.label,
                    style: GoogleFonts.jetBrainsMono(
                      fontSize: 11,
                      color:
                          _hovered ? AppTheme.accent : AppTheme.textSecondary,
                      letterSpacing: 0.04,
                    ),
                  ),
                ),
                if (widget.copyValue != null) _buildCopyButton(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  bool _copied = false;
  Timer? _copiedTimer;

  @override
  void dispose() {
    _copiedTimer?.cancel();
    super.dispose();
  }

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: widget.copyValue!));
    if (!mounted) return;
    setState(() => _copied = true);
    _copiedTimer?.cancel();
    _copiedTimer = Timer(const Duration(seconds: 2), () {
      if (mounted) setState(() => _copied = false);
    });
  }

  Widget _buildCopyButton() {
    // Its own GestureDetector wins the tap, so copying doesn't also open
    // the mailto:/tel: link of the surrounding row.
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: _copy,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: _copied ? AppTheme.greenDim : AppTheme.bg3,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(
              color: _copied
                  ? AppTheme.green.withOpacity(0.4)
                  : AppTheme.border2,
            ),
          ),
          child: Text(
            _copied ? '✓ copied' : 'copy',
            style: GoogleFonts.jetBrainsMono(
              fontSize: 10,
              color: _copied ? AppTheme.green : AppTheme.accent,
            ),
          ),
        ),
      ),
    );
  }
}