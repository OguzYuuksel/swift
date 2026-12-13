// RUN: %target-run-simple-swift(-enable-experimental-feature PackDestructuring) | %FileCheck %s
// RUN: %target-run-simple-swift(-O -enable-experimental-feature PackDestructuring) | %FileCheck %s
// REQUIRES: executable_test
// REQUIRES: swift_feature_PackDestructuring

func process<Head, each Tail>(_ head: Head, _ tail: repeat each Tail) -> (Head, repeat each Tail) {
  (head, repeat each tail)
}

func check() {
  var evaluations = 0
  func makeTuple() -> (Int, String, Bool) {
    evaluations += 1
    return (1, "two", true)
  }
  let (first, repeat each rest) = makeTuple()
  print(process(first, repeat each rest))
  print(evaluations)
  let tuple = (first, repeat each rest)
  print(process(repeat each tuple))
  let (x, repeat each one) = (2, ("nested", false))
  print(process(x, repeat each one))
  let (a, b, repeat each empty) = (3, "end")
  print(process(a, b, repeat each empty))
}

func forward<Head, each T>(_ head: Head, _ values: repeat each T) -> (Head, repeat each T) {
  let (first, repeat each rest) = (head, repeat each values)
  return process(first, repeat each rest)
}

func project<Head, each T>(_ tuple: (Head, repeat each T)) -> (Head, repeat each T) {
  let (first, repeat each rest) = tuple
  return process(first, repeat each rest)
}

func split<Head, each T>(_ tuple: (Head, repeat each T)) -> (Head, repeat each T) {
  process(repeat each tuple)
}

check()
// CHECK: (1, "two", true)
// CHECK-NEXT: 1
// CHECK-NEXT: (1, "two", true)
// CHECK-NEXT: (2, ("nested", false))
// CHECK-NEXT: (3, "end")
print(forward(4))
// CHECK-NEXT: 4
print(forward(5, "five"))
// CHECK-NEXT: (5, "five")
print(forward(6, "six", false))
// CHECK-NEXT: (6, "six", false)
print(project((7, "seven", true)))
// CHECK-NEXT: (7, "seven", true)
print(split((8, "eight", false)))
// CHECK-NEXT: (8, "eight", false)
let (i, j, repeat each empty) = (9, "nine")
print(process(i, j, repeat each empty))
// CHECK-NEXT: (9, "nine")
