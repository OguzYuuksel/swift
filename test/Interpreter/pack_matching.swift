// RUN: %target-run-simple-swift(-swift-version 6 -enable-experimental-feature PackDestructuring -Xfrontend -sil-verify-all) | %FileCheck %s
// RUN: %target-run-simple-swift(-swift-version 6 -O -enable-experimental-feature PackDestructuring -Xfrontend -sil-verify-all) | %FileCheck %s
// REQUIRES: executable_test
// REQUIRES: swift_feature_PackDestructuring

func match<Head, each T>(_ head: Head, _ values: repeat each T) {
  switch (head, repeat each values) {
  case let (first, repeat each rest):
    print(first, (repeat each rest))
  }
}

match(1)
match(2, "two", true)
// CHECK: 1 ()
// CHECK-NEXT: 2 ("two", true)

// A failed guard must leave the subject available for a different split.
// In the second case the suffix is one tuple, so it prints as one argument.
func choose(_ tuple: (Int, String, (Bool, Int))) {
  switch tuple {
  case let (x, repeat each rest) where rest.1.0:
    print(x, rest.0, rest.1.1)
  case let (x, y, repeat each rest):
    print(x, y, repeat each rest)
  }
}

choose((3, "three", (true, 30)))
choose((4, "four", (false, 40)))
// CHECK-NEXT: 3 three 30
// CHECK-NEXT: 4 four (false, 40)

enum Failure: Error { case expected }

func unpack(_ result: Result<(Int, String, Bool), Failure>) {
  switch result {
  case .success(let head, repeat each rest):
    print(head, repeat each rest)
  case .failure:
    print("failure")
  }
}

unpack(.success((5, "five", false)))
unpack(.failure(.expected))
// CHECK-NEXT: 5 five false
// CHECK-NEXT: failure

func optional(_ tuple: (Int, String)?) {
  guard let (x, y, repeat each empty) = tuple else {
    print("none")
    return
  }
  print(x, y, repeat each empty)
}

optional((6, "six"))
optional(nil)
// CHECK-NEXT: 6 six
// CHECK-NEXT: none

func process<Head, each Tail>(
  _ head: Head, _ tail: repeat each Tail
) -> (Head, repeat each Tail) {
  (head, repeat each tail)
}

func forward<Head, each Tail>(_ value: Result<(Head, repeat each Tail), Failure>) {
  switch value {
  case .success(let first, repeat each rest):
    print(process(first, repeat each rest))
  case .failure:
    break
  }
}

func check<Head, each Tail>(_ first: Head, _ tail: repeat each Tail) {
  let value: Result<(Head, repeat each Tail), Failure> = .success((first, repeat each tail))
  forward(value)
}

check(7)
check(8, ("eight", true))
check(9, "nine", false)
// CHECK-NEXT: 7
// CHECK-NEXT: (8, ("eight", true))
// CHECK-NEXT: (9, "nine", false)
