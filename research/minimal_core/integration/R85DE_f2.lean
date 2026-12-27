import DDFive
open CategoryTheory CategoryTheory.Limits Opposite Kuu.F112.Physical R85DA R85DC R85DD
namespace R85DE
noncomputable section
set_option maxHeartbeats 4000000
universe u v a b c d
def action (S : Stage) [DecidableEq S.carrier] : Word →* Equiv.Perm (Option S.carrier) :=
  observe (some S.l) (some S.r) none

theorem incidence (S : Stage) [DecidableEq S.carrier] (t : Option S.carrier) :
    (action S (record S (atomLoop S S.l)) t ≠ t ↔ t = some S.l ∨ t = some S.r) ∧
    (action S (record S (jump S)) t ≠ t ↔ t = some S.r ∨ t = none) := by
  have h : S.l ≠ S.r := fun e => S.gap (congrArg S.hist e)
  unfold action
  rw [atomValue,exchangeValue]
  by_cases p : t = some S.l
  · subst t; simp [Equiv.swap_apply_def,h,Ne.symm h]
  by_cases q : t = some S.r
  · subst t; simp [h,Ne.symm h]
  by_cases r : t = none
  · subst t; simp [Equiv.swap_apply_of_ne_of_ne p q]
  simp [Equiv.swap_apply_def,p,q,r]

theorem visible (S : Stage) [DecidableEq S.carrier] :
    action S (record S (lr S)) (some S.l) ≠ action S (record S (rl S)) (some S.l) := by
  have h : S.l ≠ S.r := fun e => S.gap (congrArg S.hist e)
  exact pointGap (some S.l) (some S.r) none (by simpa using h) (by simp) (by simp) S

universe uD vD uE vE

variable {D : Type uD} [Category.{vD} D]
variable {E : Type uE} [Category.{vE} E]




variable {p : Polygon} {a b : D} {x y : E}
variable {n₁ n₂ n₃ n₄ n₅ m₁ m₂ m₃ m₄ m₅ : Nat}
variable {p₀ p₁ p₂ p₃ p₄ p₅ : KuuNativeBlocks a b}
variable {q₀ q₁ q₂ q₃ q₄ q₅ : KuuNativeBlocks x y}
variable
  (t1 : KuuNativeF45Tree p n₁ m₁ p₀ q₀ p₁ q₁)
  (t2 : KuuNativeF45Tree p n₂ m₂ p₁ q₁ p₂ q₂)
  (t3 : KuuNativeF45Tree p n₃ m₃ p₂ q₂ p₃ q₃)
  (t4 : KuuNativeF45Tree p n₄ m₄ p₃ q₃ p₄ q₄)
  (t5 : KuuNativeF45Tree p n₅ m₅ p₄ q₄ p₅ q₅)



theorem physical (n : Nat) :
    let S := tower (start t1 t2 t3 t4 t5) n
    ∃ rho : Word →* Equiv.Perm (Option S.carrier),
      (∀ t, (rho (record S (atomLoop S S.l)) t ≠ t ↔ t = some S.l ∨ t = some S.r) ∧
        (rho (record S (jump S)) t ≠ t ↔ t = some S.r ∨ t = none)) ∧
      rho (record S (lr S)) (some S.l) ≠ rho (record S (rl S)) (some S.l) := by
  classical
  intro S
  exact ⟨action S,incidence S,visible S⟩

section
variable {C : Type a} {Y : Type b} [Category.{c} C] [Category.{d} Y]

theorem splitPresentation (F : C ⥤ Y)
    (h : ∀ Z : Y, ∃ A : C, ∃ p : F.obj A ⟶ Z, ∃ i : Z ⟶ F.obj A, i ≫ p = 𝟙 Z) :
    Presentation F := by
  intro Z
  obtain ⟨A,p,i,e⟩ := h Z
  have eq : (p ≫ i) ≫ p = 𝟙 _ ≫ p := by rw [Category.assoc,e,Category.comp_id,Category.id_comp]
  refine ⟨A,_,_,p ≫ i,𝟙 _,p,eq,⟨?_⟩,p,p ≫ i,?_,?_⟩
  · refine Cofork.IsColimit.mk _ (fun s => i ≫ s.π) ?_ ?_
    · intro s
      change p ≫ i ≫ s.π = s.π
      rw [← Category.assoc,s.condition,Category.id_comp]
    · intro s m hm
      change p ≫ m = s.π at hm
      change m = i ≫ s.π
      rw [← hm,← Category.assoc,e,Category.id_comp]
  · rw [← Category.assoc,eq,Category.id_comp,Category.id_comp]
  · rw [eq,Category.id_comp]
end

variable {K : Type u} [Category.{u} K] (J : GrothendieckTopology K)
  {B : Pseudofunctor (LocallyDiscrete Kᵒᵖ) Cat.{u,u}}
  {x : K} {ι : Type v} {U : ι → K}
  (f : ∀ i, U i ⟶ x)


theorem actualStack (h : Sieve.ofArrows _ f ∈ J x) (k : B.IsStack J) :
    Presentation (B.toDescentData f) := by
  apply splitPresentation
  intro z
  obtain ⟨a,p,_⟩ := R85CX.effectiveFibre J f h k z
  exact ⟨a,p.hom,p.inv,p.inv_hom_id⟩

theorem prestackRetracts (h : Sieve.ofArrows _ f ∈ J x) [B.IsPrestack J]
    [HasLimitsOfShape WalkingParallelPair (B.obj ⟨op x⟩)]
    (r : ∀ z : B.DescentData f, ∃ A : B.obj ⟨op x⟩, ∃ p : (B.toDescentData f).obj A ⟶ z,
      ∃ i : z ⟶ (B.toDescentData f).obj A, i ≫ p = 𝟙 z) :
    (B.toDescentData f).IsEquivalence := by
  let ff := B.fullyFaithfulToDescentData f h
  letI := ff.full
  letI := ff.faithful
  exact R85DD.descent _ (splitPresentation _ r)
end

#print axioms incidence
#print axioms visible
#print axioms physical
#print axioms splitPresentation
#print axioms actualStack
#print axioms prestackRetracts
end R85DE
open Lean in
run_cmd do
  let env ← getEnv
  let mut seen : Std.HashSet Name := {}
  let mut todo : Array Name := #[``R85DE.incidence, ``R85DE.visible, ``R85DE.physical, ``R85DE.splitPresentation, ``R85DE.actualStack, ``R85DE.prestackRetracts]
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