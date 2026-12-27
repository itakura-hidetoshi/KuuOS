import DEPhysical
open CategoryTheory CategoryTheory.Limits Opposite Kuu.F112.Physical R85DA R85DC R85DD R85DE
namespace R85DG
noncomputable section
set_option maxHeartbeats 6000000
universe u v
section
universe uD vD uE vE

variable {D : Type uD} [Category.{vD} D]
variable {E : Type uE} [Category.{vE} E]




def isBack
    {p : Polygon} {a b : D} {x y : E} {n n' m m' : Nat}
    {ma mb : KuuNativeBlocks a b} {pa pb : KuuNativeBlocks x y}
    {first : KuuNativeF45Tree p n m ma pa mb pb}
    {last : KuuNativeF45Tree p n' m' ma pa mb pb}
    {r s : KuuNativeF45Tree.DepthRotationRoute p first last}
    {f g : NativeF55StructuralComparison p r s}
    {alpha beta : NativeK5StructuralFourCell p f g}
    {w z : NativeK5StructuralFiveCell p alpha beta}
    {u v : NativeK5StructuralSixCell p w z}
    {h k : NativeK5StructuralSevenCell p u v}
    {e d : NativeK5StructuralEightCell p h k}
    {q t : NativeK5StructuralNineCell p e d}
    {P Q : NativeK5StructuralTenCell p q t}
    {H K : NativeK5StructuralElevenCell p P Q}
    {U V : NativeK5StructuralTwelveCell p H K}
    {T S : NativeK5StructuralThirteenCell p U V}
    (R : NativeK5StructuralFourteenCell p T S) :
    Bool :=
  match R with
  | .symm _ => true
  | _ => false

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




local notation "S₀" => start t1 t2 t3 t4 t5
local notation "L₀" => nativeK5PentagonatorFifteenLeftFirst t1 t2 t3 t4 t5
local notation "R₀" => nativeK5PentagonatorFifteenRightFirst t1 t2 t3 t4 t5
def returnPoint : (S₀).carrier := NativeK5StructuralFourteenCell.symm (.symm L₀)

theorem beforeLift :
    (S₀).l ≠ returnPoint t1 t2 t3 t4 t5 ∧ (S₀).r ≠ returnPoint t1 t2 t3 t4 t5 := by
  constructor
  · intro e
    have h : false = true := congrArg (fun r : (S₀).carrier => isBack r) e
    cases h
  · intro e
    have h : false = true := congrArg (fun r : (S₀).carrier => isBack r) e
    cases h

theorem sameWord :
    (S₀).hist (returnPoint t1 t2 t3 t4 t5) = (S₀).hist (S₀).l := by
  change ((L₀).historyWord⁻¹)⁻¹ = (L₀).historyWord
  exact inv_inv _

theorem originalAction :
    ∃ rho : Word →* Equiv.Perm (S₀).carrier,
      rho (record S₀ (jump S₀)) (S₀).r = returnPoint t1 t2 t3 t4 t5 ∧
      (∀ t, t ≠ (S₀).r → t ≠ returnPoint t1 t2 t3 t4 t5 →
        rho (record S₀ (jump S₀)) t = t) ∧
      rho (record S₀ (lr S₀)) (S₀).l ≠ rho (record S₀ (rl S₀)) (S₀).l := by
  classical
  obtain ⟨a,b⟩ := beforeLift t1 t2 t3 t4 t5
  refine ⟨observe (S₀).l (S₀).r (returnPoint t1 t2 t3 t4 t5),?_,?_,?_⟩
  · rw [exchangeValue]; exact Equiv.swap_apply_left _ _
  · intro t i j
    rw [exchangeValue]; exact Equiv.swap_apply_of_ne_of_ne i j
  · exact pointGap _ _ _ (fun e => (S₀).gap (congrArg (S₀).hist e)) a b S₀

def secondPoint : (S₀).carrier := NativeK5StructuralFourteenCell.symm (.symm R₀)

theorem canonicalReturn (t : (S₀).carrier)
    (back : t = returnPoint t1 t2 t3 t4 t5 ∨ t = secondPoint t1 t2 t3 t4 t5)
    (word : (S₀).hist t = (S₀).hist (S₀).l) :
    t = returnPoint t1 t2 t3 t4 t5 := by
  rcases back with r | r
  · exact r
  · rw [r] at word
    change ((R₀).historyWord⁻¹)⁻¹ = (L₀).historyWord at word
    rw [inv_inv] at word
    exact ((S₀).gap word.symm).elim

theorem alternative :
    ∃ t : (S₀).carrier, (S₀).l ≠ t ∧ (S₀).r ≠ t ∧ t ≠ returnPoint t1 t2 t3 t4 t5 := by
  refine ⟨NativeK5StructuralFourteenCell.symm (.symm R₀),?_,?_,?_⟩
  · intro e
    have h : false = true := congrArg (fun r : (S₀).carrier => isBack r) e
    cases h
  · intro e
    have h : false = true := congrArg (fun r : (S₀).carrier => isBack r) e
    cases h
  · intro e
    have h := congrArg (S₀).hist e
    change ((R₀).historyWord⁻¹)⁻¹ = ((L₀).historyWord⁻¹)⁻¹ at h
    rw [inv_inv,inv_inv] at h
    exact (S₀).gap h.symm
end

section
variable {I X : Type u} (p : I → X) (F : I → Type v)
variable (tr : ∀ i j, p i = p j → F i → F j)
  (unit : ∀ i a, tr i i rfl a = a)
  (comp : ∀ i j k (h : p i = p j) (g : p j = p k) a,
    tr j k g (tr i j h a) = tr i k (h.trans g) a)

def family (x : X) := {s : ∀ i, p i = x → F i //
    ∀ i j (h : p i = x) (k : p j = x), tr i j (h.trans k.symm) (s i h) = s j k}

def extendAt (comp : ∀ i j k (h : p i = p j) (g : p j = p k) a,
    tr j k g (tr i j h a) = tr i k (h.trans g) a) (i : I) (a : F i) : family p F tr (p i) :=
  ⟨fun j h => tr i j h.symm a,fun j k h g => comp i j k h.symm (h.trans g.symm) a⟩

include unit comp in
theorem effective (i : I) :
    ∃ e : F i ≃ family p F tr (p i), ∀ a, (e a).val i rfl = a := by
  refine ⟨⟨extendAt p F tr comp i,fun s => s.val i rfl,unit i,?_⟩,unit i⟩
  intro s
  apply Subtype.ext
  funext j h
  exact s.property i j rfl h

include comp in
theorem localSplit (i : I) (s : family p F tr (p i)) :
    extendAt p F tr comp i (s.val i rfl) = s := by
  apply Subtype.ext
  funext j h
  exact s.property i j rfl h
end
end


#print axioms beforeLift
#print axioms sameWord
#print axioms originalAction
#print axioms canonicalReturn
#print axioms alternative
#print axioms effective
#print axioms localSplit
end R85DG
open Lean in
run_cmd do
  let env ← getEnv
  let mut seen : Std.HashSet Name := {}
  let mut todo : Array Name := #[``R85DG.beforeLift, ``R85DG.sameWord, ``R85DG.originalAction, ``R85DG.canonicalReturn, ``R85DG.alternative, ``R85DG.effective, ``R85DG.localSplit]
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