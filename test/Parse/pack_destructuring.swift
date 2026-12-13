// RUN: %target-swift-frontend -parse -verify %s -enable-experimental-feature PackDestructuring
// REQUIRES: swift_feature_PackDestructuring

func patterns() {
  let (first, repeat each rest) = (1, "two", true)
  let (_, _, repeat each tail,) = (1, 2)
  let project = { (value: (Int, String, Bool)) in
    let (_, repeat each rest) = value
    return rest
  }

  let (repeat each all) = (1, 2)
  // expected-error@-1 {{pack binding must be the last element of a tuple pattern with at least one preceding element}}
  let (repeat each prefix, last) = (1, 2)
  // expected-error@-1 {{pack binding must be the last element of a tuple pattern with at least one preceding element}}
  let (_, repeat each a, repeat each b) = (1, 2, 3)
  // expected-error@-1 {{pack binding must be the last element of a tuple pattern with at least one preceding element}}
  var (_, repeat each mutable) = (1, 2)
  // expected-error@-1 {{pack binding requires a direct 'let' declaration}}
  let (_, repeat each typed): (Int, Int) = (1, 2)
  // expected-error@-1 {{pack binding requires an initializer without a type annotation}}
  let (_, repeat each missing)
  // expected-error@-1 {{pack binding requires an initializer without a type annotation}}
  let (_, (_, repeat each inner)) = (1, (2, 3))
  // expected-error@-1 {{pack binding requires a direct 'let' declaration}}
  let (_, repeat each) = (1, 2)
  // expected-error@-1 {{expected 'each' followed by an identifier in a pack binding}}
}
