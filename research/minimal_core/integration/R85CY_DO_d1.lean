import KUOS.Architecture.DependentOriginationEtaV117
open CategoryTheory Opposite
open KUOS.Architecture.DependentOriginationEtaV117 (descentEquiv)
open KUOS.Architecture.DependentOriginationEtaV115
namespace R85CX
noncomputable section
universe u v a b c d
variable {C : Type a} {D : Type b} [Category.{c} C] [Category.{d} D]

theorem comparisonUnique (E : C ≌ D) {x y : C} {z : D}
    (p : E.functor.obj x ≅ z) (q : E.functor.obj y ≅ z) :
    ∃! f : x ⟶ y, E.functor.map f ≫ q.hom = p.hom := by
  refine ⟨E.functor.preimage (p.hom ≫ q.inv),by simp,?_⟩
  intro g h
  apply E.functor.map_injective
  rw [E.functor.map_preimage,← h,Category.assoc,q.hom_inv_id,Category.comp_id]

theorem invertComparison (E : C ≌ D) {x y : C} {z : D}
    (p : E.functor.obj x ≅ z) (q : E.functor.obj y ≅ z)
    (f : x ⟶ y) (h : E.functor.map f ≫ q.hom = p.hom) : IsIso f := by
  obtain ⟨g,k,_⟩ := comparisonUnique E q p
  have cancel : ∀ {a b : C} (r : E.functor.obj a ≅ z) (s : E.functor.obj b ≅ z)
      (i : a ⟶ b) (j : b ⟶ a), E.functor.map i ≫ s.hom = r.hom →
      E.functor.map j ≫ r.hom = s.hom → i ≫ j = 𝟙 a := by
    intro a b r s i j u v
    apply E.functor.map_injective
    apply (cancel_mono r.hom).mp
    rw [E.functor.map_comp,Category.assoc,v,u,E.functor.map_id,Category.id_comp]
  exact ⟨⟨g,cancel p q f g h k,cancel q p g f k h⟩⟩

variable {K : Type u} [Category.{u} K] (J : GrothendieckTopology K)
  {B : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u}}
  {x : K} {ι : Type v} {U : ι → K}
  (f : ∀ i, U i ⟶ x)

theorem effectiveFibre (h : Sieve.ofArrows _ f ∈ J x) (k : B.IsStack J)
    (z : B.DescentData f) :
    ∃ a : B.obj ⟨op x⟩, ∃ p : (B.toDescentData f).obj a ≅ z,
      ∀ b (q : (B.toDescentData f).obj b ≅ z),
      ∃! g : a ⟶ b, IsIso g ∧ (B.toDescentData f).map g ≫ q.hom = p.hom := by
  let E := descentEquiv J f h k
  let a := E.inverse.obj z
  let p := E.counitIso.app z
  refine ⟨a,p,?_⟩
  intro b q
  obtain ⟨g,e,m⟩ := comparisonUnique E (x := a) (y := b) p q
  exact ⟨g,⟨invertComparison E p q g e,e⟩,fun w t => m w t.2⟩

theorem impossibleWithoutObjects :
    arrows point (testSystem false) ∧ ¬ effective point (testSystem false) :=
  ⟨allGlue false,failedObjects⟩

-- A different candidate functor may cover each descent object.
theorem variableComparison (F : C ⥤ D) [F.Full] [F.Faithful]
    {I : Type v} (T : I → D ⥤ C)
    (cover : ∀ z : D, ∃ i, Nonempty (F.obj ((T i).obj z) ≅ z)) :
    F.IsEquivalence ∧ ∀ (x y : C) (z : D) (p : F.obj x ≅ z) (q : F.obj y ≅ z),
      ∃! g : x ⟶ y, IsIso g ∧ F.map g ≫ q.hom = p.hom := by
  letI : F.EssSurj := ⟨by
    intro z
    obtain ⟨i,h⟩ := cover z
    exact ⟨(T i).obj z,h⟩⟩
  letI : F.IsEquivalence := {}
  refine ⟨inferInstance,?_⟩
  intro a b z p q
  obtain ⟨g,e,m⟩ := comparisonUnique F.asEquivalence (x := a) (y := b) p q
  exact ⟨g,⟨invertComparison F.asEquivalence p q g e,e⟩,fun w t => m w t.2⟩

theorem variableDescent [(B.toDescentData f).Full] [(B.toDescentData f).Faithful]
    {I : Type v} (T : I → B.DescentData f ⥤ B.obj ⟨op x⟩)
    (cover : ∀ z, ∃ i, Nonempty ((B.toDescentData f).obj ((T i).obj z) ≅ z)) :
    (B.toDescentData f).IsEquivalence :=
  (variableComparison (B.toDescentData f) T cover).1

#print axioms variableComparison
#print axioms variableDescent
end
end R85CX
open Lean in
run_cmd do
  let env ← getEnv
  let mut seen : Std.HashSet Name := {}
  let mut todo : Array Name := #[``R85CX.variableComparison, ``R85CX.variableDescent]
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
    IO.FS.writeFile "../cx-names.txt" (String.intercalate "\n" rows.toList)
    IO.println s!"CX_DECLS {seen.size} HITS {hits.size}"
    for h in hits.take 20 do IO.println h
  unless hits.isEmpty do throwError "declaration dependency found"