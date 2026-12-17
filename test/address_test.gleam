import address
@target(erlang)
import gleam/erlang/process

@target(erlang)
pub fn checked_address_test() {
  let request = fn(raw, reply) {
    let _ = process.spawn(fn() { process.send(reply, Ok(raw <> ", CA")) })
    Nil
  }
  assert address.check("Redding", request, 1000) == Ok("Redding, CA")
}

@target(erlang)
pub fn unknown_address_test() {
  let missing = fn(_, reply) {
    process.send(reply, Error(address.AddressNotFound("?")))
  }
  assert address.check("?", missing, 1000)
    == Error(address.AddressNotFound("?"))
}

@target(erlang)
pub fn timeout_test() {
  assert address.check("Redding", fn(_, _) { Nil }, 0)
    == Error(address.TimedOut)
}

pub fn error_mapping_test() {
  assert address.validation_message(address.AddressNotFound("unknown"))
    == "Address not found"
  assert address.validation_message(address.InvalidFormat(""))
    == "Address has bad format"
  assert address.validation_message(address.TimedOut)
    == "Address check timed out"
}
