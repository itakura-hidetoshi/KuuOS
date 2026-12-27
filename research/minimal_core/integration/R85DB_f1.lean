import DAHistory
import DADescent
open CategoryTheory Kuu.F112.Physical R85DA
namespace R85DB
noncomputable section
universe u v a b c d
variable (S : Stage.{u})

theorem uniqueCore (f : ∀ {x y}, Core S x y → Word)
    (unit : ∀ x, f (.refl x) = 1)
    (atom : ∀ {x y : S.carrier} (h : S.hist x = S.hist y) (k : S.charge x = S.charge y),
      f (.atom h k) = nativeK5FourteenExchangeLetter)
    (inv : ∀ {x y} (p : Core S x y), f (.symm p) = (f p)⁻¹)
    (mul : ∀ {x y z} (p : Core S x y) (q : Core S y z), f (.trans p q) = f p * f q)
    {x y} (p : Core S x y) : f p = coreWord S p := by
  induction p with
  | refl x => exact unit x
  | atom h k => exact atom h k
  | symm p ih => rw [inv,ih]; rfl
  | trans p q i j => rw [mul,i,j]; rfl

theorem uniqueEdge (f : ∀ {x y}, Edge S x y → Word)
    (base : ∀ {x y} (p : Core S x y), f (.core p) = coreWord S p)
    (jumpRule : ∀ h, f (.squareExchange h) = nativeK5FourteenInverseFrame)
    (inv : ∀ {x y} (p : Edge S x y), f (.symm p) = (f p)⁻¹)
    (mul : ∀ {x y z} (p : Edge S x y) (q : Edge S y z), f (.trans p q) = f p * f q)
    {x y} (p : Edge S x y) : f p = record S p := by
  induction p with
  | core p => exact base p
  | squareExchange h => exact jumpRule h
  | symm p ih => rw [inv,ih]; rfl
  | trans p q i j => rw [mul,i,j]; rfl

theorem reassociate {w x y z} (p : Edge S w x) (q : Edge S x y) (r : Edge S y z) :
    record S (.trans (.trans p q) r) = record S (.trans p (.trans q r)) := by
  simp only [record,mul_assoc]

theorem orderCriterion (f : ∀ {x y}, Edge S x y → Word)
    (mul : ∀ {x y z} (p : Edge S x y) (q : Edge S y z), f (.trans p q) = f p * f q) :
    f (lr S) ≠ f (rl S) ↔ ¬ Commute (f (atomLoop S S.l)) (f (around S)) := by
  unfold lr rl
  rw [mul,mul]
  rfl

variable {C : Type a} {D : Type b} [Category.{c} C] [Category.{d} D]

theorem imageSplit {A B : C} (p : A ⟶ B) (i : B ⟶ A) [Epi p] [Mono i]
    (h : (p ≫ i) ≫ (p ≫ i) = p ≫ i) : i ≫ p = 𝟙 B := by
  apply (cancel_epi p).mp
  apply (cancel_mono i).mp
  simpa only [Category.assoc,Category.id_comp,Category.comp_id] using h

def cover (F : C ⥤ D) := ∀ z : D, ∃ x : C, ∃ p : F.obj x ⟶ z,
  Epi p ∧ ∃ s : z ⟶ F.obj x, (p ≫ s) ≫ p = p

theorem imageTests (F : C ⥤ D) (h : cover F) : tests F.obj := by
  intro x y f g eq
  obtain ⟨a,p,hp,_⟩ := h x
  letI := hp
  exact (cancel_epi p).mp (eq a p)

theorem byImages (F : C ⥤ D) [F.Full] [F.Faithful] (h : cover F)
    (im : ∀ (x : C) (e : x ⟶ x), e ≫ e = e →
      ∃ y : C, ∃ p : x ⟶ y, ∃ i : y ⟶ x, Epi p ∧ Mono i ∧ p ≫ i = e) :
    F.IsEquivalence := by
  have sectionExists : ∀ z : D, ∃ x : C, ∃ s : z ⟶ F.obj x, ∃ p : F.obj x ⟶ z,
      s ≫ p = 𝟙 z := by
    intro z
    obtain ⟨x,p,hp,s,k⟩ := h z
    letI := hp
    exact ⟨x,s,p,(cancel_epi p).mp (by rw [← Category.assoc,k,Category.comp_id])⟩
  refine (R85CZ.fromRetractions F (fun x : C => x) sectionExists ?_).1
  intro x e he
  obtain ⟨y,p,i,hp,hi,k⟩ := im x e he
  letI := hp
  letI := hi
  exact ⟨y,p,i,k,imageSplit p i (by rw [k]; exact he)⟩
end

#print axioms uniqueCore
#print axioms uniqueEdge
#print axioms reassociate
#print axioms orderCriterion
#print axioms imageSplit
#print axioms imageTests
#print axioms byImages
end R85DB
open Lean in
run_cmd do
  let env ← getEnv
  let mut seen : Std.HashSet Name := {}
  let mut todo : Array Name := #[``R85DB.uniqueCore, ``R85DB.uniqueEdge, ``R85DB.reassociate, ``R85DB.orderCriterion, ``R85DB.imageSplit, ``R85DB.imageTests, ``R85DB.byImages]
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