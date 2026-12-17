//// Remote address checks adapted from chapter 10 of Scott Wlaschin's book.
//// Each error carries the data specified in the type definition on page 192.

@target(erlang)
import gleam/erlang/process.{type Subject}

pub type AddressError {
  InvalidFormat(String)
  AddressNotFound(String)
  TimedOut
}

pub fn validation_message(error: AddressError) -> String {
  case error {
    InvalidFormat(_) -> "Address has bad format"
    AddressNotFound(_) -> "Address not found"
    TimedOut -> "Address check timed out"
  }
}

@target(erlang)
/// The request function starts the lookup and returns immediately.
/// Each request gets its own reply channel.
pub fn check(
  address: String,
  request: fn(String, Subject(Result(String, AddressError))) -> Nil,
  within_ms: Int,
) -> Result(String, AddressError) {
  let reply = process.new_subject()
  request(address, reply)
  case process.receive(reply, within: within_ms) {
    Ok(result) -> result
    Error(Nil) -> Error(TimedOut)
  }
}
