import KanshoK10
import Lean
open Lean
namespace K5Audit
set_option maxHeartbeats 0
def watched : List String := ["KUOS.DependentOriginationC60NativeQuotientHorizontalTensorV5_234","KUOS.DependentOriginationGrayC60GrayThreeCategoryCoherenceV5_197","KUOS.DependentOriginationGrayC60GradedGrayThreeCategoryV5_197","KUOS.DependentOriginationGrayC60WangBiGlobalGrayDescentV5_174","KUOS.DependentOriginationGrayC60CyclicGlobalPastingV5_156","KUOS.DependentOriginationGrayNativeSymmetricPhaseV5_156","KUOS.DependentOriginationGrayNativeBraidedCategoryV5_156","KUOS.DependentOriginationGrayKernelHexagonSixCellPastingV5_157","KUOS.DependentOriginationGrayC60WangBiGaugeCollarSixQiCoherenceV5_173","KUOS.DependentOriginationGrayC60MixedBoundaryThreeHomV5_195","KUOS.DependentOriginationGrayC60CalibratedFaceF55BridgeV5_194","KUOS.DependentOriginationGrayC60OriginalF55ThreeHomV5_192","KUOS.DependentOriginationGrayC60ThreeHomCategoriesV5_192","KUOS.DependentOriginationGrayC60F55SourcePhaseLockedAtlasV5_175","KUOS.DependentOriginationGrayC60PresentedInterchangerV5_191","KUOS.DependentOriginationGrayC60WangBiNativeGrayTwoCellsV5_171","KUOS.DependentOriginationGrayC60NativePathFunctorV5_189","KUOS.DependentOriginationGrayC60BraidedThreeSectorV5_188","KUOS.DependentOriginationGrayC60WangBiCoherentHigherAtlasV5_171","KUOS.DependentOriginationGrayC60F55ParityMonoidalProjectionV5_179","KUOS.DependentOriginationGrayC60PhysicalFlagF55BridgeV5_194","KUOS.DependentOriginationGrayC60OriginalFaceDecoratedThreeHomV5_198","KUOS.DependentOriginationGrayC60GrayThreeCategoryCompositionFunctorsV5_197","KUOS.DependentOriginationC60NativeChargeQuotientEquivalenceV5_233","KUOS.DependentOriginationC60NativeExchangeCongruenceQuotientV5_231","KUOS.DependentOriginationC60StrictChargeHorizontalInterchangeV5_230","KUOS.DependentOriginationC60NativeGrayVertexFaceCollarV5_226","KUOS.DependentOriginationC60InterchangerStrictChargeQuotientV5_229","KUOS.DependentOriginationC60ExplicitChargeQuotientSectionV5_244","KUOS.DependentOriginationC60ObstructionFourGradeReductionV5_243"]

def walk (env : Environment) (roots : Array Name) : IO Unit := do
  let mut queue := roots
  let mut seen : Std.HashSet Name := {}
  let mut modules : Std.HashSet Name := {}
  let mut hits := 0
  let mut sources := 0
  let mut project := 0
  for n in roots do
    unless (env.find? n).isSome do throw (IO.userError ("unknown root " ++ n.toString))
  while !queue.isEmpty do
    let n := queue.back!
    queue := queue.pop
    if seen.contains n then continue
    seen := seen.insert n
    let some ci := env.find? n | throw (IO.userError ("missing " ++ n.toString))
    let m := match env.getModuleIdxFor? n with
      | some i => env.header.moduleNames[i.toNat]!
      | none => Name.anonymous
    if !modules.contains m then
      modules := modules.insert m
      if watched.contains m.toString then
        IO.println ("WATCHED_MODULE " ++ m.toString)
        sources := sources+1
    if n.toString.contains "GrayGrade" then
      hits := hits+1
      IO.println ("GRADE_HIT " ++ n.toString)
    if n.toString.startsWith "KUOS." || n.toString.startsWith "Kuu." then project := project+1
    match ci with
    | .inductInfo info =>
      for d in info.ctors do queue := queue.push d
      for d in info.all do queue := queue.push d
    | .recInfo info =>
      for rule in info.rules do
        for d in rule.rhs.getUsedConstants do queue := queue.push d
    | _ => pure ()
    for d in ci.type.getUsedConstants do
      if !seen.contains d then queue := queue.push d
    if let some v := ci.value? (allowOpaque := true) then
      for d in v.getUsedConstants do
        if !seen.contains d then queue := queue.push d
  IO.println s!"K5CLOSURE roots={roots.size} declarations={seen.size} modules={modules.size} project={project} watched={sources} GrayGrade={hits}"
  if hits != 0 || sources != 0 || project == 0 then throw (IO.userError "strict check failed")
end K5Audit

set_option maxHeartbeats 0 in
run_cmd do
  K5Audit.walk (← Lean.getEnv) #[`KanshoK10.excludes,`KanshoK10.mustRefine,`KanshoK10.obstacle,`KanshoK10.induced,`KanshoK10.newlyRequired,`KanshoK10.oneSeat,`KanshoK10.escapesStock,`KanshoK10.finiteDecoderImpossible,`KanshoK10.recurrentBit,`KanshoK10.validate,`KanshoK10.reopen,`KanshoK10.restart,`KanshoK10.silence,`KanshoK10.routeConflict,`KanshoK10.checkHi,`KanshoK10.checkLo,`KanshoK10.generatedOptimum,`KanshoK10.budget,`KanshoK10.deletion,`KanshoK10.storageBound,`KanshoK10.eviction,`KanshoK10.conditionalNoGo,`KanshoK10.alternating,`KanshoK10.stream,`KanshoK10.staleAfterTwo,`KanshoK10.noFinal]
