import CZDescent
import Mathlib.CategoryTheory.Limits.Shapes.Equalizers
open CategoryTheory CategoryTheory.Limits Opposite
namespace R85DA
noncomputable section
universe u v a b c d
variable {C : Type a} {D : Type b} [Category.{c} C] [Category.{d} D]

theorem splitAtEqualizer {A : C} (e : A ⟶ A) (idem : e ≫ e = e)
    [HasEqualizer e (𝟙 A)] :
    ∃ B : C, ∃ p : A ⟶ B, ∃ q : B ⟶ A, p ≫ q = e ∧ q ≫ p = 𝟙 B := by
  let q := equalizer.ι e (𝟙 A)
  have h : e ≫ e = e ≫ 𝟙 A := by rw [idem,Category.comp_id]
  let p := equalizer.lift e h
  have k : p ≫ q = e := equalizer.lift_ι _ _
  refine ⟨_,p,q,k,?_⟩
  apply (cancel_mono (equalizer.ι e (𝟙 A))).mp
  change (q ≫ p) ≫ q = 𝟙 _ ≫ q
  rw [Category.assoc,k,Category.id_comp]
  exact (equalizer.condition e (𝟙 A)).trans (Category.comp_id q)

def tests {J : Type v} (P : J → D) :=
  ∀ (x y : D) (f g : x ⟶ y), (∀ j (t : P j ⟶ x), t ≫ f = t ≫ g) → f = g

theorem observedRetract {J : Type v} (P : J → D) (joint : tests P)
    {x y : D} (i : x ⟶ y) (r : y ⟶ x) :
    (∀ j (t : P j ⟶ x), (t ≫ i) ≫ r = t) ↔ i ≫ r = 𝟙 x := by
  constructor
  · intro h
    apply joint
    intro j t
    rw [← Category.assoc,h j t,Category.comp_id]
  · intro h j t
    rw [Category.assoc,h,Category.comp_id]

theorem generated (F : C ⥤ D) [F.Full] [F.Faithful]
    {I J : Type v} (G : I → C) (P : J → D) (joint : tests P)
    (seen : ∀ z : D, ∃ k, ∃ i : z ⟶ F.obj (G k), ∃ r : F.obj (G k) ⟶ z,
      ∀ j (t : P j ⟶ z), (t ≫ i) ≫ r = t)
    (eq : ∀ k (e : G k ⟶ G k), e ≫ e = e → HasEqualizer e (𝟙 (G k))) :
    F.IsEquivalence := by
  have cover : ∀ z : D, ∃ k, ∃ i : z ⟶ F.obj (G k), ∃ r : F.obj (G k) ⟶ z,
      i ≫ r = 𝟙 z := by
    intro z
    obtain ⟨k,i,r,h⟩ := seen z
    exact ⟨k,i,r,(observedRetract P joint i r).mp h⟩
  refine (R85CZ.fromRetractions F G cover ?_).1
  intro k e h
  letI := eq k e h
  exact splitAtEqualizer e h

variable {K : Type u} [Category.{u} K]
  {B : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u}}
  {x : K} {ι : Type v} {U : ι → K} (f : ∀ i, U i ⟶ x)
theorem siteGenerated [(B.toDescentData f).Full] [(B.toDescentData f).Faithful]
    {I J : Type v} (G : I → B.obj ⟨op x⟩) (P : J → B.DescentData f)
    (joint : tests P)
    (seen : ∀ z : B.DescentData f, ∃ k, ∃ i : z ⟶ (B.toDescentData f).obj (G k),
      ∃ r : (B.toDescentData f).obj (G k) ⟶ z,
      ∀ j (t : P j ⟶ z), (t ≫ i) ≫ r = t)
    (eq : ∀ k (e : G k ⟶ G k), e ≫ e = e → HasEqualizer e (𝟙 (G k))) :
    (B.toDescentData f).IsEquivalence :=
  generated (B.toDescentData f) G P joint seen eq
end

#print axioms splitAtEqualizer
#print axioms observedRetract
#print axioms generated
#print axioms siteGenerated
end R85DA
open Lean in
run_cmd do
  let env ← getEnv
  let mut seen : Std.HashSet Name := {}
  let mut todo : Array Name := #[``R85DA.splitAtEqualizer, ``R85DA.observedRetract, ``R85DA.generated, ``R85DA.siteGenerated]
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