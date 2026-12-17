//// Adapted from examples 04-021 through 04-025 in Scott Wlaschin's book.
//// PaymentAmount stores an integer number of cents in place of a .NET decimal.

pub type CheckNumber {
  CheckNumber(Int)
}

pub type CardNumber {
  CardNumber(String)
}

pub type CardType {
  Visa
  Mastercard
}

pub type CreditCardInfo {
  CreditCardInfo(card_type: CardType, card_number: CardNumber)
}

pub type PaymentMethod {
  Cash
  Check(CheckNumber)
  Card(CreditCardInfo)
}

pub type PaymentAmount {
  PaymentAmount(cents: Int)
}

pub type Currency {
  Eur
  Usd
}

pub type Payment {
  Payment(amount: PaymentAmount, currency: Currency, method: PaymentMethod)
}
