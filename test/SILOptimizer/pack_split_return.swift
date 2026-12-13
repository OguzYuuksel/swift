// RUN: %target-swift-frontend %s -target %target-swift-5.9-abi-triple -enable-experimental-feature PackDestructuring -emit-sil -verify
// REQUIRES: swift_feature_PackDestructuring

// The leading guard makes this a multi-statement function even though
// the nonempty branch consists of just one expression.
func missingReturn<each T>(_ values: repeat each T) -> Int {
  guard let (_, repeat each rest) = (repeat each values) else { return 0 }
  1 // expected-warning {{integer literal is unused}}
    // expected-error@-1 {{missing return in global function expected to return 'Int'}}
    // expected-note@-2 {{did you mean to return the last expression?}}{{3-3=return }}
}
