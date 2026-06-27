# Changelog

## 0.1.0

Initial release.

### Added

* Expression parser
* Exact and approximate arithmetic
* Rational number support
* Diagnostics framework
* Test infrastructure
* Numeric modes (`:exact`, `:approx`)
* Angle modes (`:deg`, `:rad`)
* Precision control (`:precision`)
* Context overview (`:ctx`)
* Builtin functions:

  * `abs()`
  * `sin()`
  * `cos()`
  * `abs()`

* Constants:

  * `pi`
  * `tau`
  * `e`

### Notes

This release establishes the core architecture of ZCAS, including parsing, evaluation, diagnostics, printing, and testing infrastructure.


## 0.1.1

### Added

- `floor()`
- `ceil()`
- `:nummode`
- `:anglemode`
- Gradian (`grad`) angle mode.
- Infrastructure for future variadic builtin functions (e.g. `gcd()`, `min()`, `max()`).

### Fixed

- `abs()` now supports rational numbers.

### Improved

- Expanded builtin function test coverage.
- Improved user-facing error messages.