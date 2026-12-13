// RUN: %empty-directory(%t)
// RUN: %target-swift-frontend-dump-parse -enable-experimental-feature PackDestructuring -enable-experimental-feature ParserASTGen \
// RUN:   | %sanitize-address > %t/astgen.ast
// RUN: %target-swift-frontend-dump-parse -enable-experimental-feature PackDestructuring \
// RUN:   | %sanitize-address > %t/cpp-parser.ast
// RUN: %diff -u %t/astgen.ast %t/cpp-parser.ast
// RUN: %target-typecheck-verify-swift -target %target-swift-5.9-abi-triple -enable-experimental-feature PackDestructuring -enable-experimental-feature ParserASTGen
// RUN: %target-swift-frontend -parse -verify %S/../Parse/pack_destructuring.swift -enable-experimental-feature PackDestructuring -enable-experimental-feature ParserASTGen
// REQUIRES: swift_swift_parser
// REQUIRES: swift_feature_ParserASTGen
// REQUIRES: swift_feature_PackDestructuring

func split<Head, each Tail>(_ tuple: (Head, repeat each Tail)) -> (Head, repeat each Tail) {
  let (first, repeat each rest) = tuple
  return (first, repeat each rest)
}

func verify(_ tuple: (Int, String, Bool)) {
  let (first, repeat each rest) = tuple
  let _: Int = first
  let _: (String, Bool) = rest
  let (_, _, repeat each empty) = (first, rest)
  let _: () = empty
}

func match(_ result: Result<(Int, String, Bool), Error>) {
  switch result {
  case .success(let first, repeat each rest):
    let _: Int = first
    let _: (String, Bool) = rest
  case .failure:
    break
  }
}
