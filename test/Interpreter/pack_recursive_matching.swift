// RUN: %target-run-simple-swift(-swift-version 6 -enable-experimental-feature PackDestructuring -Xfrontend -sil-verify-all) | %FileCheck %s
// RUN: %target-run-simple-swift(-swift-version 6 -O -enable-experimental-feature PackDestructuring -Xfrontend -sil-verify-all) | %FileCheck %s
// REQUIRES: executable_test
// REQUIRES: swift_feature_PackDestructuring

func rebuild<each T>(_ values: repeat each T) -> (repeat each T) {
  guard let (first, repeat each rest) = (repeat each values) else { return () }
  return (first, repeat each rebuild(repeat each rest))
}

func count<each T>(_ values: repeat each T) -> Int {
  guard let (first, repeat each rest) = (repeat each values) else { return 0 }
  return switch (first, repeat each rest) {
  case let (_, repeat each suffix):
    1 + count(repeat each suffix)
  }
}

func even<each T>(_ values: repeat each T) -> Bool {
  guard let (_, repeat each rest) = (repeat each values) else { return true }
  return !even(repeat each rest)
}

func visit<each T>(_ values: repeat each T) {
  guard let (first, repeat each rest) = (repeat each values) else {
    precondition(#function == "visit(_:)")
    return
  }
  precondition(#function == "visit(_:)")
  let show = {
    precondition(#function == "visit(_:)")
    print(first)
  }
  show()
  visit(repeat each rest)
}

func hashXOR<each T: Hashable & CustomStringConvertible>(_ values: repeat each T) -> Int {
  guard let (first, repeat each rest) = (repeat each values) else { return 0 }
  return first.hashValue ^ first.description.hashValue ^ hashXOR(repeat each rest)
}

struct Input<each T: Hashable & CustomStringConvertible> {
  let tuple: (repeat each T)
  @inline(never)
  func check() -> Int { hashXOR(repeat each tuple) }
}

// The two fields of a tuple-valued argument are a single pack element.
visit()
visit(1, ("two", true), 3.5)
// CHECK: 1
// CHECK-NEXT: ("two", true)
// CHECK-NEXT: 3.5
print(count(), count((1, "two")), count(1, "two", false))
print(even(), even(1), even(1, "two"))
// CHECK-NEXT: 0 1 3
// CHECK-NEXT: true false true

let _: () = rebuild()
let singleton: Int = rebuild(42)
let nested: (Int, Bool) = rebuild((1, true))
let optional: Int? = rebuild(Int?.none)
precondition(singleton == 42 && nested == (1, true) && optional == nil)
precondition(count(0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19) == 20)
let mixed = rebuild(1, "two", false, (4.5, 9))
precondition(mixed.0 == 1 && mixed.1 == "two" && !mixed.2 && mixed.3 == (4.5, 9))

// A specialized pack may have different lowered and formal element types.
let (metatype, call) = rebuild(Int.self, { (x: Int) in x + 1 })
precondition(metatype == Int.self && call(41) == 42)

let input = Input<Int, Bool>(tuple: (7, false))
let expected = 7.hashValue ^ "7".hashValue ^ false.hashValue ^ "false".hashValue
precondition(input.check() == expected)

// Neither the result pack nor the suffix can keep a borrowed address alive.
final class Counter { var released = 0 }
final class Marker {
  let counter: Counter
  init(_ counter: Counter) { self.counter = counter }
  deinit { counter.released += 1 }
}

@inline(never)
func checkLifetime(_ counter: Counter) {
  let x = Marker(counter)
  let y = Marker(counter)
  let tuple = rebuild(x, [y], Optional<Marker>.none, "abc")
  precondition(tuple.0 === x && tuple.1[0] === y && tuple.2 == nil && tuple.3 == "abc")
  withExtendedLifetime(tuple) { precondition(counter.released == 0) }
}

let counter = Counter()
checkLifetime(counter)
print(counter.released)
// CHECK-NEXT: 2
