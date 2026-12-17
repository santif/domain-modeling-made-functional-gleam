import payment.{
  Card, CardNumber, Cash, Check, CheckNumber, CreditCardInfo, Payment,
  PaymentAmount, Usd, Visa,
}

pub fn payment_methods_test() {
  let amount = PaymentAmount(250)
  let payment = Payment(amount, Usd, Cash)
  let check = Check(CheckNumber(123))
  let card = Card(CreditCardInfo(Visa, CardNumber("test")))
  assert Payment(..payment, method: check).amount == amount
  assert Payment(..payment, method: card).method == card
}
