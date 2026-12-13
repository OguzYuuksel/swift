//===--- PackSplit.h - Conditional pack bindings ----------------*- C++ -*-===//
//
// This source file is part of the Swift.org open source project
//
// Copyright (c) 2026 Apple Inc. and the Swift project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
//
// See https://swift.org/LICENSE.txt for license information
// See https://swift.org/CONTRIBUTORS.txt for the list of Swift project authors
//
//===----------------------------------------------------------------------===//

#ifndef SWIFT_AST_PACKSPLIT_H
#define SWIFT_AST_PACKSPLIT_H

#include "swift/AST/Decl.h"
#include "swift/AST/Types.h"

namespace swift {

constexpr llvm::StringLiteral PackSplitContinuationName = "$packSplit";

/// This local function holds the nonempty branch of a split. Its generic
/// signature extends the enclosing pack with a head type and a tail pack.
inline bool isPackSplitContinuation(const AbstractFunctionDecl *fn) {
  return fn->isSynthesized() &&
         fn->getBaseName().userFacingName() == PackSplitContinuationName;
}

/// A direct result must be a trivial scalar with a single native component.
/// Void and indirect result packs are handled separately.
inline bool isDirectPackSplitResult(Type type) {
  return type->isInt() || type->isUInt() || type->isBool() || type->isFloat() ||
         type->isDouble();
}

} // namespace swift

#endif
