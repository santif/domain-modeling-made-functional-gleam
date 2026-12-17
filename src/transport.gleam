//// DTO boundary adapted from chapter 11 of Scott Wlaschin's book.
//// The DTO includes only the fields used in this example.

import gleam/dynamic/decode
import gleam/json
import order

pub fn read_lines(body: String) -> Result(List(order.Line), json.DecodeError) {
  let line = {
    use code <- decode.field("ProductCode", decode.string)
    use units <- decode.field("Quantity", decode.int)
    decode.success(order.Line(code, units))
  }
  let dto = {
    use lines <- decode.field("Lines", decode.list(line))
    decode.success(lines)
  }
  json.parse(body, dto)
}
