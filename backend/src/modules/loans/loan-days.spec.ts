import { addDays, autoPayDays, type LoanFacts, loanDays } from './loan-days.js';

const today = '2027-01-10';

// A WEGO loan: $3 a day for 36 months of 30 days.
const facts = (change: Partial<LoanFacts> = {}): LoanFacts => ({
  startsOn: '2027-01-05',
  today,
  dailyPayment: 3,
  total: 3240,
  paidDays: [],
  paymentsMadeToday: 0,
  pauses: [],
  ...change,
});

/** Every day from [from] to [to]. */
const days = (from: string, to: string) => {
  const list: string[] = [];
  for (let day = from; day <= to; day = addDays(day, 1)) list.push(day);
  return list;
};

describe('loanDays', () => {
  it('counts the days of the loan from the total', () => {
    expect(loanDays(facts()).totalDays).toBe(1080);
  });

  it('counts past days without a payment as missed, oldest first', () => {
    const result = loanDays(facts({ paidDays: ['2027-01-05', '2027-01-07'] }));
    expect(result.missedDays).toEqual([
      '2027-01-06',
      '2027-01-08',
      '2027-01-09',
    ]);
    expect(result.paidDays).toEqual(['2027-01-05', '2027-01-07']);
  });

  it("doesn't count today as missed before it ends", () => {
    const result = loanDays(
      facts({ paidDays: days('2027-01-05', '2027-01-09') }),
    );
    expect(result.missedDays).toEqual([]);
    expect(result.paidToday).toBe(false);
    expect(result.payNowDays).toEqual([today]);
    expect(result.payNowAmount).toBe(3);
  });

  it('pays today and the oldest missed day in one tap', () => {
    const result = loanDays(
      facts({ paidDays: days('2027-01-05', '2027-01-07') }),
    );
    expect(result.missedDays).toEqual(['2027-01-08', '2027-01-09']);
    expect(result.payNowDays).toEqual([today, '2027-01-08']);
    expect(result.payNowAmount).toBe(6);
  });

  it('never takes more than two payments in a day', () => {
    const afterOnePayment = loanDays(
      facts({
        paidDays: [...days('2027-01-05', '2027-01-07'), today],
        paymentsMadeToday: 1,
      }),
    );
    expect(afterOnePayment.payNowDays).toEqual(['2027-01-08']);

    const afterTwo = loanDays(
      facts({
        paidDays: [...days('2027-01-05', '2027-01-08'), today],
        paymentsMadeToday: 2,
      }),
    );
    expect(afterTwo.missedDays).toEqual(['2027-01-09']);
    expect(afterTwo.payNowDays).toEqual([]);
    expect(afterTwo.payNowAmount).toBe(0);
  });

  it('catches up at most one missed day a day, even when nothing is due today', () => {
    const result = loanDays(
      facts({
        paidDays: days('2027-01-05', '2027-01-07'),
        pauses: [{ from: today, to: '2027-01-12' }],
      }),
    );
    expect(result.missedDays).toEqual(['2027-01-08', '2027-01-09']);
    expect(result.payNowDays).toEqual(['2027-01-08']);
  });

  it("doesn't count paused days as missed, and nothing is due while paused", () => {
    const result = loanDays(
      facts({
        paidDays: days('2027-01-05', '2027-01-07'),
        pauses: [{ from: '2027-01-08', to: '2027-01-12' }],
      }),
    );
    expect(result.missedDays).toEqual([]);
    expect(result.pausedDays).toEqual(days('2027-01-08', '2027-01-12'));
    expect(result.payNowDays).toEqual([]);
  });

  it('has nothing to pay before the first day', () => {
    const result = loanDays(facts({ startsOn: '2027-01-11' }));
    expect(result.missedDays).toEqual([]);
    expect(result.payNowDays).toEqual([]);
  });

  it('is paid off once every day is paid, and then takes nothing', () => {
    const short = facts({
      startsOn: '2027-01-08',
      total: 9,
      paidDays: ['2027-01-08', '2027-01-09', today],
      paymentsMadeToday: 1,
    });
    const result = loanDays(short);
    expect(result.totalDays).toBe(3);
    expect(result.paidOff).toBe(true);
    expect(result.payNowDays).toEqual([]);
  });

  it("doesn't take more than is left", () => {
    const result = loanDays(
      facts({
        startsOn: '2027-01-08',
        total: 9,
        paidDays: ['2027-01-09', today],
        paymentsMadeToday: 1,
      }),
    );
    expect(result.missedDays).toEqual(['2027-01-08']);
    expect(result.payNowDays).toEqual(['2027-01-08']);
  });
});

describe('autoPayDays', () => {
  const auto = (change: Partial<Parameters<typeof autoPayDays>[0]> = {}) =>
    autoPayDays({
      startsOn: '2027-01-05',
      today,
      autoPaySince: '2027-01-05',
      dailyPayment: 3,
      total: 3240,
      paidDays: [],
      pauses: [],
      ...change,
    });

  it('pays every unpaid day since it was turned on, up to today', () => {
    expect(auto({ paidDays: ['2027-01-06'] })).toEqual([
      '2027-01-05',
      '2027-01-07',
      '2027-01-08',
      '2027-01-09',
      today,
    ]);
  });

  it('leaves days missed before it was turned on', () => {
    expect(auto({ autoPaySince: '2027-01-09' })).toEqual(['2027-01-09', today]);
  });

  it('skips paused days and pays nothing before the loan starts', () => {
    expect(
      auto({
        autoPaySince: '2027-01-08',
        pauses: [{ from: '2027-01-09', to: '2027-01-12' }],
      }),
    ).toEqual(['2027-01-08']);
    expect(
      auto({ startsOn: '2027-01-11', autoPaySince: '2027-01-11' }),
    ).toEqual([]);
  });

  it('never pays more than the loan', () => {
    expect(auto({ startsOn: '2027-01-09', total: 3, paidDays: [] })).toEqual([
      '2027-01-09',
    ]);
  });
});
