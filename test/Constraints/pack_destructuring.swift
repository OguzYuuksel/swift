// RUN: %target-typecheck-verify-swift -target %target-swift-5.9-abi-triple -enable-experimental-feature PackDestructuring
// REQUIRES: swift_feature_PackDestructuring

func process<Head, each Tail>(_ head: Head, _ tail: repeat each Tail) -> (Head, repeat each Tail) {
  (head, repeat each tail)
}

func concrete(_ tuple: (Int, String, Bool)) {
  let (first, repeat each rest) = tuple
  let _: Int = first
  let _: (String, Bool) = rest
  let _: (Int, String, Bool) = process(first, repeat each rest)
  let _: (Int, String, Bool) = process(repeat each tuple)
  let _: (Int, String, Bool) = (first, repeat each rest)
  let _: (String, Bool) = (repeat each rest)
  let _: (Int, String, Bool) = process(repeat each (1, "two", true))

  // A single tuple in the suffix occupies exactly one argument.
  let (key, repeat each value) = (1, ("two", true))
  let _: (Int, (String, Bool)) = process(key, repeat each value)
  let (a, b, repeat each empty) = (1, "two")
  let _: (Int, String) = process(a, b, repeat each empty)
}

func preservePack<Head, each T>(_ head: Head, _ values: repeat each T) -> (Head, repeat each T) {
  let (first, repeat each rest) = (head, repeat each values)
  return process(first, repeat each rest)
}

func forward<each T>(_ values: repeat each T) -> (repeat each T) {
  let tuple = (repeat each values)
  return (repeat each tuple)
}

func keepEachMeaning<each T>(_ values: repeat each T) {
  func each<U>(_ value: U, _ other: String) -> U { value }
  func accept<each U>(_ values: repeat each U) {}
  accept(repeat each (each values, "two"))
  accept(repeat each(each values, "two"))
}

func mixed<Head, each T>(_ tuple: (Head, repeat each T)) -> (Head, repeat each T) {
  let (first, repeat each rest) = tuple
  return process(first, repeat each rest)
}

func splitMixed<Head, each T>(_ tuple: (Head, Int, repeat each T)) -> (Head, Int, repeat each T) {
  let _: (Head, Int, repeat each T) = process(repeat each tuple)
  let (first, repeat each rest) = tuple
  return process(first, repeat each rest)
}

func preserveLabelsAndTrailingClosure(_ tuple: (Int, String)) {
  func accept(_ i: Int, _ s: String, flag: Bool, body: () -> Void) {}
  accept(repeat each tuple, flag: true) {}
  let _: (Int, String, flag: Bool) = (repeat each tuple, flag: true)
}

func capture<Head, each T>(_ tuple: (Head, repeat each T)) -> (Head, repeat each T) {
  func local<U>(_ value: U) -> (Head, repeat each T) {
    process(repeat each tuple)
  }
  return local(0)
}

protocol Marker {}
struct Marked: Marker {}
func requireMarker<each T: Marker>(_ values: repeat each T) {}
// expected-note@-1 {{where 'each T' = 'Int'}}

func checkRequirements() {
  let (_, repeat each rest) = (0, Marked(), 1)
  requireMarker(repeat each rest)
  // expected-error@-1 {{global function 'requireMarker' requires that 'Int' conform to 'Marker'}}
}
