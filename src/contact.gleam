//// The single-table design from chapter 12 of Scott Wlaschin's book, adapted to Gleam and SQLite.

import gleam/dynamic/decode
import gleam/option.{None, Some}
import gleam/result
import sqlight

pub type Info {
  Email(String)
  Phone(String)
}

pub type ReadError {
  DatabaseError(sqlight.Error)
  MissingRecord
  InvalidRecord
}

/// Check the column combination only. This function skips email and phone syntax validation.
pub fn read_info(db: sqlight.Connection, id: Int) -> Result(Info, ReadError) {
  let row = {
    use is_email <- decode.field(0, decode.int)
    use is_phone <- decode.field(1, decode.int)
    use email <- decode.field(2, decode.optional(decode.string))
    use phone <- decode.field(3, decode.optional(decode.string))
    decode.success(#(is_email, is_phone, email, phone))
  }
  use rows <- result.try(
    sqlight.query(
      "SELECT IsEmail, IsPhone, EmailAddress, PhoneNumber
       FROM ContactInfo WHERE ContactId = ?",
      on: db,
      with: [sqlight.int(id)],
      expecting: row,
    )
    |> result.map_error(DatabaseError),
  )
  case rows {
    [] -> Error(MissingRecord)
    [#(1, 0, Some(email), None)] if email != "" -> Ok(Email(email))
    [#(0, 1, None, Some(phone))] if phone != "" -> Ok(Phone(phone))
    _ -> Error(InvalidRecord)
  }
}
