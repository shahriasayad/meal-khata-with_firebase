import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meal_khata/core/theme/app_theme.dart';
import 'package:meal_khata/core/theme/khata_colors.dart';
import 'package:meal_khata/core/widgets/khata_widgets.dart';

double _relativeLuminance(Color c) {
  double linearize(double channel) {
    return channel <= 0.03928
        ? channel / 12.92
        : math.pow((channel + 0.055) / 1.055, 2.4).toDouble();
  }

  final r = linearize(c.r);
  final g = linearize(c.g);
  final b = linearize(c.b);
  return 0.2126 * r + 0.7152 * g + 0.0722 * b;
}

double _contrastRatio(Color a, Color b) {
  final l1 = _relativeLuminance(a);
  final l2 = _relativeLuminance(b);
  final bright = math.max(l1, l2);
  final dark = math.min(l1, l2);
  return (bright + 0.05) / (dark + 0.05);
}

void main() {
  group('Editorial Ink & Purpose-Coded Ledger Design System Verification', () {
    test('WCAG AA >= 4.5:1 contrast across all Light and Dark tokens', () {
      for (final tokens in const [KhataColors.light, KhataColors.dark]) {
        final mode = tokens.isDark ? 'dark' : 'light';

        expect(
          _contrastRatio(tokens.onPrimary, tokens.primary),
          greaterThanOrEqualTo(4.5),
          reason: '$mode primary button label contrast',
        );
        expect(
          _contrastRatio(tokens.primaryInk, tokens.card),
          greaterThanOrEqualTo(4.5),
          reason: '$mode primaryInk on card contrast',
        );
        expect(
          _contrastRatio(tokens.primaryInk, tokens.canvas),
          greaterThanOrEqualTo(4.5),
          reason: '$mode primaryInk on canvas contrast',
        );
        expect(
          _contrastRatio(tokens.foreground, tokens.canvas),
          greaterThanOrEqualTo(4.5),
          reason: '$mode foreground on canvas contrast',
        );
        expect(
          _contrastRatio(tokens.foreground, tokens.card),
          greaterThanOrEqualTo(4.5),
          reason: '$mode foreground on card contrast',
        );
        expect(
          _contrastRatio(tokens.mutedForeground, tokens.canvas),
          greaterThanOrEqualTo(4.5),
          reason: '$mode mutedForeground on canvas contrast',
        );
        expect(
          _contrastRatio(tokens.mutedForeground, tokens.card),
          greaterThanOrEqualTo(4.5),
          reason: '$mode mutedForeground on card contrast',
        );
        expect(
          _contrastRatio(tokens.mastheadForeground, tokens.masthead),
          greaterThanOrEqualTo(4.5),
          reason: '$mode masthead foreground contrast',
        );
        expect(
          _contrastRatio(tokens.mastheadMuted, tokens.masthead),
          greaterThanOrEqualTo(4.5),
          reason: '$mode masthead muted label contrast',
        );
        if (tokens.isDark) {
          expect(
            _relativeLuminance(tokens.masthead),
            lessThan(0.1),
            reason: 'dark masthead should remain dark',
          );
        } else {
          expect(
            _relativeLuminance(tokens.masthead),
            greaterThan(0.8),
            reason: 'light masthead should adapt to light theme',
          );
        }
        expect(
          _contrastRatio(tokens.meal, tokens.mealBg),
          greaterThanOrEqualTo(4.5),
          reason: '$mode meal accent contrast',
        );
        expect(
          _contrastRatio(tokens.expense, tokens.expenseBg),
          greaterThanOrEqualTo(4.5),
          reason: '$mode expense accent contrast',
        );
        expect(
          _contrastRatio(tokens.advance, tokens.advanceBg),
          greaterThanOrEqualTo(4.5),
          reason: '$mode advance chip contrast',
        );
        expect(
          _contrastRatio(tokens.due, tokens.dueBg),
          greaterThanOrEqualTo(4.5),
          reason: '$mode due chip contrast',
        );
        expect(
          _contrastRatio(tokens.destructiveInk, tokens.destructiveBg),
          greaterThanOrEqualTo(4.5),
          reason: '$mode destructive banner contrast',
        );
        expect(
          _contrastRatio(Colors.white, tokens.destructive),
          greaterThanOrEqualTo(4.5),
          reason: '$mode destructive button contrast',
        );
      }
    });

    testWidgets(
      'Shared Khata primitives render cleanly across light/dark, 375px & 900px, large text, and reduced motion',
      (WidgetTester tester) async {
        final configs = [
          (theme: AppTheme.light(), size: const Size(375, 667), scale: 1.5),
          (theme: AppTheme.dark(), size: const Size(375, 667), scale: 1.5),
          (theme: AppTheme.light(), size: const Size(900, 700), scale: 1.25),
          (theme: AppTheme.dark(), size: const Size(900, 700), scale: 1.25),
        ];

        for (final cfg in configs) {
          tester.view.physicalSize = cfg.size;
          tester.view.devicePixelRatio = 1.0;

          await tester.pumpWidget(
            MaterialApp(
              key: ValueKey('${cfg.size}-${cfg.theme.brightness}'),
              theme: cfg.theme,
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context).copyWith(
                  textScaler: TextScaler.linear(cfg.scale),
                  disableAnimations: true,
                ),
                child: child!,
              ),
              home: Scaffold(
                body: KhataConstrainedBody(
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      KhataMonthSwitcher(
                        label: 'December 2026',
                        onPrevious: () {},
                        onNext: () {},
                      ),
                      const SizedBox(height: 12),
                      KhataSyncBanner(
                        isLoading: true,
                        errorMessage: 'Offline mode',
                        onRetry: () {},
                      ),
                      const SizedBox(height: 12),
                      const KhataHeroLedgerCard(
                        eyebrow: 'December 2026',
                        mealRateValue: '৳58.40',
                        totalMealsValue: '124.5',
                        messBalanceValue: '৳1420',
                        balanceIsNegative: false,
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        children: [
                          KhataFilterPill(
                            label: 'All',
                            count: '3',
                            selected: true,
                            onTap: () {},
                          ),
                          KhataFilterPill(
                            label: 'Due',
                            count: '1',
                            selected: false,
                            onTap: () {},
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      const KhataProportionBar(
                        fraction: 0.72,
                        fillColor: Color(0xFF047857),
                      ),
                      const SizedBox(height: 12),
                      const KhataLedgerSheet(
                        children: [
                          KhataMemberRow(
                            framed: false,
                            name: 'Shahria Rahman',
                            subtitle:
                                '24.0 meals · Cost ৳1401.60 · Paid ৳1500.00',
                            balance: -98.40,
                            mealShare: 0.45,
                          ),
                          KhataMemberRow(
                            framed: false,
                            name: 'Arefin Karim',
                            subtitle:
                                '20.0 meals · Cost ৳1168.00 · Paid ৳1000.00',
                            balance: 168.00,
                            mealShare: 0.35,
                          ),
                          KhataMemberRow(
                            framed: false,
                            name: 'Nabil Hasan',
                            subtitle:
                                '10.0 meals · Cost ৳584.00 · Paid ৳584.00',
                            balance: 0.0,
                            mealShare: 0.20,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      KhataButton.primary(
                        label: 'Save Meals',
                        icon: Icons.check_rounded,
                        onPressed: () {},
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );

          await tester.pump();
          await tester.pump(const Duration(milliseconds: 250));

          // Touch target minimum on header month switcher >= 48dp
          final prevSize = tester.getSize(find.byTooltip('Previous month'));
          expect(prevSize.width, greaterThanOrEqualTo(48));
          expect(prevSize.height, greaterThanOrEqualTo(48));

          // Scroll through the list to verify all member rows & CTA render
          // with zero overflow and explicit text + status labels
          await tester.scrollUntilVisible(
            find.text('Advance ৳98.40'),
            200,
            scrollable: find.byType(Scrollable).first,
          );
          expect(find.text('Advance ৳98.40'), findsOneWidget);

          await tester.scrollUntilVisible(
            find.text('Due ৳168.00'),
            200,
            scrollable: find.byType(Scrollable).first,
          );
          expect(find.text('Due ৳168.00'), findsOneWidget);

          await tester.scrollUntilVisible(
            find.text('Settled'),
            200,
            scrollable: find.byType(Scrollable).first,
          );
          expect(find.text('Settled'), findsOneWidget);

          await tester.scrollUntilVisible(
            find.widgetWithText(ElevatedButton, 'Save Meals'),
            200,
            scrollable: find.byType(Scrollable).first,
          );
          final buttonSize = tester.getSize(
            find.widgetWithText(ElevatedButton, 'Save Meals'),
          );
          expect(buttonSize.height, greaterThanOrEqualTo(48));
        }

        addTearDown(tester.view.reset);
      },
    );
  });
}
