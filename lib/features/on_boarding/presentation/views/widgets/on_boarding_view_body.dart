import 'package:fakahani/core/helpers/constants/keys.dart';
import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/helpers/extensions/navigation_extension.dart';
import 'package:fakahani/core/networking/cache/caching_helper.dart';
import 'package:fakahani/core/preferences/app_preferences_cubit.dart';
import 'package:fakahani/core/routing/routes.dart';
import 'package:fakahani/core/theming/app_colors.dart';
import 'package:fakahani/features/on_boarding/presentation/views/widgets/on_boarding_page_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Onboarding shell: skip + language on top, animated progress
/// bar + dots, yellow next / get-started pill. Logic unchanged:
/// finishing or skipping marks onboarding seen and goes to login.
class OnBoardingViewBody extends StatefulWidget {
  const OnBoardingViewBody({super.key});

  @override
  State<OnBoardingViewBody> createState() => _OnBoardingViewBodyState();
}

class _OnBoardingViewBodyState extends State<OnBoardingViewBody> {
  final _controller = PageController();
  double _page = 0;

  @override
  void initState() {
    super.initState();
    _controller.addListener(() {
      final page = _controller.page ?? 0;
      if (page != _page) setState(() => _page = page);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  int get _index => _page.round().clamp(0, OnBoardingPageView.pageCount - 1);
  bool get _isLast => _index == OnBoardingPageView.pageCount - 1;

  void _finish() {
    CachingHelper.setData(SharedPrefKeys.isOnBoarding, true);
    context.pushReplacementNamed(Routes.loginView);
  }

  void _next() {
    if (_isLast) {
      _finish();
      return;
    }
    _controller.nextPage(
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final arabic = Localizations.localeOf(context).languageCode == 'ar';
    final colors = context.colors;
    // Page 2 is cream (dark icons); pages 1 and 3 are plum.
    final onLight = _index == 1;
    final chrome = onLight ? colors.onSurface : Colors.white;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: (onLight ? SystemUiOverlayStyle.dark : SystemUiOverlayStyle.light)
          .copyWith(statusBarColor: Colors.transparent),
      child: Stack(
        children: [
          Positioned.fill(
            child: OnBoardingPageView(pageController: _controller),
          ),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: Row(
                    children: [
                      TextButton(
                        onPressed: _finish,
                        child: Text(
                          context.localization.skip,
                          style: TextStyle(
                            color: chrome,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const Spacer(),
                      TextButton.icon(
                        onPressed: () => context
                            .read<AppPreferencesCubit>()
                            .setLocale(Locale(arabic ? 'en' : 'ar')),
                        icon: Icon(Icons.language, color: chrome, size: 20),
                        label: Text(
                          arabic ? 'English' : 'العربية',
                          style: TextStyle(
                            color: chrome,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 28),
                  child: Column(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          value: (_page + 1) / OnBoardingPageView.pageCount,
                          minHeight: 6,
                          backgroundColor: chrome.withValues(alpha: 0.25),
                          valueColor: AlwaysStoppedAnimation(colors.accent),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          for (var i = 0; i < OnBoardingPageView.pageCount; i++)
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 300),
                              margin: const EdgeInsetsDirectional.only(end: 6),
                              width: i == _index ? 26 : 9,
                              height: 9,
                              decoration: BoxDecoration(
                                color: i == _index
                                    ? colors.accent
                                    : chrome.withValues(alpha: 0.4),
                                borderRadius: BorderRadius.circular(999),
                              ),
                            ),
                          const Spacer(),
                          FilledButton.icon(
                            onPressed: _next,
                            style: FilledButton.styleFrom(
                              backgroundColor: colors.accent,
                              foregroundColor: const Color(0xFF4A044E),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 26,
                                vertical: 16,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(999),
                              ),
                              textStyle: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            // arrow_forward_rounded mirrors in RTL.
                            icon: const Icon(Icons.arrow_forward_rounded),
                            label: Text(
                              _isLast
                                  ? context.localization.start_now
                                  : context.localization.next,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
