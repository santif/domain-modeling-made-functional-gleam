# Domain Modeling Made Functional in Gleam

[![Tests](https://github.com/santif/domain-modeling-made-functional-gleam/actions/workflows/verify.yml/badge.svg)](https://github.com/santif/domain-modeling-made-functional-gleam/actions/workflows/verify.yml)

This independent project adapts selected F# examples from Scott Wlaschin's [*Domain Modeling Made Functional*](https://pragprog.com/titles/swdddf/domain-modeling-made-functional/) to Gleam. Each example shows how types and functions can express a business rule.

Start with [an order that arrives as JSON](test/dmmf_gleam_test.gleam#L41-L47). The customer orders two units at 125 cents and three at 200 cents. Follow [`place_order`](src/order.gleam#L71) to see why the billing event carries 850 cents. Then [try an invalid quantity](test/dmmf_gleam_test.gleam#L32-L39) and see why the workflow never looks up a price.

## Run the tests

Install Gleam, Erlang/OTP, Rebar3, Node.js, and a C compiler for the SQLite driver. The [CI workflow](.github/workflows/verify.yml) uses Gleam 1.19.2, Erlang/OTP 29.1.3, Rebar3 3.27.3, and Node.js 26.13.1.

```sh
git clone https://github.com/santif/domain-modeling-made-functional-gleam.git
cd domain-modeling-made-functional-gleam
./verify.sh
```

The [verification script](verify.sh) checks formatting, builds the project, and runs the tests on both Erlang and JavaScript. It also checks that the compiler rejects two [invalid examples](negative) for the expected reasons. To run just the Erlang tests, use `gleam test`.

## Reading guide

The first set of examples covers chapter 4 and chapters 6 through 13. More examples are planned.

| Chapter | Example | What to look for |
| --- | --- | --- |
| 4 | [Payments](src/payment.gleam) | A payment amount and a payment method have distinct types. |
| 6 | [Unit quantities](src/order.gleam) | An opaque type ensures that callers use a constructor that accepts only 1 through 1,000 units. |
| 7–10 | [Order processing](src/order.gleam) | The workflow validates every line before looking up prices. An error stops the remaining steps. |
| 10 | [Address checks](src/address.gleam) | A simulated service replies by sending a message. The [tests](test/address_test.gleam) cover timeouts. |
| 11 | [JSON input](src/transport.gleam) | Decoding checks the shape of the input. The domain checks the business rules. |
| 12 | [Contacts in SQLite](src/contact.gleam) | Nullable columns represent alternatives in a custom type. The tests exercise transactions in memory. |
| 13 | [Shipping](src/shipping.gleam) | One function classifies destinations. A separate rule gives VIP customers free shipping. |

The order example handles products sold by the unit and represents prices in cents. Shipping, contacts, and asynchronous address checks have separate tests. Tests that use Erlang processes run only on the Erlang target.

## Find an example from the book

The [inventory](inventory.csv) lists all 457 code blocks in the source edition, including 419 labeled as F#. It includes blocks that have yet to be ported. Each ID combines the chapter number with the position of the block among all code blocks in that chapter.

For example, `04-025` identifies the definition of `Payment` on page 68. Compare the [Gleam model](src/payment.gleam) with its [test](test/payment_test.gleam) and the [example that fails to compile](negative/method.gleam.txt).

Page numbers refer to the printed book. The file name and line numbers refer to the English and Spanish Markdown files used during preparation, which are kept outside this repository. The `archive_matches` column lists matching files from [PragProg's source archive](https://media.pragprog.com/titles/swdddf/code/swdddf-code.zip). Matching accounts for differences in whitespace and Unicode representation.

## Contributing

Please use English for documentation, code comments, messages, issues, commits, pull requests, and reviews. When adding an example, reference its chapter or inventory ID and run `./verify.sh`.

## Sources and license

These examples adapt [Scott Wlaschin's original code](https://github.com/swlaschin/DomainModelingMadeFunctional) under the [Apache License 2.0](LICENSE). Module comments explain design choices specific to Gleam, Erlang processes, and SQLite. The book's text and illustrations are outside the scope of this repository.
