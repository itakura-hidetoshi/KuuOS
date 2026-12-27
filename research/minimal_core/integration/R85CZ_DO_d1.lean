import CYDescent
open CategoryTheory Opposite
namespace R85CZ
noncomputable section
universe u v a b c d
variable {C : Type a} {D : Type b} [Category.{c} C] [Category.{d} D]
  (F : C ⥤ D) [F.Full] [F.Faithful]
  {A : C} {Z : D} (i : Z ⟶ F.obj A) (r : F.obj A ⟶ Z)

theorem projector (h : i ≫ r = 𝟙 Z) :
    F.preimage (r ≫ i) ≫ F.preimage (r ≫ i) = F.preimage (r ≫ i) := by
  apply F.map_injective
  rw [F.map_comp,F.map_preimage,Category.assoc,← Category.assoc i,h,Category.id_comp]

theorem effectiveRetract (h : i ≫ r = 𝟙 Z) :
    (∃ B : C, Nonempty (F.obj B ≅ Z)) ↔
    ∃ B : C, ∃ p : A ⟶ B, ∃ q : B ⟶ A,
      p ≫ q = F.preimage (r ≫ i) ∧ q ≫ p = 𝟙 B := by
  constructor
  · rintro ⟨B,⟨e⟩⟩
    refine ⟨B,F.preimage (r ≫ e.inv),F.preimage (e.hom ≫ i),?_,?_⟩
    · apply F.map_injective
      simp
    · apply F.map_injective
      rw [F.map_comp,F.map_preimage,F.map_preimage,F.map_id,
          Category.assoc,← Category.assoc i,h,Category.id_comp,e.hom_inv_id]
  · rintro ⟨B,p,q,u,v⟩
    have e : F.map p ≫ F.map q = r ≫ i := by
      rw [← F.map_comp,u,F.map_preimage]
    have k : F.map q ≫ F.map p = 𝟙 (F.obj B) := by rw [← F.map_comp,v,F.map_id]
    refine ⟨B,⟨⟨F.map q ≫ r,i ≫ F.map p,?_,?_⟩⟩⟩
    · rw [Category.assoc,← Category.assoc r,← e,Category.assoc (F.map p),k,Category.comp_id,k]
    · rw [Category.assoc,← Category.assoc (F.map p),e,Category.assoc,h,Category.comp_id,h]

theorem fromRetractions {I : Type v} (G : I → C)
    (cover : ∀ z : D, ∃ j, ∃ a : z ⟶ F.obj (G j), ∃ b : F.obj (G j) ⟶ z, a ≫ b = 𝟙 z)
    (split : ∀ j (e : G j ⟶ G j), e ≫ e = e →
      ∃ B : C, ∃ p : G j ⟶ B, ∃ q : B ⟶ G j, p ≫ q = e ∧ q ≫ p = 𝟙 B) :
    F.IsEquivalence ∧ ∀ (x y : C) (z : D) (p : F.obj x ≅ z) (q : F.obj y ≅ z),
      ∃! g : x ⟶ y, IsIso g ∧ F.map g ≫ q.hom = p.hom := by
  apply R85CX.variableComparison F (fun B : C => (Functor.const D).obj B)
  intro z
  obtain ⟨j,a,b,h⟩ := cover z
  exact (effectiveRetract F a b h).mpr (split j _ (projector F a b h))

variable {K : Type u} [Category.{u} K]
  {B : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u}}
  {x : K} {ι : Type v} {U : ι → K} (f : ∀ i, U i ⟶ x)

theorem descentFromRetracts [(B.toDescentData f).Full] [(B.toDescentData f).Faithful]
    {I : Type v} (G : I → B.obj ⟨op x⟩)
    (cover : ∀ z : B.DescentData f, ∃ j, ∃ a : z ⟶ (B.toDescentData f).obj (G j),
      ∃ b : (B.toDescentData f).obj (G j) ⟶ z, a ≫ b = 𝟙 z)
    (split : ∀ j (e : G j ⟶ G j), e ≫ e = e →
      ∃ Y : B.obj ⟨op x⟩, ∃ p : G j ⟶ Y, ∃ q : Y ⟶ G j, p ≫ q = e ∧ q ≫ p = 𝟙 Y) :
    (B.toDescentData f).IsEquivalence :=
  (fromRetractions (B.toDescentData f) G cover split).1
end

#print axioms projector
#print axioms effectiveRetract
#print axioms fromRetractions
#print axioms descentFromRetracts
end R85CZ
open Lean in
run_cmd do
  let env ← getEnv
  let mut seen : Std.HashSet Name := {}
  let mut todo : Array Name := #[``R85CZ.projector, ``R85CZ.effectiveRetract, ``R85CZ.fromRetractions, ``R85CZ.descentFromRetracts]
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
    IO.FS.writeFile "../cz-names.txt" (String.intercalate "\n" rows.toList)
    IO.println s!"CX_DECLS {seen.size} HITS {hits.size}"
    for h in hits.take 20 do IO.println h
  unless hits.isEmpty do throwError "declaration dependency found"