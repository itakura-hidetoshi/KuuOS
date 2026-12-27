import DBJoint
import Mathlib.CategoryTheory.Limits.Shapes.Equalizers
open CategoryTheory CategoryTheory.Limits Kuu.F112.Physical R85DA
namespace R85DC
noncomputable section
universe u v a b c d
variable {X : Type u} [DecidableEq X]

theorem fromMotion (f : Equiv.Perm X) (x y : X) (go : f x = y)
    (inv : ∀ z, f (f z) = z) (still : ∀ z, z ≠ x → z ≠ y → f z = z) :
    f = Equiv.swap x y := by
  ext z
  by_cases p : z = x
  · subst z; rw [go,Equiv.swap_apply_left]
  by_cases q : z = y
  · subst z
    have h := inv x
    rw [go] at h
    rw [h,Equiv.swap_apply_right]
  rw [still z p q,Equiv.swap_apply_of_ne_of_ne p q]

def observe (x y z : X) : Word →* Equiv.Perm X :=
  FreeGroup.lift (fun i : Fin 2 => if i = 0 then Equiv.swap x y else Equiv.swap y z)

theorem atomValue (x y z : X) (S : Stage.{v}) :
    observe x y z (record S (atomLoop S S.l)) = Equiv.swap x y := by
  simp [atomLoop,record,coreWord,nativeK5FourteenExchangeLetter,observe]

theorem exchangeValue (x y z : X) (S : Stage.{v}) :
    observe x y z (record S (jump S)) = Equiv.swap y z := by
  simp [jump,record,nativeK5FourteenInverseFrame,observe]

theorem pointGap (x y z : X) (xy : x ≠ y) (xz : x ≠ z) (yz : y ≠ z) (S : Stage.{v}) :
    observe x y z (record S (lr S)) x ≠ observe x y z (record S (rl S)) x := by
  have ha : observe x y z (record S (atomLoop S S.r)) = Equiv.swap x y := by
    simp [atomLoop,record,coreWord,nativeK5FourteenExchangeLetter,observe]
  have h : observe x y z (record S (around S)) =
      Equiv.swap y z * Equiv.swap x y * (Equiv.swap y z)⁻¹ := by
    change observe x y z (record S (jump S) * record S (atomLoop S S.r) *
      (record S (jump S))⁻¹) = _
    rw [map_mul,map_mul,map_inv,ha,exchangeValue]
  change observe x y z (record S (atomLoop S S.l) * record S (around S)) x ≠
    observe x y z (record S (around S) * record S (atomLoop S S.l)) x
  rw [map_mul,map_mul,h,atomValue]
  simp [Equiv.Perm.mul_apply,Equiv.swap_apply_def,xy,xz,yz,Ne.symm xy,Ne.symm xz,Ne.symm yz]

variable {C : Type a} {D : Type b} [Category.{c} C] [Category.{d} D]

theorem glueSection {U V Z Y : D} (a b : U ⟶ V) (q : V ⟶ Z) [Epi q]
    (desc : ∀ t : V ⟶ Y, a ≫ t = b ≫ t → ∃ s : Z ⟶ Y, q ≫ s = t)
    (p : Y ⟶ Z) (t : V ⟶ Y) (compat : a ≫ t = b ≫ t) (localEq : t ≫ p = q) :
    ∃ s : Z ⟶ Y, s ≫ p = 𝟙 Z := by
  obtain ⟨s,k⟩ := desc t compat
  exact ⟨s,(cancel_epi q).mp (by rw [← Category.assoc,k,localEq,Category.comp_id])⟩

def LocallyCovered (F : C ⥤ D) := ∀ Z : D, ∃ A : C, ∃ U V : D, ∃ a b : U ⟶ V,
  ∃ q : V ⟶ Z, Epi q ∧
    (∀ t : V ⟶ F.obj A, a ≫ t = b ≫ t → ∃ s : Z ⟶ F.obj A, q ≫ s = t) ∧
    ∃ p : F.obj A ⟶ Z, ∃ t : V ⟶ F.obj A, a ≫ t = b ≫ t ∧ t ≫ p = q

theorem deriveCover (F : C ⥤ D) (h : LocallyCovered F) : R85DB.cover F := by
  intro Z
  obtain ⟨A,U,V,a,b,q,eq,desc,p,t,k,l⟩ := h Z
  letI := eq
  obtain ⟨s,m⟩ := glueSection a b q desc p t k l
  have ep : Epi p := by
    constructor
    intro T f g e
    calc
      f = (s ≫ p) ≫ f := by rw [m,Category.id_comp]
      _ = (s ≫ p) ≫ g := by rw [Category.assoc,e,Category.assoc]
      _ = g := by rw [m,Category.id_comp]
  exact ⟨A,p,ep,s,by rw [Category.assoc,m,Category.comp_id]⟩

theorem deriveImage {A : C} (e : A ⟶ A) (h : e ≫ e = e) [HasEqualizer e (𝟙 A)] :
    ∃ B : C, ∃ p : A ⟶ B, ∃ i : B ⟶ A, Epi p ∧ Mono i ∧ p ≫ i = e := by
  obtain ⟨B,p,i,k,l⟩ := splitAtEqualizer e h
  refine ⟨B,p,i,?_,?_,k⟩
  · constructor
    intro T f g v
    have t := congrArg (fun r : A ⟶ T => i ≫ r) v
    simpa only [← Category.assoc,l,Category.id_comp] using t
  · constructor
    intro T f g v
    have t := congrArg (fun r : T ⟶ A => r ≫ p) v
    simpa only [Category.assoc,l,Category.comp_id] using t

theorem localEquivalence (F : C ⥤ D) [F.Full] [F.Faithful] (h : LocallyCovered F)
    (eq : ∀ (A : C) (e : A ⟶ A), e ≫ e = e → HasEqualizer e (𝟙 A)) :
    F.IsEquivalence := by
  apply R85DB.byImages F (deriveCover F h)
  intro A e k
  letI := eq A e k
  exact deriveImage e k
end

#print axioms fromMotion
#print axioms atomValue
#print axioms exchangeValue
#print axioms pointGap
#print axioms glueSection
#print axioms deriveCover
#print axioms deriveImage
#print axioms localEquivalence
end R85DC
open Lean in
run_cmd do
  let env ← getEnv
  let mut seen : Std.HashSet Name := {}
  let mut todo : Array Name := #[``R85DC.fromMotion, ``R85DC.atomValue, ``R85DC.exchangeValue, ``R85DC.pointGap, ``R85DC.glueSection, ``R85DC.deriveCover, ``R85DC.deriveImage, ``R85DC.localEquivalence]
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