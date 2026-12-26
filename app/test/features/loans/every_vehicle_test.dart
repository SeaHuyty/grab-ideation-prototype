import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grab_driver/features/loans/data/models/vehicle.dart';
import 'package:grab_driver/features/loans/data/repository/loan_repository.dart';
import 'package:grab_driver/features/loans/data/repository/mock_loan_repository.dart';
import 'package:grab_driver/features/loans/presentation/screens/application_approved_screen.dart';
import 'package:grab_driver/features/loans/presentation/screens/application_sent_screen.dart';
import 'package:grab_driver/features/loans/presentation/screens/check_and_apply_screen.dart';
import 'package:grab_driver/features/loans/presentation/screens/compare_loan_offers_loader.dart';
import 'package:grab_driver/features/loans/presentation/screens/compare_loan_offers_screen.dart';
import 'package:grab_driver/features/loans/presentation/screens/daily_auto_loan_loader.dart';
import 'package:grab_driver/features/loans/presentation/screens/daily_auto_loan_screen.dart';
import 'package:grab_driver/features/loans/presentation/screens/unknown_vehicle_screen.dart';
import 'package:grab_driver/features/loans/presentation/widgets/consent_checkbox.dart';
import 'package:grab_driver/features/loans/presentation/widgets/loan_offer_card.dart';
import 'package:grab_driver/features/loans/presentation/widgets/partner_logo.dart';
import 'package:grab_driver/features/loans/presentation/widgets/vehicle_summary.dart';
import 'package:grab_driver/l10n/app_localizations.dart';

/// What the screens must show for a vehicle.
typedef _Expected = ({
  String id,
  String name,
  String brand,
  VehicleType type,
  String price,
  String deposit,
  String earnings,
  String daily,
  int months,
  String upfront,
  String brandMonthly,
  int years,
  bool brandBadCbc,
  String bank,
  String interest,
  String bankMonthly,
  bool bankBadCbc,
});

const _vehicles = <_Expected>[
  (
    id: 'wego',
    name: 'WEGO',
    brand: 'WEGO',
    type: VehicleType.tukTuk,
    price: r'$3,900',
    deposit: r'$780',
    earnings: r'$22',
    daily: r'$3',
    months: 36,
    upfront: r'$300',
    brandMonthly: r'$100',
    years: 3,
    brandBadCbc: true,
    bank: 'Woori',
    interest: '9.5%',
    bankMonthly: r'$125',
    bankBadCbc: false,
  ),
  (
    id: 'tvs_king_ev_max',
    name: 'TVS King EV MAX',
    brand: 'TVS',
    type: VehicleType.tukTuk,
    price: r'$3,170',
    deposit: r'$634',
    earnings: r'$22',
    daily: r'$2.35',
    months: 36,
    upfront: r'$290',
    brandMonthly: r'$80',
    years: 3,
    brandBadCbc: true,
    bank: 'Woori',
    interest: '9.5%',
    bankMonthly: r'$102',
    bankBadCbc: false,
  ),
  (
    id: 'mahindra_treo',
    name: 'Mahindra Treo',
    brand: 'Mahindra',
    type: VehicleType.tukTuk,
    price: r'$3,480',
    deposit: r'$696',
    earnings: r'$22',
    daily: r'$2.60',
    months: 36,
    upfront: r'$240',
    brandMonthly: r'$90',
    years: 3,
    brandBadCbc: true,
    bank: 'Woori',
    interest: '9.5%',
    bankMonthly: r'$111',
    bankBadCbc: false,
  ),
  (
    id: 'mahindra_treo_plus',
    name: 'Mahindra Treo Plus',
    brand: 'Mahindra',
    type: VehicleType.tukTuk,
    price: r'$4,060',
    deposit: r'$812',
    earnings: r'$22',
    daily: r'$3.05',
    months: 36,
    upfront: r'$280',
    brandMonthly: r'$105',
    years: 3,
    brandBadCbc: true,
    bank: 'Woori',
    interest: '9.5%',
    bankMonthly: r'$130',
    bankBadCbc: false,
  ),
  (
    id: 'chetak',
    name: 'Chetak',
    brand: 'Chetak',
    type: VehicleType.motorbike,
    price: r'$1,600',
    deposit: r'$320',
    earnings: r'$15',
    daily: r'$1.20',
    months: 36,
    upfront: r'$150',
    brandMonthly: r'$50',
    years: 3,
    brandBadCbc: false,
    bank: 'ABA',
    interest: '9%',
    bankMonthly: r'$47',
    bankBadCbc: true,
  ),
  (
    id: 'tvs_iqube',
    name: 'TVS iQube 3.5 kWh',
    brand: 'TVS',
    type: VehicleType.motorbike,
    price: r'$1,600',
    deposit: r'$320',
    earnings: r'$15',
    daily: r'$1.20',
    months: 36,
    upfront: r'$160',
    brandMonthly: r'$40',
    years: 3,
    brandBadCbc: false,
    bank: 'ABA',
    interest: '9%',
    bankMonthly: r'$51',
    bankBadCbc: true,
  ),
  (
    id: 'vinfast_evo',
    name: 'VinFast Evo',
    brand: 'VinFast',
    type: VehicleType.motorbike,
    price: r'$1,380',
    deposit: r'$276',
    earnings: r'$15',
    daily: r'$1.05',
    months: 36,
    upfront: r'$120',
    brandMonthly: r'$35',
    years: 3,
    brandBadCbc: false,
    bank: 'ABA',
    interest: '9%',
    bankMonthly: r'$44',
    bankBadCbc: true,
  ),
  (
    id: 'vinfast_feliz_ii',
    name: 'VinFast Feliz II',
    brand: 'VinFast',
    type: VehicleType.motorbike,
    price: r'$1,410',
    deposit: r'$282',
    earnings: r'$15',
    daily: r'$1.05',
    months: 36,
    upfront: r'$150',
    brandMonthly: r'$35',
    years: 3,
    brandBadCbc: false,
    bank: 'ABA',
    interest: '9%',
    bankMonthly: r'$45',
    bankBadCbc: true,
  ),
  (
    id: 'byd_m6',
    name: 'BYD M6',
    brand: 'BYD',
    type: VehicleType.car,
    price: r'$32,900',
    deposit: r'$6,580',
    earnings: r'$45',
    daily: r'$14',
    months: 60,
    upfront: r'$1,000',
    brandMonthly: r'$660',
    years: 5,
    brandBadCbc: true,
    bank: 'ABA',
    interest: '7.5%',
    bankMonthly: r'$639',
    bankBadCbc: false,
  ),
  (
    id: 'changan_eado',
    name: 'Changan EADO EV',
    brand: 'Changan',
    type: VehicleType.car,
    price: r'$16,900',
    deposit: r'$3,380',
    earnings: r'$40',
    daily: r'$8',
    months: 60,
    upfront: r'$500',
    brandMonthly: r'$345',
    years: 5,
    brandBadCbc: false,
    bank: 'Woori',
    interest: '8%',
    bankMonthly: r'$333',
    bankBadCbc: false,
  ),
  (
    id: 'gac_aion_y_plus',
    name: 'GAC Aion Y Plus',
    brand: 'GAC Aion',
    type: VehicleType.car,
    price: r'$26,000',
    deposit: r'$5,200',
    earnings: r'$45',
    daily: r'$12',
    months: 60,
    upfront: r'$800',
    brandMonthly: r'$525',
    years: 5,
    brandBadCbc: false,
    bank: 'ABA',
    interest: '7.9%',
    bankMonthly: r'$510',
    bankBadCbc: true,
  ),
];

/// Their brands have no logo asset yet.
const _withoutBrandLogo = {
  'tvs_king_ev_max',
  'mahindra_treo',
  'mahindra_treo_plus',
  'chetak',
  'tvs_iqube',
  'vinfast_evo',
  'vinfast_feliz_ii',
};

const _typeNames = {
  'en': {
    VehicleType.tukTuk: 'electric tuk-tuk',
    VehicleType.motorbike: 'electric motorbike',
    VehicleType.car: 'electric car',
  },
  'km': {
    VehicleType.tukTuk: 'រ៉ឺម៉កអគ្គិសនី',
    VehicleType.motorbike: 'ម៉ូតូអគ្គិសនី',
    VehicleType.car: 'រថយន្តអគ្គិសនី',
  },
};

/// A mock whose pickup date is Thu 31 Dec 2026.
final _repository = MockLoanRepository(now: () => DateTime(2026, 12, 28, 9));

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

Widget _dailyLoan(String vehicleId) =>
    DailyAutoLoanLoader(repository: _repository, vehicleId: vehicleId);

Widget _comparison(String vehicleId) =>
    CompareLoanOffersLoader(repository: _repository, vehicleId: vehicleId);

void _setPhoneSize(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void _expectTexts(List<String> texts, {Finder? within}) {
  for (final text in texts) {
    final finder = within == null
        ? find.text(text)
        : find.descendant(of: within, matching: find.text(text));
    expect(finder, findsOneWidget, reason: text);
  }
}

/// Checks that a screen of type [screen] is open and nothing overflows.
void _expectFits(WidgetTester tester, Type screen) {
  expect(find.byType(screen), findsOneWidget);
  expect(tester.takeException(), isNull);
}

/// Goes from M.06 to M.09, calling the callbacks on each screen.
Future<void> _applyForDailyLoan(
  WidgetTester tester, {
  required void Function() onDailyLoan,
  required void Function() onCheckAndApply,
  required void Function() onSent,
  required void Function() onApproved,
}) async {
  Future<void> tapButton() async {
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();
  }

  _expectFits(tester, DailyAutoLoanScreen);
  onDailyLoan();
  await tapButton();

  _expectFits(tester, CheckAndApplyScreen);
  onCheckAndApply();
  await tester.ensureVisible(find.byType(ConsentCheckbox));
  await tester.pumpAndSettle();
  await tester.tap(find.byType(ConsentCheckbox));
  await tester.pumpAndSettle();
  await tapButton();

  _expectFits(tester, ApplicationSentScreen);
  onSent();
  await tapButton();

  _expectFits(tester, ApplicationApprovedScreen);
  onApproved();
}

void main() {
  for (final v in _vehicles) {
    for (final language in ['en', 'km']) {
      final english = language == 'en';

      testWidgets('M.06 to M.09 show ${v.name} ($language)', (tester) async {
        _setPhoneSize(tester, const Size(375, 812));
        await tester.pumpWidget(_app(_dailyLoan(v.id), language: language));
        await tester.pumpAndSettle();

        final type = _typeNames[language]![v.type]!;
        await _applyForDailyLoan(
          tester,
          onDailyLoan: () {
            _expectTexts([
              v.price,
              ...english
                  ? [
                      '${v.name} can be yours',
                      'Deposit 20%',
                      'Your daily earnings · ${v.earnings}',
                      '${v.daily} / day',
                      'Taken from Grab earnings · Grab pays ${v.brand} '
                          'monthly · ${v.months} months',
                    ]
                  : [
                      '${v.name} អាចជារបស់អ្នក',
                      'ប្រាក់កក់ 20%',
                      'ចំណូលប្រចាំថ្ងៃរបស់អ្នក · ${v.earnings}',
                      '${v.daily} / ថ្ងៃ',
                      'កាត់ពីចំណូល Grab ដោយស្វ័យប្រវត្តិ · Grab បង់ឲ្យ '
                          '${v.brand} ប្រចាំខែ · ${v.months} ខែ',
                    ],
            ]);
            expect(find.text(v.deposit), findsNWidgets(2));
          },
          onCheckAndApply: () => _expectTexts(
            english
                ? [
                    '${v.earnings} / day',
                    '${v.name} · daily auto-loan',
                    '${v.daily} / day · from Grab earnings · '
                        '${v.months} months',
                    'I agree that Grab can send these details to ${v.brand}',
                  ]
                : [
                    '${v.earnings} / ថ្ងៃ',
                    '${v.name} · បង់រំលោះប្រចាំថ្ងៃ',
                    '${v.daily} / ថ្ងៃ · កាត់ពីចំណូល Grab · ${v.months} ខែ',
                    'ខ្ញុំយល់ព្រមឲ្យ Grab ផ្ញើព័ត៌មាននេះទៅ ${v.brand}',
                  ],
          ),
          onSent: () =>
              _expectTexts([english ? 'Application sent' : 'បានផ្ញើពាក្យ']),
          onApproved: () => _expectTexts([
            v.daily,
            ...english
                ? [
                    '${v.name} $type · daily auto-loan',
                    'Thu 31 Dec · ${v.brand} shop, Toul Kork',
                  ]
                : [
                    '${v.name} $type · បង់រំលោះប្រចាំថ្ងៃ',
                    'ថ្ងៃព្រហស្បតិ៍ 31 ធ្នូ · ហាង ${v.brand} ទួលគោក',
                  ],
          ]),
        );
      });

      testWidgets('O.04V shows ${v.name} ($language)', (tester) async {
        _setPhoneSize(tester, const Size(375, 812));
        await tester.pumpWidget(_app(_comparison(v.id), language: language));
        await tester.pumpAndSettle();

        _expectFits(tester, CompareLoanOffersScreen);
        _expectTexts(['${v.name} · ${v.price}']);
        final cards = find.byType(LoanOfferCard);
        expect(cards, findsNWidgets(2));

        String badCbc(bool accepted) => english
            ? (accepted ? 'Accepted' : 'Not accepted')
            : (accepted ? 'ទទួលយក' : 'មិនទទួលយក');
        String monthly(String amount) => english
            ? '$amount / month · ${v.years} years'
            : '$amount / ខែ · ${v.years} ឆ្នាំ';
        final bankTitle = v.bank.toUpperCase();
        _expectTexts([
          english ? '${v.brand} offer' : 'ការផ្ដល់ជូនពី ${v.brand}',
          v.upfront,
          monthly(v.brandMonthly),
          badCbc(v.brandBadCbc),
          english ? 'Apply · ${v.brand}' : 'ដាក់ពាក្យ · ${v.brand}',
        ], within: cards.first);
        _expectTexts([
          english ? '${v.interest} / year' : '${v.interest} / ឆ្នាំ',
          monthly(v.bankMonthly),
          badCbc(v.bankBadCbc),
          english ? 'Apply · ${v.bank} Bank' : 'ដាក់ពាក្យ · ${v.bank} Bank',
        ], within: cards.last);
        // "ABA Bank" is both the English title and the bank's name.
        expect(
          find.descendant(
            of: cards.last,
            matching: find.text(
              english ? '$bankTitle Bank' : 'ធនាគារ $bankTitle',
            ),
          ),
          english && bankTitle == v.bank ? findsNWidgets(2) : findsOneWidget,
        );
      });

      for (final textScale in [1.0, 1.3]) {
        testWidgets(
          '${v.name} fits a small phone at ${textScale}x ($language)',
          (tester) async {
            _setPhoneSize(tester, const Size(320, 568));
            await tester.pumpWidget(
              _app(_dailyLoan(v.id), language: language, textScale: textScale),
            );
            await tester.pumpAndSettle();
            await _applyForDailyLoan(
              tester,
              onDailyLoan: () {},
              onCheckAndApply: () {},
              onSent: () {},
              onApproved: () {},
            );

            // Removes the open screens before showing O.04V.
            await tester.pumpWidget(const SizedBox());
            await tester.pumpWidget(
              _app(_comparison(v.id), language: language, textScale: textScale),
            );
            await tester.pumpAndSettle();
            _expectFits(tester, CompareLoanOffersScreen);
          },
        );
      }
    }

    testWidgets('the photo and logos of ${v.name} can be loaded', (
      tester,
    ) async {
      _setPhoneSize(tester, const Size(375, 812));
      final failed = <Object>[];
      for (final screen in [_dailyLoan(v.id), _comparison(v.id)]) {
        await tester.pumpWidget(_app(screen));
        await tester.pumpAndSettle();
        final images = find.byType(Image).evaluate().toList();
        expect(images, isNotEmpty);
        await tester.runAsync(() async {
          for (final element in images) {
            await precacheImage(
              (element.widget as Image).image,
              element,
              onError: (error, _) => failed.add(error),
            );
          }
        });
        await tester.pumpWidget(const SizedBox());
      }
      expect(failed, isEmpty);
    });

    test('${v.name} has the right id, brand and type', () async {
      final daily = await _repository.fetchDailyLoanOffer(vehicleId: v.id);
      final comparison = await _repository.fetchLoanComparison(vehicleId: v.id);

      expect(daily.vehicle, same(comparison.vehicle));
      expect(daily.vehicle.id, v.id);
      expect(daily.vehicle.brand, v.brand);
      expect(daily.vehicle.type, v.type);
    });
  }

  testWidgets('brand offers show a logo if there is one', (tester) async {
    for (final v in _vehicles) {
      await tester.pumpWidget(_app(_comparison(v.id)));
      await tester.pumpAndSettle();

      final brandCard = find.byType(LoanOfferCard).first;
      expect(
        find.descendant(of: brandCard, matching: find.byType(PartnerLogo)),
        _withoutBrandLogo.contains(v.id) ? findsNothing : findsOneWidget,
        reason: v.name,
      );
      expect(
        find.descendant(
          of: brandCard,
          matching: find.byIcon(Icons.business_outlined),
        ),
        findsNothing,
        reason: v.name,
      );
    }
  });

  for (final (type, icon) in [
    (VehicleType.tukTuk, Icons.electric_rickshaw),
    (VehicleType.motorbike, Icons.two_wheeler),
    (VehicleType.car, Icons.directions_car),
  ]) {
    testWidgets('a missing ${type.name} photo shows its icon', (tester) async {
      await tester.pumpWidget(
        _app(
          Scaffold(
            body: VehicleSummary(
              vehicle: Vehicle(
                id: 'volt',
                name: 'Volt',
                brand: 'Volt',
                type: type,
                price: 5000,
                imageAsset: 'assets/images/vehicles/missing.png',
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byIcon(icon), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  test('the mock fails for an unknown vehicle', () {
    final isUnknown = throwsA(
      isA<UnknownVehicleException>().having(
        (error) => error.vehicleId,
        'vehicleId',
        'tesla',
      ),
    );
    expect(_repository.fetchDailyLoanOffer(vehicleId: 'tesla'), isUnknown);
    expect(_repository.fetchLoanComparison(vehicleId: 'tesla'), isUnknown);
  });

  const unknownMessages = {
    'en': 'We could not find a loan for this vehicle',
    'km': 'រកមិនឃើញកម្ចីសម្រាប់យានយន្តនេះទេ',
  };
  for (final (name, loader) in [('M.06', _dailyLoan), ('O.04V', _comparison)]) {
    for (final MapEntry(key: language, value: message)
        in unknownMessages.entries) {
      testWidgets('$name explains an unknown vehicle ($language)', (
        tester,
      ) async {
        _setPhoneSize(tester, const Size(320, 568));
        await tester.pumpWidget(
          _app(loader('tesla'), language: language, textScale: 2),
        );
        await tester.pumpAndSettle();

        _expectFits(tester, UnknownVehicleScreen);
        expect(find.text(message), findsOneWidget);
        // Trying again would not help.
        expect(find.byType(TextButton), findsNothing);
      });
    }

    testWidgets('$name loads again when the vehicle changes', (tester) async {
      await tester.pumpWidget(_app(loader('byd_m6')));
      await tester.pumpAndSettle();
      expect(find.textContaining('BYD M6'), findsOneWidget);

      await tester.pumpWidget(_app(loader('chetak')));
      await tester.pumpAndSettle();
      expect(find.textContaining('BYD M6'), findsNothing);
      expect(find.textContaining('Chetak'), findsWidgets);
    });
  }
}
