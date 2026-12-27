import DEPhysical
open CategoryTheory CategoryTheory.Limits Opposite R85DE
namespace R85DG
noncomputable section
set_option maxHeartbeats 6000000
set_option backward.isDefEq.respectTransparency false
universe u v
variable {K : Type u} [Category.{u} K] (B : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u})
  {x : K} {ι : Type v} {U : ι → K} (f : ∀ i, U i ⟶ x)

abbrev one (x : K) : ∀ _ : Unit, x ⟶ x := fun _ => 𝟙 x

theorem onIdentity (D : B.DescentData (one x)) :
    ∃ A, Nonempty ((B.toDescentData (one x)).obj A ≅ D) := by
  refine ⟨D.obj (),⟨Pseudofunctor.DescentData.isoMk
    (fun _ => (Cat.Hom.toNatIso (B.mapId ⟨op x⟩)).app (D.obj ())) ?_⟩⟩
  · intro Y q i j a b ha hb
    change a ≫ 𝟙 x = q at ha
    change b ≫ 𝟙 x = q at hb
    rw [Category.comp_id] at ha hb
    subst a
    subst b
    rw [D.hom_self q (i := i) q ha]
    simp [Pseudofunctor.toDescentData,Pseudofunctor.DescentData.ofObj,one]

theorem sameSieve (i : ι) (s : x ⟶ U i) (h : s ≫ f i = 𝟙 x) :
    Sieve.ofArrows (fun _ : Unit => x) (one x) = Sieve.ofArrows U f := by
  apply le_antisymm
  · intro Y g _
    exact ⟨U i,g ≫ s,f i,⟨i⟩,by simp [h]⟩
  · intro Y g _
    exact ⟨x,g,𝟙 x,⟨()⟩,by simp⟩

theorem generateGlobal (i : ι) (s : x ⟶ U i) (h : s ≫ f i = 𝟙 x)
    (D : B.DescentData f) : ∃ A, Nonempty ((B.toDescentData f).obj A ≅ D) := by
  obtain ⟨e,⟨t⟩⟩ := Pseudofunctor.DescentData.exists_equivalence_of_sieve_eq
    B (one x) f (sameSieve f i s h)
  obtain ⟨A,⟨k⟩⟩ := onIdentity B (e.inverse.obj D)
  exact ⟨A,⟨(t.app A).symm ≪≫ e.functor.mapIso k ≪≫ e.counitIso.app D⟩⟩

theorem generatedPresentation (i : ι) (s : x ⟶ U i) (h : s ≫ f i = 𝟙 x) :
    R85DD.Presentation (B.toDescentData f) := by
  apply splitPresentation
  intro D
  obtain ⟨A,⟨t⟩⟩ := generateGlobal B f i s h D
  exact ⟨A,t.hom,t.inv,t.inv_hom_id⟩
end

#print axioms onIdentity
#print axioms sameSieve
#print axioms generateGlobal
#print axioms generatedPresentation
end R85DG
open Lean in
run_cmd do
  let env ← getEnv
  let mut seen : Std.HashSet Name := {}
  let mut todo : Array Name := #[``R85DG.onIdentity, ``R85DG.sameSieve, ``R85DG.generateGlobal, ``R85DG.generatedPresentation]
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