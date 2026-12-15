import 'package:fakahani/core/theming/app_colors.dart';
import 'package:fakahani/core/widgets/fakahani_icons.dart';
import 'package:flutter/material.dart';

/// Creative-and-catchy onboarding: three distinct compositions
/// in the magenta/plum/yellow identity with real catalog fruit
/// photography, the ف monogram and FakahaniIcons. No cartoon
/// characters, no plain icon+text pages.
class OnBoardingPageView extends StatelessWidget {
  const OnBoardingPageView({super.key, required this.pageController});
  final PageController pageController;
  static const pageCount = 3;

  @override
  Widget build(BuildContext context) {
    return PageView(
      controller: pageController,
      children: const [_WelcomePage(), _RipenessPage(), _DeliveryPage()],
    );
  }
}

const _strawberry = 'assets/images/fruit/fak-004.webp';
const _mango = 'assets/images/fruit/fak-010.webp';
const _grapes = 'assets/images/fruit/fak-017.webp';
const _oranges = 'assets/images/fruit/fak-001.webp';

bool _ar(BuildContext c) => Localizations.localeOf(c).languageCode == 'ar';

/// Transparent fruit cutout — no photo rectangle/background.
class _Photo extends StatelessWidget {
  const _Photo(this.asset);
  final String asset;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Image.asset(
        asset,
        fit: BoxFit.contain,
        errorBuilder: (_, _, _) => const _Fallback(),
      ),
    );
  }
}

class _Fallback extends StatelessWidget {
  const _Fallback();
  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF701A75), Color(0xFFA21CAF)],
        ),
      ),
      child: Center(child: FakahaniMonogram(size: 72)),
    );
  }
}

class _WelcomePage extends StatelessWidget {
  const _WelcomePage();
  @override
  Widget build(BuildContext context) {
    final ar = _ar(context);
    final colors = context.colors;
    return Stack(
      fit: StackFit.expand,
      children: [
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF701A75), Color(0xFF4A044E)],
            ),
          ),
        ),
        const Positioned(
          top: 40,
          left: 24,
          right: 24,
          height: 340,
          child: _Photo(_strawberry),
        ),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0x994A044E), Color(0x334A044E), Color(0xE64A044E)],
              stops: [0, 0.45, 1],
            ),
          ),
        ),
        SafeArea(
          child: Padding(
            // Reserve space for overlay progress + navigation chrome
            // (progress bar, dots, next button, safe-area) so page
            // content never sits underneath it.
            padding: const EdgeInsets.fromLTRB(24, 72, 24, 148),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FakahaniMonogram(
                  size: MediaQuery.sizeOf(context).height < 700 ? 44 : 64,
                ),
                const Spacer(),
                Text(
                  ar ? 'أهلاً بيك في' : 'Welcome to',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  ar ? 'فاكهاني' : 'Fakahani',
                  style: TextStyle(
                    color: colors.accent,
                    fontSize: MediaQuery.sizeOf(context).height < 700 ? 40 : 52,
                    height: 1.05,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  ar
                      ? 'من أول مانجا في الموسم لآخر حبة توت، اختار فاكهتك '
                            'وإحنا نوصّلها لبابك.'
                      : 'From the first mangoes of the season to the last '
                            'berry in the basket, pick your favourites for '
                            'delivery.',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 18),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _Chip(
                      FakahaniIconKind.leaf,
                      ar ? 'قطفة النهاردة' : "Today's harvest",
                    ),
                    _Chip(
                      FakahaniIconKind.delivery,
                      ar ? 'توصيل لبابك' : 'To your door',
                    ),
                    _Chip(
                      FakahaniIconKind.check,
                      ar ? 'كاش عند الاستلام' : 'Cash on delivery',
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip(this.icon, this.label);
  final FakahaniIconKind icon;
  final String label;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          FakahaniIcon(
            icon,
            size: 18,
            color: Colors.white,
            accentColor: context.colors.accent,
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _RipenessPage extends StatelessWidget {
  const _RipenessPage();
  @override
  Widget build(BuildContext context) {
    final ar = _ar(context);
    final colors = context.colors;
    return DecoratedBox(
      decoration: const BoxDecoration(color: Color(0xFFFFF7E6)),
      child: SafeArea(
        child: Padding(
          // Reserve space for overlay progress + navigation chrome
          // (progress bar, dots, next button, safe-area) so page
          // content never sits underneath it.
          padding: const EdgeInsets.fromLTRB(24, 72, 24, 148),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Stack(
                  children: [
                    const Positioned.fill(
                      child: ClipRRect(
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(180),
                          bottom: Radius.circular(28),
                        ),
                        child: _Photo(_mango),
                      ),
                    ),
                    PositionedDirectional(
                      bottom: 18,
                      start: 18,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: colors.accent,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          ar ? 'مانجا الموسم' : 'Mango season',
                          style: const TextStyle(
                            color: Color(0xFF4A044E),
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              Text(
                ar ? 'هتاكلها إمتى؟' : "When's your first bite?",
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: colors.onSurface,
                  fontSize: 30,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                ar
                    ? 'مستعجل على أول قضمة؟ اختارها جاهزة للأكل أو سيبها تستوي '
                          'عندك في البيت.'
                    : 'Choose ready-to-eat fruit for today or let it ripen at '
                          'home for later this week.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: colors.onSurfaceVariant,
                  fontSize: 15,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: _Card(
                      FakahaniIconKind.check,
                      ar ? 'جاهزة النهاردة' : 'Ready today',
                      ar ? 'تتاكل على طول' : 'Eat it now',
                      true,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _Card(
                      FakahaniIconKind.leaf,
                      ar ? 'تستوي عندك' : 'Ripen at home',
                      ar ? 'لباقي الأسبوع' : 'For the week',
                      false,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card(this.icon, this.title, this.subtitle, this.highlighted);
  final FakahaniIconKind icon;
  final String title;
  final String subtitle;
  final bool highlighted;
  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: highlighted ? colors.primary : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: highlighted ? colors.primary : colors.primaryContainer,
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FakahaniIcon(
            icon,
            size: 28,
            color: highlighted ? Colors.white : colors.primary,
            accentColor: colors.accent,
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: TextStyle(
              color: highlighted ? Colors.white : colors.onSurface,
              fontWeight: FontWeight.w900,
            ),
          ),
          Text(
            subtitle,
            style: TextStyle(
              color: highlighted
                  ? Colors.white.withValues(alpha: 0.85)
                  : colors.onSurfaceVariant,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class _DeliveryPage extends StatelessWidget {
  const _DeliveryPage();
  @override
  Widget build(BuildContext context) {
    final ar = _ar(context);
    final colors = context.colors;
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF4A044E), Color(0xFFA21CAF)],
        ),
      ),
      child: SafeArea(
        child: Padding(
          // Reserve space for overlay progress + navigation chrome
          // (progress bar, dots, next button, safe-area) so page
          // content never sits underneath it.
          padding: const EdgeInsets.fromLTRB(24, 72, 24, 148),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: SizedBox(
                    width: 312,
                    height: 260,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Container(
                          width: 240,
                          height: 240,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: colors.accent, width: 4),
                          ),
                          child: const _Photo(_grapes),
                        ),
                        PositionedDirectional(
                          bottom: 6,
                          end: 12,
                          child: Container(
                            width: 104,
                            height: 104,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 3),
                            ),
                            child: const _Photo(_oranges),
                          ),
                        ),
                        const PositionedDirectional(
                          top: 0,
                          start: 8,
                          child: FakahaniMonogram(size: 56),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                ar ? 'طلبك يوصل وانت مرتاح' : 'Delivered, stress-free',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 30,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 10),
              _Row(
                FakahaniIconKind.delivery,
                ar
                    ? 'توصيل ٦٠ جنيه، ومجاني من ١٥٠٠ من غير كوبون'
                    : 'Delivery 60 EGP, free from 1500 without a coupon',
              ),
              _Row(
                FakahaniIconKind.check,
                ar ? 'الدفع كاش عند الاستلام' : 'Cash on delivery',
              ),
              _Row(
                FakahaniIconKind.loyalty,
                ar
                    ? 'نقاط ولاء وكوبونات على كل طلب'
                    : 'Loyalty points and coupons on every order',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(this.icon, this.text);
  final FakahaniIconKind icon;
  final String text;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.white.withValues(alpha: 0.28)),
        ),
        child: Row(
          children: [
            FakahaniIcon(
              icon,
              color: Colors.white,
              accentColor: context.colors.accent,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                text,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  height: 1.35,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
