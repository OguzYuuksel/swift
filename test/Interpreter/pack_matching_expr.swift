// RUN: %target-run-simple-swift(-swift-version 6 -enable-experimental-feature PackDestructuring -Xfrontend -sil-verify-all) | %FileCheck %s
// RUN: %target-run-simple-swift(-swift-version 6 -O -enable-experimental-feature PackDestructuring -Xfrontend -sil-verify-all) | %FileCheck %s
// REQUIRES: executable_test
// REQUIRES: swift_feature_PackDestructuring

func forward<each T>(_ values: repeat each T) -> (repeat each T) {
  (repeat each values)
}

func project(_ tuple: (Int, String, Bool)) -> (String, Bool) {
  return switch tuple {
  case let (x, repeat each rest) where x > 0 && rest.1:
    forward(repeat each rest)
  case let (_, name, repeat each flag):
    (name, repeat each flag)
  }
}

print(project((1, "one", true)))
print(project((0, "zero", false)))
// CHECK: ("one", true)
// CHECK-NEXT: ("zero", false)

func unpack<Head, each T>(
  _ result: Result<(Head, repeat each T), Error>
) -> (repeat each T)? {
  return switch result {
  case let .success(_, repeat each rest):
    .some(forward(repeat each rest))
  case .failure:
    nil
  }
}

func test<Head, each T>(_ head: Head, _ tail: repeat each T) {
  let value: Result<(Head, repeat each T), Error> = .success((head, repeat each tail))
  print(unpack(value)!)
}

test(2)
test(3, "three", true)
// CHECK-NEXT: ()
// CHECK-NEXT: ("three", true)

func select(_ value: (Int, (String, Bool))?) -> (Int, (String, Bool)) {
  return if let (count, repeat each pair) = value, pair.1 {
    (count, repeat each pair)
  } else {
    (0, ("none", false))
  }
}

print(select((4, ("four", true))))
print(select(nil))
// CHECK-NEXT: (4, ("four", true))
// CHECK-NEXT: (0, ("none", false))

func closure(_ value: (Int, String)?) -> String {
  let body: () -> String = {
    guard let (x, name, repeat each empty) = value else { return "nil" }
    let (a, repeat each b) = forward(x, name, repeat each empty)
    return String(a) + b
  }
  return body()
}

print(closure((5, "five")))
print(closure(nil))
// CHECK-NEXT: 5five
// CHECK-NEXT: nil

// The first overload projects a singleton suffix. Its expansion must not
// change the argument list when the second overload is tried.
func choose(_ body: ((Int, Bool)) -> String) -> String { body((1, false)) }
func choose(_ body: ((String, Int, Bool)) -> String) -> String {
  body(("six", 6, true))
}

func describe(_ name: String, _ count: Int, _ flag: Bool) -> String {
  flag ? name + String(count) : "none"
}

let description = choose { tuple in
  let (name, repeat each rest) = tuple
  return String(describing: describe(name, repeat each rest))
}
print(description)
// CHECK-NEXT: six6
