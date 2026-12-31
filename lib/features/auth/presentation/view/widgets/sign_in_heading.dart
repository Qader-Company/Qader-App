import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import '../../../../../core/widgets/qader_design.dart';
import '../../../domain/entities/account_role.dart';
import 'role_icon.dart';

/// Whose sign-in this is. Not as in Figma, where both roles share one plain
/// heading: a talent on the company sign-in could not tell why their account
/// was refused. It fades and slides in once, when the screen has
/// opened.
class SignInHeading extends StatelessWidget {
  const SignInHeading({super.key, required this.role});
  final AccountRole role;

  @override
  Widget build(BuildContext context) {
    final key = switch (role) {
      AccountRole.client => 'sign_in_company',
      AccountRole.talent => 'sign_in_talent',
    };
    return _Entrance(
      builder: (accent) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.blueSoft, AppColors.paleBlue],
          ),
          border: Border.all(color: AppColors.blueBorder),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                RoleIcon(role, background: Colors.white),
                const SizedBox(width: 12),
                Expanded(
                  // One line on narrow phones too: smaller, not wrapped.
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerStart,
                    child: _Title(
                      template: key.tr(context: context),
                      who: '${key}_who',
                      accent: accent,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              '${key}_hint'.tr(context: context),
              style: const TextStyle(
                fontSize: 13,
                height: 20 / 13,
                color: AppColors.neutral600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The title, with the word that fills its `{who}` standing out.
class _Title extends StatelessWidget {
  const _Title({
    required this.template,
    required this.who,
    required this.accent,
  });
  final String template;

  /// Translation key of the word that stands out.
  final String who;
  final Animation<double> accent;

  static const _style = TextStyle(
    fontSize: 24,
    height: 1.5,
    fontWeight: FontWeight.w600,
    color: QaderDesign.ink,
  );

  @override
  Widget build(BuildContext context) {
    final parts = template.split('{who}');
    if (parts.length < 2) return Text(template, style: _style);
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(text: parts.first),
          WidgetSpan(
            alignment: PlaceholderAlignment.baseline,
            baseline: TextBaseline.alphabetic,
            child: _AccentWord(who.tr(context: context), accent: accent),
          ),
          TextSpan(text: parts.last),
        ],
      ),
      style: _style,
    );
  }
}

/// A word in the brand's blues that rises into place while a fine line is
/// drawn under it, in the reading direction.
class _AccentWord extends StatelessWidget {
  const _AccentWord(this.word, {required this.accent});
  final String word;
  final Animation<double> accent;

  static const _colors = [
    AppColors.primaryNavy,
    AppColors.primary,
    AppColors.blue,
  ];

  @override
  Widget build(BuildContext context) {
    final appear = accent.drive(
      CurveTween(curve: const Interval(0, 0.6, curve: Curves.easeOutCubic)),
    );
    return CustomPaint(
      painter: _UnderlinePainter(
        accent.drive(
          CurveTween(
            curve: const Interval(0.3, 1, curve: Curves.easeInOutCubic),
          ),
        ),
        direction: Directionality.of(context),
        colors: _colors,
      ),
      child: Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: FadeTransition(
          opacity: appear,
          child: SlideTransition(
            position: appear.drive(
              Tween(begin: const Offset(0, 0.25), end: Offset.zero),
            ),
            child: ShaderMask(
              blendMode: BlendMode.srcIn,
              shaderCallback: (bounds) => const LinearGradient(
                begin: AlignmentDirectional.centerStart,
                end: AlignmentDirectional.centerEnd,
                colors: _colors,
              ).createShader(bounds, textDirection: Directionality.of(context)),
              child: Text(
                word,
                style: _Title._style.copyWith(
                  fontWeight: FontWeight.w700,
                  // Only a mask for the gradient.
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A slightly arched line along the bottom, drawn as far as [progress].
class _UnderlinePainter extends CustomPainter {
  _UnderlinePainter(
    this.progress, {
    required this.direction,
    required this.colors,
  }) : super(repaint: progress);
  final Animation<double> progress;
  final TextDirection direction;
  final List<Color> colors;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress.value == 0) return;
    if (direction == TextDirection.rtl) {
      canvas
        ..translate(size.width, 0)
        ..scale(-1, 1);
    }
    final line = Path()
      ..moveTo(2, size.height - 2)
      ..quadraticBezierTo(
        size.width / 2,
        size.height - 7,
        size.width - 2,
        size.height - 3,
      );
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..shader = LinearGradient(
        colors: colors,
      ).createShader(Offset.zero & size);
    for (final metric in line.computeMetrics()) {
      canvas.drawPath(
        metric.extractPath(0, metric.length * progress.value),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_UnderlinePainter old) =>
      old.progress != progress || old.direction != direction;
}

/// Fades and slides the card in once the page has finished opening: together
/// with the page transition it would be over before anyone saw it.
class _Entrance extends StatefulWidget {
  const _Entrance({required this.builder});

  /// Builds the card; the animation it gets runs as the card settles.
  final Widget Function(Animation<double> accent) builder;

  @override
  State<_Entrance> createState() => _EntranceState();
}

class _EntranceState extends State<_Entrance>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1300),
  );
  late final _curve = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0, 0.45, curve: Curves.easeOutCubic),
  );
  late final _accent = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0.3, 1),
  );
  late final _offset = Tween(
    begin: const Offset(0, -0.08),
    end: Offset.zero,
  ).animate(_curve);
  Animation<double>? _page;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Reduced motion: the card is simply there.
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1;
      return;
    }
    final page = ModalRoute.of(context)?.animation;
    if (page == _page && page != null) return;
    _page?.removeStatusListener(_onPage);
    _page = page?..addStatusListener(_onPage);
    // For its first frame a pushed page reports a completed animation, while
    // heroes are measured; only after it is the status real.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && (page == null || page.isCompleted)) _controller.forward();
    });
  }

  void _onPage(AnimationStatus status) {
    if (status.isCompleted) _controller.forward();
  }

  @override
  void dispose() {
    _page?.removeStatusListener(_onPage);
    _curve.dispose();
    _accent.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
    opacity: _curve,
    child: SlideTransition(position: _offset, child: widget.builder(_accent)),
  );
}
