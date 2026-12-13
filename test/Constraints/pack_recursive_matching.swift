// RUN: %target-typecheck-verify-swift -target %target-swift-5.9-abi-triple -enable-experimental-feature PackDestructuring
// REQUIRES: swift_feature_PackDestructuring

func capture<each T>(_ values: repeat each T) {
  guard let (first, repeat each rest) = (repeat each values) else { return }
  print((repeat each values)) // expected-error {{the input pack cannot be captured after a conditional split}}
  print(first, (repeat each rest))
}

func failureScope<each T>(_ values: repeat each T) -> Int {
  guard let (first, repeat each rest) = (repeat each values) else {
    let empty = 0
    return empty
  }
  print(first, (repeat each rest))
  return empty // expected-error {{cannot find 'empty' in scope}}
}

func wrongShape<each T>(_ values: repeat each T) -> (repeat each T) {
  guard let (first, repeat each rest) = (repeat each values) else { return () }
  return (first, first, repeat each rest)
  // expected-error@-1 {{pack expansion requires that}}
}
