import contact
import gleam/list
import gleeunit
import order.{AcknowledgmentSent, BillableOrderPlaced, Line, OrderPlaced}
import shipping
import sqlight
import transport

pub fn main() {
  gleeunit.main()
}

fn price(code) {
  case code {
    "W0001" -> Ok(125)
    "W0002" -> Ok(200)
    _ -> Error(Nil)
  }
}

fn unexpected_send() {
  panic as "A failed order must never trigger an acknowledgment"
}

pub fn unit_limits_test() {
  assert order.unit_quantity(0) == Error(order.InvalidQuantity(0))
  let assert Ok(_) = order.unit_quantity(1)
  let assert Ok(_) = order.unit_quantity(1000)
  assert order.unit_quantity(1001) == Error(order.InvalidQuantity(1001))
}

pub fn validate_before_pricing_test() {
  let lines = [Line("W0001", 1), Line("W0002", 0)]
  let never = fn(_) {
    panic as "Price lookup must wait until every line passes validation"
  }
  assert order.place_order(lines, never, unexpected_send)
    == Error(order.InvalidQuantity(0))
}

pub fn json_to_events_test() {
  let body =
    "{\"Lines\":[{\"ProductCode\":\"W0001\",\"Quantity\":2},{\"ProductCode\":\"W0002\",\"Quantity\":3}]}"
  let assert Ok(lines) = transport.read_lines(body)
  assert order.place_order(lines, price, fn() { True })
    == Ok([OrderPlaced, AcknowledgmentSent, BillableOrderPlaced(850)])
}

pub fn invalid_json_shape_test() {
  let assert Error(_) =
    transport.read_lines(
      "{\"Lines\":[{\"ProductCode\":\"W0001\",\"Quantity\":\"2\"}]}",
    )
  let assert Error(_) = transport.read_lines("{")
}

pub fn dto_is_not_validation_test() {
  let assert Ok(lines) =
    transport.read_lines(
      "{\"Lines\":[{\"ProductCode\":\"W0001\",\"Quantity\":-3}]}",
    )
  assert order.place_order(lines, price, unexpected_send)
    == Error(order.InvalidQuantity(-3))
}

pub fn missing_price_test() {
  assert order.place_order([Line("W0003", 2)], price, unexpected_send)
    == Error(order.PriceUnavailable("W0003"))
}

pub fn line_price_limits_test() {
  let lines = [Line("W0001", 2)]
  assert order.place_order(lines, fn(_) { Ok(-1) }, unexpected_send)
    == Error(order.InvalidPrice("W0001"))
  assert order.place_order(lines, fn(_) { Ok(50_001) }, unexpected_send)
    == Error(order.InvalidPrice("W0001"))
}

pub fn billing_limit_test() {
  let ten = list.repeat(Line("W0002", 500), 10)
  assert order.place_order(ten, price, fn() { False })
    == Ok([OrderPlaced, BillableOrderPlaced(1_000_000)])
  assert order.place_order([Line("W0001", 1), ..ten], price, unexpected_send)
    == Error(order.BillingLimitExceeded)
}

pub fn no_charge_test() {
  assert order.place_order([Line("W0001", 1)], fn(_) { Ok(0) }, fn() { True })
    == Ok([OrderPlaced, AcknowledgmentSent])
}

pub fn local_shipping_test() {
  list.each(["CA", "OR", "AZ", "NV"], fn(state) {
    assert shipping.cost_cents(shipping.zone("US", state)) == 500
  })
}

pub fn remote_and_international_shipping_test() {
  assert shipping.cost_cents(shipping.zone("US", "NY")) == 1000
  assert shipping.cost_cents(shipping.zone("CA", "NV")) == 2000
}

pub fn free_vip_shipping_test() {
  list.each(
    [shipping.UsLocalState, shipping.UsRemoteState, shipping.International],
    fn(zone) {
      let original =
        shipping.ShippingInfo(shipping.PostalService, shipping.cost_cents(zone))
      assert shipping.free_vip_shipping(original, shipping.Normal) == original
      assert shipping.free_vip_shipping(original, shipping.Vip)
        == shipping.ShippingInfo(shipping.Fedex24, 0)
    },
  )
}

fn with_contacts(run) {
  use db <- sqlight.with_connection(":memory:")
  let assert Ok(Nil) =
    sqlight.exec(
      "CREATE TABLE ContactInfo (
      ContactId INTEGER PRIMARY KEY, IsEmail INTEGER NOT NULL,
      IsPhone INTEGER NOT NULL, EmailAddress TEXT, PhoneNumber TEXT
    );
    INSERT INTO ContactInfo VALUES
      (1, 1, 0, 'a@example.org', NULL),
      (2, 0, 1, NULL, '5550101'),
      (3, 1, 0, NULL, NULL),
      (4, 1, 1, 'a@example.org', '5550101');",
      db,
    )
  run(db)
}

pub fn nullable_columns_test() {
  use db <- with_contacts()
  assert contact.read_info(db, 1) == Ok(contact.Email("a@example.org"))
  assert contact.read_info(db, 2) == Ok(contact.Phone("5550101"))
}

pub fn malformed_record_test() {
  use db <- with_contacts()
  assert contact.read_info(db, 3) == Error(contact.InvalidRecord)
  assert contact.read_info(db, 4) == Error(contact.InvalidRecord)
  assert contact.read_info(db, 5) == Error(contact.MissingRecord)
}

pub fn rollback_test() {
  use db <- with_contacts()
  let assert Ok(Nil) =
    sqlight.exec("BEGIN; DELETE FROM ContactInfo WHERE ContactId = 1;", db)
  assert contact.read_info(db, 1) == Error(contact.MissingRecord)
  let assert Ok(Nil) = sqlight.exec("ROLLBACK;", db)
  assert contact.read_info(db, 1) == Ok(contact.Email("a@example.org"))
}

pub fn query_failure_test() {
  use db <- sqlight.with_connection(":memory:")
  let assert Error(contact.DatabaseError(_)) = contact.read_info(db, 1)
}
