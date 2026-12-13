// RUN: %target-swift-frontend -parse -verify %s

func disabled() {
  let (_, repeat each rest) = (1, "two", true) // expected-error {{expected pattern}}
}
