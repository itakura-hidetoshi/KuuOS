import DEPhysical
import Mathlib.CategoryTheory.Limits.Shapes.Pullback.HasPullback
open CategoryTheory CategoryTheory.Limits Opposite Kuu.F112.Physical R85DA R85DC R85DD R85DE
namespace R85DF
noncomputable section
set_option maxHeartbeats 5000000
universe u v a b

def idle (S : Stage) : Edge S S.l S.l := .core (.refl S.l)

theorem distinctIdle (S : Stage) :
    lr S ≠ idle S ∧ rl S ≠ idle S := by
  constructor <;> intro h <;> cases h

theorem idleChoice (S : Stage) :
    ∃ t : Edge S S.l S.l, t ≠ idle S ∧ record S t = record S (idle S) ∧
      lr S ≠ t ∧ rl S ≠ t := by
  refine ⟨.symm (idle S),?_,?_,?_,?_⟩
  · intro h; cases h
  · simp [idle,record,coreWord]
  · intro h; cases h
  · intro h; cases h

theorem forced {X : Type u} [DecidableEq X] (x y z : X) (S : Stage) :
    ∃! t, observe x y z (record S (jump S)) y = t := by
  rw [exchangeValue]
  exact ⟨z,Equiv.swap_apply_left _ _,fun t h => h.symm.trans (Equiv.swap_apply_left _ _)⟩

theorem intrinsic (S : Stage) :
    let T := liftStage S
    ∃ rho : Word →* Equiv.Perm T.carrier,
      rho (record T (jump T)) T.r = idle S ∧
      (∀ t, t ≠ T.r → t ≠ idle S → rho (record T (jump T)) t = t) ∧
      rho (record T (lr T)) T.l ≠ rho (record T (rl T)) T.l := by
  classical
  intro T
  refine ⟨observe (lr S) (rl S) (idle S),?_,?_,?_⟩
  · rw [exchangeValue]; exact Equiv.swap_apply_left _ _
  · intro t a b
    rw [exchangeValue]
    exact Equiv.swap_apply_of_ne_of_ne a b
  · exact pointGap _ _ _ (rawDistinct S) (distinctIdle S).1 (distinctIdle S).2 T

theorem uniqueFromJump {X : Type u} [DecidableEq X] (x y z w : X) (S : Stage)
    (h : observe x y z (record S (jump S)) = observe x y w (record S (jump S))) :
    z = w := by
  rw [exchangeValue,exchangeValue] at h
  have e := congrArg (fun r : Equiv.Perm X => r y) h
  change Equiv.swap y z y = Equiv.swap y w y at e
  simpa only [Equiv.swap_apply_left] using e

section
variable {D : Type a} [Category.{b} D] {A Z Y : D}

theorem kernelTest (p : A ⟶ Z) (i : Z ⟶ A) (e : i ≫ p = 𝟙 Z)
    [HasPullback p p] (t : A ⟶ Y) :
    pullback.fst p p ≫ t = pullback.snd p p ≫ t ↔ (p ≫ i) ≫ t = t := by
  constructor
  · intro h
    have eq : (p ≫ i) ≫ p = 𝟙 A ≫ p := by rw [Category.assoc,e,Category.comp_id,Category.id_comp]
    have k := congrArg (fun u : pullback p p ⟶ Y => pullback.lift (p ≫ i) (𝟙 A) eq ≫ u) h
    simpa only [pullback.lift_fst_assoc,pullback.lift_snd_assoc,Category.id_comp] using k
  · intro h
    calc
      pullback.fst p p ≫ t = pullback.fst p p ≫ p ≫ i ≫ t := by rw [← Category.assoc p,h]
      _ = pullback.snd p p ≫ p ≫ i ≫ t := by rw [← Category.assoc,pullback.condition,Category.assoc]
      _ = pullback.snd p p ≫ t := by rw [← Category.assoc p,h]

theorem kernelDescent (p : A ⟶ Z) (i : Z ⟶ A) (e : i ≫ p = 𝟙 Z)
    [HasPullback p p] (t : A ⟶ Y)
    (h : pullback.fst p p ≫ t = pullback.snd p p ≫ t) :
    ∃! u : Z ⟶ Y, p ≫ u = t := by
  refine ⟨i ≫ t,?_,?_⟩
  · change p ≫ i ≫ t = t
    rw [← Category.assoc]; exact (kernelTest p i e t).mp h
  · intro m hm
    rw [← hm,← Category.assoc,e,Category.id_comp]
end

variable {K : Type u} [Category.{u} K] (J : GrothendieckTopology K)
  {B : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u}}
  {x : K} {ι : Type v} {U : ι → K}
  (f : ∀ i, U i ⟶ x)

structure Compatible (z y : B.DescentData f) where
  localMap : ∀ i, z.obj i ⟶ y.obj i
  agree : ∀ ⦃Y : K⦄ (q : Y ⟶ x) ⦃i j : ι⦄ (a : Y ⟶ U i) (b : Y ⟶ U j)
    (ha : a ≫ f i = q) (hb : b ≫ f j = q),
    (B.map a.op.toLoc).toFunctor.map (localMap i) ≫ y.hom q a b =
      z.hom q a b ≫ (B.map b.op.toLoc).toFunctor.map (localMap j)

theorem retractFromCover (z y : B.DescentData f)
    (p : Compatible f y z) (i : Compatible f z y)
    (h : ∀ j, i.localMap j ≫ p.localMap j = 𝟙 _) :
    ∃ a : y ⟶ z, ∃ b : z ⟶ y, b ≫ a = 𝟙 z := by
  refine ⟨⟨p.localMap,p.agree⟩,⟨i.localMap,i.agree⟩,?_⟩
  apply Pseudofunctor.DescentData.hom_ext
  intro j
  exact h j

theorem site (h : Sieve.ofArrows _ f ∈ J x) [B.IsPrestack J]
    [HasLimitsOfShape WalkingParallelPair (B.obj ⟨op x⟩)]
    (g : ∀ z : B.DescentData f, ∃ A : B.obj ⟨op x⟩,
      ∃ p : Compatible f ((B.toDescentData f).obj A) z,
      ∃ i : Compatible f z ((B.toDescentData f).obj A),
      ∀ j, i.localMap j ≫ p.localMap j = 𝟙 _) :
    (B.toDescentData f).IsEquivalence := by
  apply prestackRetracts J f h
  intro z
  obtain ⟨A,p,i,k⟩ := g z
  exact ⟨A,retractFromCover f z _ p i k⟩
end

#print axioms distinctIdle
#print axioms idleChoice
#print axioms forced
#print axioms intrinsic
#print axioms uniqueFromJump
#print axioms kernelTest
#print axioms kernelDescent
#print axioms retractFromCover
#print axioms site
end R85DF
open Lean in
run_cmd do
  let env ← getEnv
  let mut seen : Std.HashSet Name := {}
  let mut todo : Array Name := #[``R85DF.distinctIdle, ``R85DF.idleChoice, ``R85DF.forced, ``R85DF.intrinsic, ``R85DF.uniqueFromJump, ``R85DF.kernelTest, ``R85DF.kernelDescent, ``R85DF.retractFromCover, ``R85DF.site]
  let mut hits : Array String := #[]
  let mut rows : Array String := #[]
  while !todo.isEmpty do
    let n := todo.back!
    todo := todo.pop
    if seen.contains n then continue
    seen := seen.insert n
    let some ci := env.find? n | throwError "missing constant {n}"
    let m := match env.getModuleIdxFor? n with
      | some idx => env.header.moduleNames[idx.toNat]!.toString
      | none => "local"
    let label := m ++ " " ++ n.toString
    rows := rows.push label
    if label.contains "GrayGrade" || label.contains "GradedThreeCell" ||
        m.contains "DependentOriginationGray" || label.contains "sorryAx" then
      hits := hits.push label
    todo := todo ++ ci.type.getUsedConstants
    if let some v := ci.value? (allowOpaque := true) then
      todo := todo ++ v.getUsedConstants
    match ci with
    | .inductInfo i => todo := todo ++ i.ctors.toArray
    | _ => pure ()
  Lean.Elab.Command.liftIO do
    IO.FS.writeFile "../da-names.txt" (String.intercalate "\n" rows.toList)
    IO.println s!"CX_DECLS {seen.size} HITS {hits.size}"
    for h in hits.take 20 do IO.println h
  unless hits.isEmpty do throwError "declaration dependency found"