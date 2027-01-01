/** Days in a month, so monthly payments compare with daily ones. */
export const DAYS_PER_MONTH = 30;

export type OfferKind = 'dailyAutoLoan' | 'autoLoan' | 'rent';

/** One way to pay for a vehicle, as stored. Amounts are US dollars. */
export interface OfferTerms {
  id: string;
  type: OfferKind;
  lender: string;
  /** Null when it isn't known. */
  deposit: number | null;
  payment: number;
  paymentPeriod: 'day' | 'month';
  termMonths: number;
}

/** An offer worked out for one driver. */
export interface PaymentOption extends OfferTerms {
  /** What it costs the driver a day. */
  dailyCost: number;
  /** The daily cost as a share of the driver's earnings, rounded. */
  sharePercent: number;
  /** What the driver still earns a day after paying. */
  keepPerDay: number;
  affordable: boolean;
}

export interface PaymentOptions {
  earningsPerDay: number;
  affordableSharePercent: number;
  /** The best way for this driver, or null when none fits their earnings. */
  suggested: PaymentOption | null;
  options: PaymentOption[];
}

const cents = (value: number) => Math.round(value * 100) / 100;

const isLoan = (option: PaymentOption) => option.type !== 'rent';

/** Cheaper per day first; on a tie, a known and lower deposit first. */
function compare(a: PaymentOption, b: PaymentOption): number {
  if (a.dailyCost !== b.dailyCost) return a.dailyCost - b.dailyCost;
  if (a.deposit === null || b.deposit === null) {
    return (a.deposit === null ? 1 : 0) - (b.deposit === null ? 1 : 0);
  }
  return a.deposit - b.deposit;
}

/**
 * Works out each offer for a driver, and suggests the best way to pay for
 * the vehicle. The goal is for drivers to own their vehicle, so:
 *
 * 1. Among the loans that fit their earnings, the cheapest per day.
 * 2. If no loan fits, the cheapest rent that does.
 * 3. Otherwise, nothing.
 *
 * An offer fits when it costs at most [affordableSharePercent] of the
 * driver's earnings a day.
 */
export function suggestPaymentOption(
  offers: OfferTerms[],
  earningsPerDay: number,
  affordableSharePercent: number,
): PaymentOptions {
  const limit = (earningsPerDay * affordableSharePercent) / 100;

  const options = offers.map((offer): PaymentOption => {
    const dailyCost = cents(
      offer.paymentPeriod === 'day'
        ? offer.payment
        : offer.payment / DAYS_PER_MONTH,
    );
    return {
      ...offer,
      dailyCost,
      sharePercent:
        earningsPerDay > 0 ? Math.round((dailyCost / earningsPerDay) * 100) : 0,
      keepPerDay: cents(earningsPerDay - dailyCost),
      affordable: earningsPerDay > 0 && dailyCost <= limit,
    };
  });

  const affordable = options.filter((option) => option.affordable);
  const best = (candidates: PaymentOption[]) =>
    [...candidates].sort(compare)[0] ?? null;

  return {
    earningsPerDay,
    affordableSharePercent,
    suggested:
      best(affordable.filter(isLoan)) ??
      best(affordable.filter((option) => !isLoan(option))),
    options,
  };
}
