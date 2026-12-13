// RUN: %target-typecheck-verify-swift -enable-experimental-feature PackDestructuring
// REQUIRES: swift_feature_PackDestructuring

func unknownShape<each T>(_ values: repeat each T) {
  switch (repeat each values) {
  case let (head, repeat each tail): // expected-error {{cannot split a pack of unknown length in a tuple pattern}}
    print(head, tail)
  }
}

func invalidBinding(_ value: (Int, Int)) {
  switch value {
  case var (head, repeat each tail): // expected-error {{a pack binding requires a 'let' pattern}}
    head += 1
    tail += 1
    print(head, tail)
  }

  switch value {
  case let (repeat each head, tail): // expected-error {{a pack binding must be the last, unlabeled element}}
    print(head, tail)
  }
}

enum Payload {
  case a(Int, (String, Bool))
  case b(Int, String, Bool)
}

func differentArities(_ value: Payload) {
  switch value {
  case let .a(x, repeat each tail),
       let .b(x, repeat each tail): // expected-error {{pattern variable 'tail' must bind the same number of elements in each case pattern}}
    print(x, tail)
  }
}

func incomplete(_ value: (Bool, Int, Int)) {
  switch value { // expected-error {{switch must be exhaustive}}
  // expected-note@-1 {{add missing case: '(false, _, _)'}}
  case let (true, repeat each rest):
    print(rest)
  }
}

func switchExpr(_ tuple: (Int, String, Bool)) -> String {
  return switch tuple {
  case let (_, repeat each rest): // expected-error {{pack binding requires an independently type-checked subject}}
    rest.0
  }
}

func conditionalExpr(_ tuple: (Int, String, Bool)?) -> String {
  return if let (_, repeat each rest) = tuple { // expected-error {{pack binding requires an independently type-checked subject}}
    rest.0
  } else {
    "nil"
  }
}

func unknownConditional<each T>(_ values: repeat each T) {
  guard let (head, repeat each tail) = (repeat each values) else {
    // expected-error@-1 {{cannot split a pack of unknown length in a tuple pattern}}
    return
  }
  print(head, tail)
}

func closure(_ tuple: (Int, String, Bool)?) {
  let body: () -> String = {
    guard let (_, repeat each rest) = tuple else {
      // expected-error@-1 {{pack binding requires an independently type-checked subject}}
      return "nil"
    }
    return rest.0
  }
  print(body())
}

enum Wrapper: ~Copyable {
  case wrapped((Int, String, Bool))
}

func consumeWrapper(_ value: consuming Wrapper) {
  switch consume value {
  case let .wrapped((x, repeat each tail)):
    // expected-error@-1 {{a switch pack binding requires a 'Copyable' subject}}
    print(x, tail)
  }
}
