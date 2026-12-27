import DEPhysical
import Mathlib.CategoryTheory.Limits.Preserves.Shapes.Equalizers
open CategoryTheory CategoryTheory.Limits Opposite R85DE
namespace R85DH
noncomputable section
set_option maxHeartbeats 6000000
set_option backward.isDefEq.respectTransparency false
universe u v a b c d
section
variable {C : Type a} {D : Type b} [Category.{c} C] [Category.{d} D]
  (F : C ⥤ D)

def Resolved (Z : D) : Prop :=
  ∃ (A T : C) (P : D) (r s : P ⟶ F.obj A) (q : F.obj A ⟶ Z)
    (h : r ≫ q = s ≫ q) (e : F.obj T ⟶ P), Epi e ∧ Nonempty (IsColimit (Cofork.ofπ q h))

theorem refineRelations {A P T Z : D} (r s : P ⟶ A) (q : A ⟶ Z)
    (h : r ≫ q = s ≫ q) (e : T ⟶ P) [Epi e]
    (l : IsColimit (Cofork.ofπ q h)) :
    ∃ w : (e ≫ r) ≫ q = (e ≫ s) ≫ q, Nonempty (IsColimit (Cofork.ofπ q w)) := by
  refine ⟨by rw [Category.assoc,Category.assoc,h],?_⟩
  have t (k : Cofork (e ≫ r) (e ≫ s)) : r ≫ k.π = s ≫ k.π := by
    apply (cancel_epi e).mp
    rw [← Category.assoc,← Category.assoc,k.condition]
  refine ⟨Cofork.IsColimit.mk _ (fun k => l.desc (Cofork.ofπ k.π (t k))) ?_ ?_⟩
  · intro k
    exact l.fac (Cofork.ofπ k.π (t k)) WalkingParallelPair.one
  · intro k m hm
    apply Cofork.IsColimit.hom_ext l
    exact hm.trans (l.fac (Cofork.ofπ k.π (t k)) WalkingParallelPair.one).symm

theorem liftRelations [F.Full] (Z : D) (h : Resolved F Z) :
    ∃ (A T : C) (a b : T ⟶ A) (q : F.obj A ⟶ Z)
      (w : F.map a ≫ q = F.map b ≫ q), Nonempty (IsColimit (Cofork.ofπ q w)) := by
  obtain ⟨A,T,P,r,s,q,k,e,he,⟨l⟩⟩ := h
  letI := he
  refine ⟨A,T,F.preimage (e ≫ r),F.preimage (e ≫ s),q,?_⟩
  rw [Functor.map_preimage,Functor.map_preimage]
  exact refineRelations r s q k e l

theorem fromRelations [F.Full] [HasColimitsOfShape WalkingParallelPair C]
    [PreservesColimitsOfShape WalkingParallelPair F] (Z : D) (h : Resolved F Z) :
    ∃ A, Nonempty (F.obj A ≅ Z) := by
  obtain ⟨A,T,a,b,q,w,⟨l⟩⟩ := liftRelations F Z h
  let k := isColimitOfHasCoequalizerOfPreservesColimit F a b
  exact ⟨coequalizer a b,⟨k.coconePointUniqueUpToIso l⟩⟩
end

variable {K : Type u} [Category.{u} K] (J : GrothendieckTopology K)
  {B : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u}}
  {x : K} {ι : Type v} {U : ι → K} (f : ∀ i, U i ⟶ x)
  [B.IsPrestack J] [HasColimitsOfShape WalkingParallelPair (B.obj ⟨op x⟩)]
  [PreservesColimitsOfShape WalkingParallelPair (B.toDescentData f)]
include J in
theorem arbitraryCover (h : Sieve.ofArrows _ f ∈ J x) (Z : B.DescentData f)
    (resolution : Resolved (B.toDescentData f) Z) :
    ∃ A, Nonempty ((B.toDescentData f).obj A ≅ Z) := by
  letI := (B.fullyFaithfulToDescentData f h).full
  exact fromRelations _ Z resolution

include J in
theorem effectiveCover (h : Sieve.ofArrows _ f ∈ J x)
    (resolution : ∀ Z, Resolved (B.toDescentData f) Z) :
    (B.toDescentData f).IsEquivalence := by
  let ff := B.fullyFaithfulToDescentData f h
  letI := ff.full
  letI := ff.faithful
  letI : (B.toDescentData f).EssSurj := ⟨fun Z => arbitraryCover J f h Z (resolution Z)⟩
  exact ⟨inferInstance,inferInstance,inferInstance⟩
end

#print axioms refineRelations
#print axioms liftRelations
#print axioms fromRelations
#print axioms arbitraryCover
#print axioms effectiveCover
end R85DH
open Lean in
run_cmd do
  let env ← getEnv
  let mut seen : Std.HashSet Name := {}
  let mut todo : Array Name := #[``R85DH.refineRelations, ``R85DH.liftRelations, ``R85DH.fromRelations, ``R85DH.arbitraryCover, ``R85DH.effectiveCover]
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