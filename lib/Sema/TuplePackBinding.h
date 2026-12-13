//===--- TuplePackBinding.h - Tuple pack bindings ---------------*- C++ -*-===//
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

#ifndef SWIFT_SEMA_TUPLEPACKBINDING_H
#define SWIFT_SEMA_TUPLEPACKBINDING_H

namespace swift {
class Expr;
class Type;
class VarDecl;

/// Check the subject's ownership and agreement across case alternatives.
bool diagnoseCasePackBinding(VarDecl *var, Type subjectType);

namespace constraints {
class ConstraintSystem;

/// Expand references to tuple bindings inferred while solving an enclosing
/// expression, after the types of its pattern variables become available.
Expr *expandTupleBindings(ConstraintSystem &cs, Expr *expr);

} // namespace constraints
} // namespace swift

#endif
