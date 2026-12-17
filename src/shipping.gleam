//// Shipping rules adapted from chapter 13 of Scott Wlaschin's book.
//// A classification function replaces the F# active pattern.

pub type Zone {
  UsLocalState
  UsRemoteState
  International
}

pub type Status {
  Normal
  Vip
}

pub fn zone(country: String, state: String) -> Zone {
  case country, state {
    "US", "CA" | "US", "OR" | "US", "AZ" | "US", "NV" -> UsLocalState
    "US", _ -> UsRemoteState
    _, _ -> International
  }
}

pub type ShippingMethod {
  PostalService
  Fedex24
  Fedex48
  Ups48
}

pub type ShippingInfo {
  ShippingInfo(method: ShippingMethod, cents: Int)
}

pub fn cost_cents(zone: Zone) -> Int {
  case zone {
    UsLocalState -> 500
    UsRemoteState -> 1000
    International -> 2000
  }
}

/// As in Evolution_freeVipShipping.fsx, VIP orders also get a service upgrade.
pub fn free_vip_shipping(info: ShippingInfo, status: Status) -> ShippingInfo {
  case status {
    Normal -> info
    Vip -> ShippingInfo(Fedex24, 0)
  }
}
