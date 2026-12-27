import KanshoK8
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
  K5Audit.walk (← Lean.getEnv) #[`KanshoK8.grounded,`KanshoK8.beyondImmediate,`KanshoK8.noExternalGoal,`KanshoK8.enough,`KanshoK8.noPost,`KanshoK8.expand,`KanshoK8.hasExtension,`KanshoK8.longer,`KanshoK8.census,`KanshoK8.stablePopulation,`KanshoK8.growth,`KanshoK8.continual,`KanshoK8.locallyGone,`KanshoK8.finiteWindow,`KanshoK8.bracket,`KanshoK8.stopIff,`KanshoK8.refinePool,`KanshoK8.unavoidable,`KanshoK8.shrink,`KanshoK8.closedIff,`KanshoK8.mimic,`KanshoK8.least,`KanshoK8.robustBellman,`KanshoK8.controller,`KanshoK8.reject,`KanshoK8.soundPolicy,`KanshoK8.realizes,`KanshoK8.minimax,`KanshoK8.reachableMono,`KanshoK8.extremes,`KanshoK8.stopGraph,`KanshoK8.emits,`KanshoK8.retire,`KanshoK8.descend,`KanshoK8.liveDown,`KanshoK8.downIff,`KanshoK8.newEveryDepth,`KanshoK8.resolves,`KanshoK8.phantom,`KanshoK8.newGoal,`KanshoK8.k8Reverse,`KanshoK8.doubleFlip,`KanshoK8.inverseActive,`KanshoK8.sameSupport,`KanshoK8.directionLost]
