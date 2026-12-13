// RUN: %target-run-simple-swift(-enable-experimental-feature PackDestructuring) | %FileCheck %s
// RUN: %target-run-simple-swift(-O -enable-experimental-feature PackDestructuring) | %FileCheck %s
// REQUIRES: executable_test
// REQUIRES: swift_feature_PackDestructuring

// A pack of unknown length may be empty. Use iteration to obtain a
// nonempty tuple before binding the head and recursing on the suffix.
protocol Nonempty {
  func appending<T>(_ element: T) -> any Nonempty
  func visit()
}

struct Elements<Head, each Tail>: Nonempty {
  let tuple: (Head, repeat each Tail)

  init(_ head: Head, _ tail: repeat each Tail) {
    tuple = (head, repeat each tail)
  }

  func appending<T>(_ element: T) -> any Nonempty {
    let (first, repeat each rest) = tuple
    return Elements<Head, repeat each Tail, T>(first, repeat each rest, element)
  }

  func visit() {
    switch tuple {
    case let (head, repeat each tail):
      print(head)
      visitAll(repeat each tail)
    }
  }
}

func visitAll<each T>(_ values: repeat each T) {
  var elements: (any Nonempty)?
  for value in repeat each values {
    if let current = elements {
      elements = current.appending(value)
    } else {
      elements = Elements(value)
    }
  }
  elements?.visit()
}

visitAll()
visitAll(1, ("two", true), 3.5)
// CHECK: 1
// CHECK-NEXT: ("two", true)
// CHECK-NEXT: 3.5
