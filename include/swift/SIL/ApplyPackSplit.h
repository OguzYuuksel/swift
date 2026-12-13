//===--- ApplyPackSplit.h - Verify pack splitting ---------------*- C++ -*-===//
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

#ifndef SWIFT_SIL_APPLYPACKSPLIT_H
#define SWIFT_SIL_APPLYPACKSPLIT_H

#include "swift/AST/PackSplit.h"
#include "swift/SIL/SILInstruction.h"

namespace swift {

/// applyPackSplit has no source-level declaration. Its single substitution
/// instantiates the outer pack of the continuation. Validate the operands and
/// recover that outer signature for both the SIL parser and the verifier.
template <typename Arguments>
CanGenericSignature getPackSplitSourceSignature(const Arguments &args,
                                                SILType result) {
  if ((args.size() != 2 && args.size() != 3) ||
      !isa<FunctionRefInst>(args[0]) || !result.isObject())
    return nullptr;

  SILType continuation = args[0]->getType();
  auto fn = continuation.getAs<SILFunctionType>();
  if (!fn || fn->getRepresentation() != SILFunctionTypeRepresentation::Thin ||
      fn->isAsync() || fn->isCoroutine() || fn->hasErrorResult() ||
      !fn->isPolymorphic() || fn->getPatternSubstitutions())
    return nullptr;

  auto signature = fn->getInvocationGenericSignature();
  auto params = signature.getGenericParams();
  if (params.size() != 3 || params[0]->getDepth() != 0 ||
      params[1]->getDepth() != 1 || params[2]->getDepth() != 1 ||
      !params[0]->isParameterPack() || params[1]->isParameterPack() ||
      params[1]->isValue() || !params[2]->isParameterPack())
    return nullptr;
  CanType original = params[0], head = params[1], tail = params[2];

  // Every witness needed by the continuation must come from the input pack.
  SmallVector<Requirement, 2> requirements;
  for (auto &req : signature.getRequirements()) {
    if (req.getKind() != RequirementKind::Conformance)
      return nullptr;
    CanType type = req.getFirstType()->getCanonicalType();
    if (type == original)
      requirements.push_back(req);
    else if ((type != head && type != tail) ||
             !llvm::any_of(requirements, [&](const Requirement &source) {
               return source.getProtocolDecl() == req.getProtocolDecl();
             }))
      return nullptr;
  }

  SILType input = args[1]->getType();
  auto pack = input.getAs<SILPackType>();
  if (!input.isAddress() || !pack || !pack->isElementAddress())
    return nullptr;

  auto parameters = fn->getParameters();
  if (parameters.size() != 2 ||
      parameters[0].getConvention() !=
          ParameterConvention::Indirect_In_Guaranteed ||
      parameters[0].getInterfaceType() != head ||
      parameters[1].getConvention() != ParameterConvention::Pack_Guaranteed)
    return nullptr;
  auto suffix = dyn_cast<SILPackType>(parameters[1].getInterfaceType());
  if (!suffix || !suffix->isElementAddress() ||
      suffix->getApproximateFormalPackType() !=
          CanPackType::getSingletonPackExpansion(tail))
    return nullptr;

  auto results = fn->getResults();
  if (args.size() == 3) {
    if (args[2]->getType() != input || !result.isVoid() ||
        results.size() != 2 ||
        results[0].getConvention() != ResultConvention::Indirect ||
        results[0].getInterfaceType() != head ||
        results[1].getConvention() != ResultConvention::Pack ||
        results[1].getInterfaceType() != suffix)
      return nullptr;
  } else if (result.isVoid()) {
    if (!results.empty())
      return nullptr;
  } else if (!isDirectPackSplitResult(result.getASTType()) ||
             results.size() != 1 ||
             results[0].getConvention() != ResultConvention::Unowned ||
             results[0].getInterfaceType() != result.getASTType()) {
    return nullptr;
  }

  return CanGenericSignature::getCanonical({params[0].getPointer()},
                                           requirements);
}

/// Compare lowered types because a specialized pack can contain metatypes or
/// function types whose SIL representations differ from their formal types.
inline bool packSplitInputMatches(SILModule &module, SILType input,
                                  SubstitutionMap subs) {
  if (!subs.getReplacementTypes().front()->is<PackType>())
    return false;
  auto original = subs.getGenericSignature()
                      .getCanonicalSignature()
                      .getGenericParams()
                      .front();
  auto pattern =
      SILPackType::get(original->getASTContext(),
                       /*elementIsAddress=*/true,
                       {CanPackExpansionType::get(original, original)});
  return SILType::getPrimitiveAddressType(pattern).subst(module, subs) == input;
}

} // namespace swift

#endif
