// RUN: %target-run-simple-swift(-enable-experimental-feature PackDestructuring) | %FileCheck %s
// RUN: %target-run-simple-swift(-O -enable-experimental-feature PackDestructuring) | %FileCheck %s
// REQUIRES: executable_test
// REQUIRES: swift_feature_PackDestructuring

// A throw during suffix initialization must release every initialized field.
final class Element {
  deinit { print("released") }
}

enum Failure: Error { case expected }

func fail() throws -> Element {
  throw Failure.expected
}

func checkCleanup() throws {
  let (first, repeat each rest) = (Element(), Element(), try fail(), Element())
  print(first, rest)
}

do {
  try checkCleanup()
} catch {
  print("caught")
}
// CHECK-COUNT-2: released
// CHECK-NEXT: caught
// CHECK-NOT: released
