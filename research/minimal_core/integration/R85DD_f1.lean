import DCMotion
import Mathlib.CategoryTheory.Limits.Shapes.FiniteLimits

open CategoryTheory CategoryTheory.Limits R85DA R85DC
namespace R85DD
noncomputable section
universe u v a b c d
variable {X : Type u} [DecidableEq X]

theorem boundary (f : Equiv.Perm X) (x y : X) (go : f x = y)
    (inc : ∀ z, f z ≠ z → z = x ∨ z = y) :
    f = Equiv.swap x y ∧ ∀ z, f (f z) = z := by
  have still : ∀ z, z ≠ x → z ≠ y → f z = z := by
    intro z p q
    by_contra h
    exact (inc z h).elim p q
  have back : f y = x := by
    by_contra h
    have k : f y ≠ y := fun e => h (e.trans (f.injective (e.trans go.symm)))
    exact k (f.injective (still (f y) h k))
  have inv : ∀ z, f (f z) = z := by
    intro z
    by_cases e : f z = z
    · rw [e,e]
    rcases inc z e with rfl|rfl
    · rw [go,back]
    · rw [back,go]
  exact ⟨fromMotion f x y go inv still,inv⟩

theorem stageSupport (S : Stage.{v}) [DecidableEq S.carrier] (z t : S.carrier) :
    observe S.l S.r z (record S (atomLoop S S.l)) t ≠ t ↔ t = S.l ∨ t = S.r := by
  have h : S.l ≠ S.r := fun e => S.gap (congrArg S.hist e)
  rw [atomValue]
  by_cases p : t = S.l
  · subst t; simp [Ne.symm h]
  by_cases q : t = S.r
  · subst t; simp [h]
  simp [Equiv.swap_apply_of_ne_of_ne p q,p,q]

variable {C : Type a} {D : Type b} [Category.{c} C] [Category.{d} D]
def Presentation (F : C ⥤ D) := ∀ Z : D, ∃ A : C, ∃ U V : D, ∃ a b : U ⟶ V,
  ∃ q : V ⟶ Z, ∃ h : a ≫ q = b ≫ q, Nonempty (IsColimit (Cofork.ofπ q h)) ∧
  ∃ p : F.obj A ⟶ Z, ∃ t : V ⟶ F.obj A, a ≫ t = b ≫ t ∧ t ≫ p = q

theorem covered (F : C ⥤ D) (pres : Presentation F) : LocallyCovered F := by
  intro Z
  obtain ⟨A,U,V,a,b,q,h,⟨L⟩,rest⟩ := pres Z
  refine ⟨A,U,V,a,b,q,?_,?_,rest⟩
  · constructor
    intro T f g e
    apply Cofork.IsColimit.hom_ext L
    exact e
  · intro t ht
    exact ⟨L.desc (Cofork.ofπ t ht), L.fac (Cofork.ofπ t ht) WalkingParallelPair.one⟩

theorem descent (F : C ⥤ D) [F.Full] [F.Faithful] [HasFiniteLimits C]
    (pres : Presentation F) : F.IsEquivalence :=
  localEquivalence F (covered F pres) (fun _ _ _ => inferInstance)
end

#print axioms boundary
#print axioms stageSupport
#print axioms covered
#print axioms descent
end R85DD
open Lean in
run_cmd do
  let env ← getEnv
  let mut seen : Std.HashSet Name := {}
  let mut todo : Array Name := #[``R85DD.boundary, ``R85DD.stageSupport, ``R85DD.covered, ``R85DD.descent]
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