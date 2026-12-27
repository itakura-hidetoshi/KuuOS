import DGPhysical
open CategoryTheory CategoryTheory.Limits Opposite Kuu.F112.Physical R85DA R85DC R85DD R85DE
open R85DG
namespace R85DH
noncomputable section
set_option maxRecDepth 8192
set_option maxHeartbeats 6000000
universe u v
section
universe uD vD uE vE

variable {D : Type uD} [Category.{vD} D]
variable {E : Type uE} [Category.{vE} E]




def reflections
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
    Nat :=
  match R with
  | .symm r => reflections r + 1
  | _ => 0



variable {p : Polygon} {a b : D} {x y : E} {n n' m m' : Nat}
variable {ma mb : KuuNativeBlocks a b} {pa pb : KuuNativeBlocks x y}
variable {first : KuuNativeF45Tree p n m ma pa mb pb}
variable {last : KuuNativeF45Tree p n' m' ma pa mb pb}
variable {r s : KuuNativeF45Tree.DepthRotationRoute p first last}
variable {f g : NativeF55StructuralComparison p r s}
variable {alpha beta : NativeK5StructuralFourCell p f g}
variable {w z : NativeK5StructuralFiveCell p alpha beta}
variable {u v : NativeK5StructuralSixCell p w z}
variable {h k : NativeK5StructuralSevenCell p u v}
variable {e d : NativeK5StructuralEightCell p h k}
variable {q t : NativeK5StructuralNineCell p e d}
variable {P Q : NativeK5StructuralTenCell p q t}
variable {H K : NativeK5StructuralElevenCell p P Q}
variable {U V : NativeK5StructuralTwelveCell p H K}


variable (W : NativeK5StructuralThirteenCell p U V)

def returns : Nat → NativeK5FifteenFourteenFiber W
  | 0 => nativeK5FifteenCriticalLeft W
  | n+1 => reflectTwice W (returns n)

theorem returnDepth (n : Nat) : reflections (returns W n) = 2*n := by
  induction n with
  | zero => rfl
  | succ n ih =>
    change reflections (returns W n) + 1 + 1 = 2*(n+1)
    omega

theorem distinctReturn : Function.Injective (returns W) := by
  intro i j eq
  have h := congrArg (fun z : NativeK5FifteenFourteenFiber W => reflections z) eq
  change reflections (returns W i) = reflections (returns W j) at h
  rw [returnDepth,returnDepth] at h
  omega

theorem unchanged (n : Nat) :
    (returns W n).historyWord = (nativeK5FifteenCriticalLeft W).historyWord := by
  induction n with
  | zero => rfl
  | succ n ih => exact (reflectedHistory W (returns W n)).trans ih

theorem equalCharge (n : Nat) :
    (returns W n).squareCount = (nativeK5FifteenCriticalLeft W).squareCount := by
  induction n with
  | zero => rfl
  | succ n ih =>
    change -(-(returns W n).squareCount) = _
    rw [neg_neg,ih]

theorem allActions (n : Nat) :
    let S := original W
    let z := returns W (n+1)
    ∃ rho : Word →* Equiv.Perm S.carrier,
      rho (record S (jump S)) S.r = z ∧
      (∀ t, t ≠ S.r → t ≠ z → rho (record S (jump S)) t = t) ∧
      rho (record S (lr S)) S.l ≠ rho (record S (rl S)) S.l :=
  actOnOriginal (original W) (returns W (n+1))
    (rawDifference W (returns W n)).1 (rawDifference W (returns W n)).2

theorem minimal (n : Nat) (fresh : returns W n ≠ nativeK5FifteenCriticalLeft W) :
    2 ≤ reflections (returns W n) ∧
    (reflections (returns W n) = 2 ↔ returns W n = reflectTwice W (nativeK5FifteenCriticalLeft W)) := by
  have nz : n ≠ 0 := by intro e; subst n; exact fresh rfl
  rw [returnDepth]
  change 2 ≤ 2*n ∧ (2*n = 2 ↔ returns W n = returns W 1)
  rw [(distinctReturn W).eq_iff]
  omega
end
end

#print axioms returnDepth
#print axioms distinctReturn
#print axioms unchanged
#print axioms equalCharge
#print axioms allActions
#print axioms minimal
end R85DH
open Lean in
run_cmd do
  let env ← getEnv
  let mut seen : Std.HashSet Name := {}
  let mut todo : Array Name := #[``R85DH.returnDepth, ``R85DH.distinctReturn, ``R85DH.unchanged, ``R85DH.equalCharge, ``R85DH.allActions, ``R85DH.minimal]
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