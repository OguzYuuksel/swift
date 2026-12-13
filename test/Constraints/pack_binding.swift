// RUN: %target-typecheck-verify-swift -target %target-swift-5.9-abi-triple -enable-experimental-feature PackDestructuring
// REQUIRES: swift_feature_PackDestructuring

func bind(_ tuple: (Int, String, Bool)) {
  let (first, repeat each rest) = tuple
  let _: Int = first
  let _: (String, Bool) = rest

  let (_, repeat each singleton) = (0, (1, "two"))
  let _: (Int, String) = singleton
  let (_, _, repeat each empty) = (1, "two")
  let _: () = empty
}

func tail<Head, each Element>(_ tuple: (Head, repeat each Element)) -> (repeat each Element) {
  let (_, repeat each rest) = tuple
  return rest
}

func impossible<each T>(_ values: repeat each T) {
  let (_, repeat each noHead) = ()
  // expected-error@-1 {{tuple pattern has the wrong length}}
  let (_, _, _, repeat each tooShort) = (1, 2)
  // expected-error@-1 {{tuple pattern has the wrong length}}
  let (_, repeat each scalar) = 42
  // expected-error@-1 {{tuple pattern cannot match values of the non-tuple type 'Int'}}
  let (_, repeat each unknown) = (repeat each values)
  // expected-error@-1 {{cannot split a pack of unknown length in a tuple pattern}}
}

@resultBuilder
enum Builder {
  static func buildBlock(_ x: Int) -> Int { x }
}

@Builder func builder() -> Int {
  let (first, repeat each rest) = (1, 2, 3)
  // expected-error@-1 {{pack binding requires an independently type-checked initializer}}
  first
}

func labels() {
  let (a: first, repeat each rest) = (a: 1, b: "two", c: false)
  let _: Int = first
  let _: String = rest.b
  let _: Bool = rest.c

  let (z: _, repeat each invalid) = (a: 1, b: "two", c: false)
  // expected-error@-1 {{tuple pattern element label 'z' must be 'a'}}
}
