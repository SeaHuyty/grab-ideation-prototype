import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grab_driver/features/loans/data/models/daily_loan_offer.dart';
import 'package:grab_driver/features/loans/data/models/driver_profile.dart';
import 'package:grab_driver/features/loans/data/models/loan_application.dart';
import 'package:grab_driver/features/loans/data/models/loan_approval.dart';
import 'package:grab_driver/features/loans/data/models/loan_comparison.dart';
import 'package:grab_driver/features/loans/data/models/loan_partner.dart';
import 'package:grab_driver/features/loans/data/models/loan_plan.dart';
import 'package:grab_driver/features/loans/data/models/vehicle.dart';
import 'package:grab_driver/features/loans/data/repository/loan_repository.dart';
import 'package:grab_driver/features/loans/data/repository/mock_loan_repository.dart';
import 'package:grab_driver/features/loans/presentation/screens/compare_loan_offers_loader.dart';
import 'package:grab_driver/features/loans/presentation/screens/compare_loan_offers_screen.dart';
import 'package:grab_driver/features/loans/presentation/screens/daily_auto_loan_loader.dart';
import 'package:grab_driver/features/loans/presentation/screens/daily_auto_loan_screen.dart';
import 'package:grab_driver/features/loans/presentation/screens/what_to_bring_loader.dart';
import 'package:grab_driver/features/loans/presentation/screens/what_to_bring_screen.dart';
import 'package:grab_driver/shared/ui/consent_checkbox.dart';
import 'package:grab_driver/shared/ui/listen_button.dart';
import 'package:grab_driver/features/loans/presentation/widgets/partner_contact_card.dart';
import 'package:grab_driver/features/loans/presentation/widgets/partner_place_card.dart';
import 'package:grab_driver/features/vehicles/data/repository/mock_vehicle_repository.dart';
import 'package:grab_driver/l10n/app_localizations.dart';
import 'package:grab_driver/shared/ui/back_button.dart';

/// Every brand and bank, with the texts that are only right for that one.
const _partners = <String, Map<String, List<String>>>{
  'WEGO': {
    'en': [
      'WEGO',
      'Visit WEGO to finish',
      'WEGO Cambodia',
      'Sokha (sales) · 012 345 678',
      'WEGO showroom · Toul Kork',
      '#45 St. 289, Toul Kork, Phnom Penh · 2.3 km',
    ],
    'km': [
      'WEGO',
      'ទៅ WEGO ដើម្បីបញ្ចប់',
      'WEGO Cambodia',
      'សុខា (ផ្នែកលក់) · 012 345 678',
      'ហាង WEGO · ទួលគោក',
      '#45 ផ្លូវ 289 ទួលគោក ភ្នំពេញ · 2.3 គ.ម',
    ],
  },
  'Chetak': {
    'en': [
      'Visit Chetak to finish',
      'Sales team · 012 345 678',
      'Chetak showroom · Toul Kork',
      'Toul Kork, Phnom Penh',
    ],
    'km': [
      'ទៅ Chetak ដើម្បីបញ្ចប់',
      'ផ្នែកលក់ · 012 345 678',
      'ហាង Chetak · ទួលគោក',
      'ទួលគោក ភ្នំពេញ',
    ],
  },
  'TVS': {
    'en': [
      'Visit TVS to finish',
      'Sales team · 012 345 678',
      'TVS showroom · Toul Kork',
      'Toul Kork, Phnom Penh',
    ],
    'km': [
      'ទៅ TVS ដើម្បីបញ្ចប់',
      'ផ្នែកលក់ · 012 345 678',
      'ហាង TVS · ទួលគោក',
      'ទួលគោក ភ្នំពេញ',
    ],
  },
  'Mahindra': {
    'en': [
      'Visit Mahindra to finish',
      'Sales team · 012 345 678',
      'Mahindra showroom · Toul Kork',
      'Toul Kork, Phnom Penh',
    ],
    'km': [
      'ទៅ Mahindra ដើម្បីបញ្ចប់',
      'ផ្នែកលក់ · 012 345 678',
      'ហាង Mahindra · ទួលគោក',
      'ទួលគោក ភ្នំពេញ',
    ],
  },
  'VinFast': {
    'en': [
      'Visit VinFast to finish',
      'Sales team · 012 345 678',
      'VinFast showroom · Toul Kork',
      'Toul Kork, Phnom Penh',
    ],
    'km': [
      'ទៅ VinFast ដើម្បីបញ្ចប់',
      'ផ្នែកលក់ · 012 345 678',
      'ហាង VinFast · ទួលគោក',
      'ទួលគោក ភ្នំពេញ',
    ],
  },
  'BYD': {
    'en': [
      'Visit BYD to finish',
      'Sales team · 012 345 678',
      'BYD showroom · Toul Kork',
      'Toul Kork, Phnom Penh',
    ],
    'km': [
      'ទៅ BYD ដើម្បីបញ្ចប់',
      'ផ្នែកលក់ · 012 345 678',
      'ហាង BYD · ទួលគោក',
      'ទួលគោក ភ្នំពេញ',
    ],
  },
  'Changan': {
    'en': [
      'Visit Changan to finish',
      'Sales team · 012 345 678',
      'Changan showroom · Toul Kork',
      'Toul Kork, Phnom Penh',
    ],
    'km': [
      'ទៅ Changan ដើម្បីបញ្ចប់',
      'ផ្នែកលក់ · 012 345 678',
      'ហាង Changan · ទួលគោក',
      'ទួលគោក ភ្នំពេញ',
    ],
  },
  'GAC Aion': {
    'en': [
      'Visit GAC Aion to finish',
      'Sales team · 012 345 678',
      'GAC Aion showroom · Toul Kork',
      'Toul Kork, Phnom Penh',
    ],
    'km': [
      'ទៅ GAC Aion ដើម្បីបញ្ចប់',
      'ផ្នែកលក់ · 012 345 678',
      'ហាង GAC Aion · ទួលគោក',
      'ទួលគោក ភ្នំពេញ',
    ],
  },
  'Woori Bank': {
    'en': [
      'Dara (loans) · 023 999 888',
      'Woori Bank · Toul Kork branch',
      '#120 Russian Blvd, Phnom Penh · 3.1 km',
    ],
    'km': [
      'តារា (ផ្នែកកម្ចី) · 023 999 888',
      'ធនាគារ Woori · សាខាទួលគោក',
      '#120 មហាវិថីសហព័ន្ធរុស្ស៊ី ភ្នំពេញ · 3.1 គ.ម',
    ],
  },
  'ABA Bank': {
    'en': [
      'Loan team · 023 999 888',
      'ABA Bank · Toul Kork branch',
      'Toul Kork, Phnom Penh',
    ],
    'km': [
      'ផ្នែកកម្ចី · 023 999 888',
      'ធនាគារ ABA · សាខាទួលគោក',
      'ទួលគោក ភ្នំពេញ',
    ],
  },
};

const _allTexts = {
  'en': [
    'Listen',
    'Call',
    'Telegram',
    'What to bring',
    'ID card',
    'The name must match your Grab account',
    'Family book',
    'Bring the original, not a copy',
    'Open in Google Maps ›',
    'Done',
  ],
  'km': [
    'ស្ដាប់',
    'តេ',
    'តេឡេក្រាម',
    'ឯកសារត្រូវយកមក',
    'អត្តសញ្ញាណប័ណ្ណ',
    'ឈ្មោះត្រូវដូចគណនី Grab របស់អ្នក',
    'សៀវភៅគ្រួសារ',
    'យកច្បាប់ដើម មិនមែនច្បាប់ចម្លង',
    'បើកក្នុង Google Maps ›',
    'រួចរាល់',
  ],
};

const _brandTexts = {
  'en': [
    'Contact the brand',
    'Mon–Sat 8:00–17:30',
    r'Upfront payment · $1,234.50',
    'Cash or ABA Pay at the showroom',
  ],
  'km': [
    'ទាក់ទងម៉ាក',
    'ចន្ទ–សៅរ៍ 8:00–17:30',
    r'ប្រាក់បង់មុន · $1,234.50',
    'សាច់ប្រាក់ ឬ ABA Pay នៅហាង',
  ],
};

const _bankTexts = {
  'en': [
    'Visit the bank',
    'Contact the bank',
    'Mon–Fri 8:00–16:00',
    'Grab earnings · last 3 months',
    'Download it from Grab Driver › Earnings',
  ],
  'km': [
    'ទៅធនាគារ',
    'ទាក់ទងធនាគារ',
    'ចន្ទ–សុក្រ 8:00–16:00',
    'ចំណូល Grab · 3 ខែចុងក្រោយ',
    'ទាញយកពី Grab Driver › ចំណូល',
  ],
};

/// Each vehicle with its brand, 20% deposit, upfront payment and bank.
const _vehicles = [
  ('wego', 'WEGO', r'$780', r'$300', 'Woori Bank'),
  ('tvs_king_ev_max', 'TVS', r'$634', r'$290', 'Woori Bank'),
  ('mahindra_treo', 'Mahindra', r'$696', r'$240', 'Woori Bank'),
  ('chetak', 'Chetak', r'$320', r'$150', 'ABA Bank'),
  ('vinfast_evo', 'VinFast', r'$276', r'$120', 'ABA Bank'),
  ('byd_m6', 'BYD', r'$6,580', r'$1,000', 'ABA Bank'),
  ('changan_eado', 'Changan', r'$3,380', r'$500', 'Woori Bank'),
  ('gac_aion_y_plus', 'GAC Aion', r'$5,200', r'$800', 'ABA Bank'),
];

const _repository = MockLoanRepository();

bool _isBank(String name) => name.endsWith('Bank');

Widget _app(Widget home, {String language = 'en', double textScale = 1}) {
  return MaterialApp(
    locale: Locale(language),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(
        context,
      ).copyWith(textScaler: TextScaler.linear(textScale)),
      child: child!,
    ),
    home: home,
  );
}

Widget _loader(String name, {LoanRepository repository = _repository}) {
  return WhatToBringLoader(
    repository: repository,
    partnerName: name,
    upfrontPayment: _isBank(name) ? null : 1234.5,
  );
}

void _setPhoneSize(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Future<void> _tapButton(WidgetTester tester) async {
  await tester.tap(find.byType(FilledButton));
  await tester.pumpAndSettle();
}

/// Goes from M.06, the first screen, to O.05V.
Future<void> _openFromDailyLoan(WidgetTester tester, String vehicleId) async {
  await tester.pumpWidget(
    _app(DailyAutoLoanLoader(repository: _repository, vehicleId: vehicleId)),
  );
  await tester.pumpAndSettle();
  await _tapButton(tester);
  await tester.tap(find.byType(ConsentCheckbox));
  await tester.pumpAndSettle();
  await _tapButton(tester);
  await _tapButton(tester);
  await tester.tap(find.text('What to bring'));
  await tester.pumpAndSettle();
  expect(find.byType(WhatToBringScreen), findsOneWidget);
}

/// Goes from O.04V, the first screen, to O.05V.
Future<void> _openFromOffer(
  WidgetTester tester,
  String vehicleId,
  String offerName,
) async {
  await tester.pumpWidget(
    _app(
      CompareLoanOffersLoader(repository: _repository, vehicleId: vehicleId),
    ),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.text('Apply · $offerName'));
  await tester.pumpAndSettle();
  expect(find.byType(WhatToBringScreen), findsOneWidget);
}

class _FailsOnceRepository implements LoanRepository {
  @override
  Future<LoanApplicationResult> fetchApplicationResult({
    required Vehicle vehicle,
    required PaymentPlan plan,
  }) async => ApplicationApproved(await fetchLoanApproval(vehicle: vehicle));

  int calls = 0;

  @override
  Future<DailyLoanOffer> fetchDailyLoanOffer({required String vehicleId}) =>
      throw UnimplementedError();

  @override
  Future<LoanComparison> fetchLoanComparison({required String vehicleId}) =>
      throw UnimplementedError();

  @override
  Future<DriverProfile> fetchDriverProfile() => throw UnimplementedError();

  @override
  Future<LoanApplication> sendApplication({
    required Vehicle vehicle,
    required PaymentPlan plan,
  }) => throw UnimplementedError();

  @override
  Future<LoanApproval> fetchLoanApproval({required Vehicle vehicle}) =>
      throw UnimplementedError();

  @override
  Future<LoanPartner> fetchLoanPartner({required String name}) async {
    calls++;
    if (calls == 1) throw Exception('offline');
    return _repository.fetchLoanPartner(name: name);
  }
}

void main() {
  for (final MapEntry(key: name, value: texts) in _partners.entries) {
    for (final language in ['en', 'km']) {
      testWidgets('shows $name ($language)', (tester) async {
        _setPhoneSize(tester, const Size(375, 812));
        await tester.pumpWidget(_app(_loader(name), language: language));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        final shown = _isBank(name) ? _bankTexts : _brandTexts;
        final hidden = _isBank(name) ? _brandTexts : _bankTexts;
        for (final text in {
          ..._allTexts[language]!,
          ...shown[language]!,
          ...texts[language]!,
        }) {
          expect(find.text(text), findsOneWidget, reason: text);
        }
        for (final text in hidden[language]!) {
          expect(find.text(text), findsNothing, reason: text);
        }
        // The app bar shows the short name in the right language.
        final title = language == 'km' && _isBank(name)
            ? 'ធនាគារ ${name.split(' ').first}'
            : name;
        expect(
          find.descendant(of: find.byType(AppBar), matching: find.text(title)),
          findsOneWidget,
        );
      });

      for (final textScale in [1.0, 1.3, 2.0]) {
        testWidgets('$name fits a small phone at ${textScale}x ($language)', (
          tester,
        ) async {
          _setPhoneSize(tester, const Size(320, 568));
          await tester.pumpWidget(
            _app(_loader(name), language: language, textScale: textScale),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          expect(find.byType(FilledButton).hitTestable(), findsOneWidget);

          // Call and Telegram stay on one line.
          final labels = find.descendant(
            of: find.descendant(
              of: find.byType(PartnerContactCard),
              matching: find.byType(TextButton),
            ),
            matching: find.byType(RichText),
          );
          expect(labels, findsNWidgets(2));
          for (final label in tester.renderObjectList<RenderParagraph>(
            labels,
          )) {
            expect(
              label.size.height,
              label.getMaxIntrinsicHeight(double.infinity),
            );
          }

          // The map link can still be reached by scrolling.
          final map = find.textContaining('Google Maps');
          await tester.ensureVisible(map);
          await tester.pumpAndSettle();
          expect(map.hitTestable(), findsOneWidget);
          expect(tester.takeException(), isNull);
        });
      }
    }
  }

  testWidgets(
    'the contact card is 15 below the Listen button',
    (tester) async {
      // Wide enough for the title to fit on one line in the test font.
      _setPhoneSize(tester, const Size(800, 812));
      await tester.pumpWidget(_app(_loader('WEGO')));
      await tester.pumpAndSettle();

      final button = find.descendant(
        of: find.byType(ListenButton),
        matching: find.byType(Material),
      );
      final card = find.byType(PartnerContactCard);
      expect(tester.getTopLeft(card).dy - tester.getBottomLeft(button).dy, 15);
    },
    // The button has a larger tap area on Android than on Windows.
    variant: const TargetPlatformVariant({
      TargetPlatform.android,
      TargetPlatform.windows,
    }),
  );

  testWidgets('the map can be loaded for every brand and bank', (tester) async {
    final failed = <Object>[];
    for (final name in _partners.keys) {
      await tester.pumpWidget(_app(_loader(name)));
      await tester.pumpAndSettle();
      final image = find.descendant(
        of: find.byType(PartnerPlaceCard),
        matching: find.byType(Image),
      );
      final element = tester.element(image);
      await tester.runAsync(
        () => precacheImage(
          (element.widget as Image).image,
          element,
          onError: (error, _) => failed.add(error),
        ),
      );
      await tester.pumpWidget(const SizedBox());
    }
    expect(failed, isEmpty);
  });

  for (final (id, brand, deposit, upfront, bank) in _vehicles) {
    testWidgets('M.09 opens $brand with the deposit', (tester) async {
      _setPhoneSize(tester, const Size(375, 812));
      await _openFromDailyLoan(tester, id);

      expect(find.text('Visit $brand to finish'), findsOneWidget);
      expect(find.text('Upfront payment · $deposit'), findsOneWidget);
    });

    testWidgets('O.04V opens $brand with its upfront payment', (tester) async {
      _setPhoneSize(tester, const Size(375, 812));
      await _openFromOffer(tester, id, brand);

      expect(find.text('Visit $brand to finish'), findsOneWidget);
      expect(find.text('Upfront payment · $upfront'), findsOneWidget);
    });

    testWidgets('O.04V opens $bank for $brand', (tester) async {
      _setPhoneSize(tester, const Size(375, 812));
      await _openFromOffer(tester, id, bank);

      expect(find.text('Visit the bank'), findsOneWidget);
      expect(find.text('$bank · Toul Kork branch'), findsOneWidget);
      expect(find.textContaining('Upfront payment'), findsNothing);
    });
  }

  testWidgets('Done goes back to the first screen from M.09', (tester) async {
    _setPhoneSize(tester, const Size(375, 812));
    await _openFromDailyLoan(tester, 'wego');
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();

    expect(find.byType(DailyAutoLoanScreen), findsOneWidget);
    final context = tester.element(find.byType(DailyAutoLoanScreen));
    expect(Navigator.of(context).canPop(), isFalse);
  });

  for (final name in ['WEGO', 'Woori Bank']) {
    testWidgets('Done goes back to the first screen from $name on O.04V', (
      tester,
    ) async {
      _setPhoneSize(tester, const Size(375, 812));
      await _openFromOffer(tester, 'wego', name);
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();

      expect(find.byType(CompareLoanOffersScreen), findsOneWidget);
      final context = tester.element(find.byType(CompareLoanOffersScreen));
      expect(Navigator.of(context).canPop(), isFalse);
    });
  }

  testWidgets('the back arrow goes back one screen', (tester) async {
    _setPhoneSize(tester, const Size(375, 812));
    await _openFromDailyLoan(tester, 'wego');
    await tester.tap(find.byType(AppBackButton));
    await tester.pumpAndSettle();

    expect(find.text('Approved!'), findsOneWidget);
  });

  for (final (language, labels, message) in [
    ('en', ['Call', 'Telegram', 'Open in Google Maps ›'], 'Coming soon'),
    ('km', ['តេ', 'តេឡេក្រាម', 'បើកក្នុង Google Maps ›'], 'នឹងមកដល់ឆាប់ៗ'),
  ]) {
    for (final label in labels) {
      testWidgets('$label only shows a message ($language)', (tester) async {
        final platformCalls = <String>[];
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          (call) async {
            platformCalls.add(call.method);
            return null;
          },
        );
        addTearDown(
          () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
            SystemChannels.platform,
            null,
          ),
        );
        _setPhoneSize(tester, const Size(375, 812));
        await tester.pumpWidget(_app(_loader('WEGO'), language: language));
        await tester.pumpAndSettle();
        platformCalls.clear();

        await tester.ensureVisible(find.text(label));
        await tester.pumpAndSettle();
        await tester.tap(find.text(label));
        await tester.pumpAndSettle();
        expect(find.text(message), findsOneWidget);
        expect(find.byType(WhatToBringScreen), findsOneWidget);
        // The tap may click, but opens nothing.
        expect(platformCalls.toSet().difference({'SystemSound.play'}), isEmpty);
        // The message does not cover Done.
        expect(find.byType(FilledButton).hitTestable(), findsOneWidget);

        await tester.pump(const Duration(seconds: 3));
        await tester.pumpAndSettle();
        expect(find.text(message), findsNothing);
      });
    }
  }

  testWidgets('shows a loader, then an error that can be retried', (
    tester,
  ) async {
    final repository = _FailsOnceRepository();
    await tester.pumpWidget(_app(_loader('WEGO', repository: repository)));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pumpAndSettle();
    expect(find.text('Could not load the details'), findsOneWidget);

    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(repository.calls, 2);
    expect(find.byType(WhatToBringScreen), findsOneWidget);
  });

  testWidgets('loads again when the brand or bank changes', (tester) async {
    await tester.pumpWidget(_app(_loader('WEGO')));
    await tester.pumpAndSettle();
    await tester.pumpWidget(_app(_loader('Woori Bank')));
    await tester.pumpAndSettle();

    expect(find.text('Visit the bank'), findsOneWidget);
    expect(find.textContaining('WEGO'), findsNothing);
  });

  test('every vehicle has contact details for its brand and offers', () async {
    final vehicles = await const MockVehicleRepository().fetchVehicles();
    expect(vehicles, isNotEmpty);

    final missing = <String>{};
    for (final details in vehicles) {
      final vehicle = details.vehicle;
      final comparison = await _repository.fetchLoanComparison(
        vehicleId: vehicle.id,
      );
      for (final name in {
        vehicle.brand,
        for (final offer in comparison.offers) offer.name,
      }) {
        try {
          await _repository.fetchLoanPartner(name: name);
        } on UnknownPartnerException {
          missing.add(name);
        }
      }
    }
    expect(missing, isEmpty, reason: 'Add these to _partnersByName');
  });

  test('the mock fails for an unknown brand or bank', () {
    expect(
      _repository.fetchLoanPartner(name: 'Tesla'),
      throwsA(
        isA<UnknownPartnerException>().having((e) => e.name, 'name', 'Tesla'),
      ),
    );
  });
}
