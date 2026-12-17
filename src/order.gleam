//// Selected order processing examples from chapters 6–10 of Scott Wlaschin's book.
//// This example handles products sold by the unit. Prices are in cents.

import gleam/list
import gleam/result

pub type Line {
  Line(code: String, units: Int)
}

pub opaque type UnitQuantity {
  UnitQuantity(Int)
}

pub type OrderError {
  InvalidQuantity(Int)
  PriceUnavailable(String)
  InvalidPrice(String)
  BillingLimitExceeded
}

pub type Event {
  OrderPlaced
  AcknowledgmentSent
  BillableOrderPlaced(cents: Int)
}

pub type GetPrice =
  fn(String) -> Result(Int, Nil)

pub fn unit_quantity(units: Int) -> Result(UnitQuantity, OrderError) {
  case units >= 1 && units <= 1000 {
    True -> Ok(UnitQuantity(units))
    False -> Error(InvalidQuantity(units))
  }
}

type ValidLine {
  ValidLine(code: String, quantity: UnitQuantity)
}

fn validate(line: Line) {
  use quantity <- result.try(unit_quantity(line.units))
  Ok(ValidLine(line.code, quantity))
}

fn price_line(line: ValidLine, get_price: GetPrice) {
  use price <- result.try(
    get_price(line.code)
    |> result.map_error(fn(_) { PriceUnavailable(line.code) }),
  )
  let UnitQuantity(units) = line.quantity
  case price < 0 || price > 100_000 || price * units > 100_000 {
    True -> Error(InvalidPrice(line.code))
    False -> Ok(price * units)
  }
}

fn create_events(total: Int, sent: Bool) {
  let billing = case total > 0 {
    True -> [BillableOrderPlaced(total)]
    False -> []
  }
  case sent {
    True -> [OrderPlaced, AcknowledgmentSent, ..billing]
    False -> [OrderPlaced, ..billing]
  }
}

/// Attempt to send an acknowledgment only after validating the order and calculating the total.
pub fn place_order(
  lines: List(Line),
  get_price: GetPrice,
  send_acknowledgment: fn() -> Bool,
) -> Result(List(Event), OrderError) {
  use valid <- result.try(list.try_map(lines, validate))
  use amounts <- result.try(list.try_map(valid, price_line(_, get_price)))
  let total = list.fold(amounts, 0, fn(sum, cents) { sum + cents })
  case total > 1_000_000 {
    True -> Error(BillingLimitExceeded)
    False -> Ok(create_events(total, send_acknowledgment()))
  }
}
