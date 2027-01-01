import { type OfferTerms, suggestPaymentOption } from './payment-options.js';

// WEGO's offers, as seeded.
const daily: OfferTerms = {
  id: 'daily',
  type: 'dailyAutoLoan',
  lender: 'Grab',
  deposit: 780,
  payment: 3,
  paymentPeriod: 'day',
  termMonths: 36,
};
const brand: OfferTerms = {
  id: 'brand',
  type: 'autoLoan',
  lender: 'WEGO',
  deposit: 300,
  payment: 100,
  paymentPeriod: 'month',
  termMonths: 36,
};
const bank: OfferTerms = {
  id: 'bank',
  type: 'autoLoan',
  lender: 'Woori Bank',
  deposit: null,
  payment: 125,
  paymentPeriod: 'month',
  termMonths: 36,
};
const rent: OfferTerms = {
  id: 'rent',
  type: 'rent',
  lender: 'WEGO',
  deposit: 150,
  payment: 70,
  paymentPeriod: 'month',
  termMonths: 12,
};
const wego = [daily, brand, bank, rent];

describe('suggestPaymentOption', () => {
  it('works out what each offer costs the driver a day', () => {
    const { options } = suggestPaymentOption(wego, 22, 25);

    expect(
      options.map(
        ({ id, dailyCost, sharePercent, keepPerDay, affordable }) => ({
          id,
          dailyCost,
          sharePercent,
          keepPerDay,
          affordable,
        }),
      ),
    ).toEqual([
      {
        id: 'daily',
        dailyCost: 3,
        sharePercent: 14,
        keepPerDay: 19,
        affordable: true,
      },
      {
        id: 'brand',
        dailyCost: 3.33,
        sharePercent: 15,
        keepPerDay: 18.67,
        affordable: true,
      },
      {
        id: 'bank',
        dailyCost: 4.17,
        sharePercent: 19,
        keepPerDay: 17.83,
        affordable: true,
      },
      {
        id: 'rent',
        dailyCost: 2.33,
        sharePercent: 11,
        keepPerDay: 19.67,
        affordable: true,
      },
    ]);
  });

  it('suggests the cheapest loan, even when rent costs less', () => {
    const { suggested } = suggestPaymentOption(wego, 22, 25);
    expect(suggested?.id).toBe('daily');
  });

  it('leaves out loans that cost more than the share of earnings', () => {
    // 25% of $14 is $3.50: only the daily auto-loan and rent fit.
    expect(suggestPaymentOption(wego, 14, 25).suggested?.id).toBe('daily');
    // 25% of $11.60 is $2.90: no loan fits.
    expect(
      suggestPaymentOption([daily, brand, bank], 11.6, 25).suggested,
    ).toBeNull();
  });

  it('suggests rent when no loan fits but rent does', () => {
    // 25% of $11 is $2.75: only rent ($2.33) fits.
    expect(suggestPaymentOption(wego, 11, 25).suggested?.id).toBe('rent');
  });

  it('suggests nothing when nothing fits', () => {
    expect(suggestPaymentOption(wego, 8, 25).suggested).toBeNull();
    expect(suggestPaymentOption(wego, 0, 25).suggested).toBeNull();
  });

  it('counts an offer that costs exactly the limit as fitting', () => {
    // 25% of $12 is $3.00, the daily auto-loan's payment.
    expect(suggestPaymentOption([daily], 12, 25).suggested?.id).toBe('daily');
  });

  it('on the same daily cost, prefers a known and lower deposit', () => {
    const cheaperDeposit = { ...brand, id: 'cheaper', deposit: 100 };
    const unknownDeposit = { ...brand, id: 'unknown', deposit: null };

    expect(
      suggestPaymentOption([brand, cheaperDeposit], 22, 25).suggested?.id,
    ).toBe('cheaper');
    expect(
      suggestPaymentOption([unknownDeposit, brand], 22, 25).suggested?.id,
    ).toBe('brand');
  });

  it('follows the share setting', () => {
    // 10% of $22 is $2.20: nothing fits.
    expect(suggestPaymentOption(wego, 22, 10).suggested).toBeNull();
  });
});
