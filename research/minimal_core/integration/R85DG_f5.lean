import DEPhysical
open CategoryTheory CategoryTheory.Limits Opposite Kuu.F112.Physical R85DA R85DC R85DD R85DE
namespace R85DG
noncomputable section
set_option maxRecDepth 8192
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
def reflectTwice (a : NativeK5FifteenFourteenFiber W) : NativeK5FifteenFourteenFiber W :=
  .symm (.symm a)

theorem reflectedHistory (a : NativeK5FifteenFourteenFiber W) :
    (reflectTwice W a).historyWord = a.historyWord := by
  change (a.historyWord⁻¹)⁻¹ = a.historyWord
  exact inv_inv _

theorem reflectedTag (a : NativeK5FifteenFourteenFiber W) :
    isBack (reflectTwice W a) = true := rfl

theorem rawDifference (a : NativeK5FifteenFourteenFiber W) :
    nativeK5FifteenCriticalLeft W ≠ reflectTwice W a ∧
    nativeK5FifteenCriticalRight W ≠ reflectTwice W a := by
  have L : isBack (nativeK5FifteenCriticalLeft W) = false := rfl
  have R : isBack (nativeK5FifteenCriticalRight W) = false := rfl
  constructor
  · intro h
    rw [h,reflectedTag] at L
    contradiction
  · intro h
    rw [h,reflectedTag] at R
    contradiction

theorem reflectDistinct :
    reflectTwice W (nativeK5FifteenCriticalLeft W) ≠
    reflectTwice W (nativeK5FifteenCriticalRight W) := by
  intro h
  have i := congrArg (fun a : NativeK5FifteenFourteenFiber W => a.historyWord) h
  simp only [reflectedHistory] at i
  exact nativeK5FourteenSquareExchange_pastingWord_ne W i

theorem selectLeft (a : NativeK5FifteenFourteenFiber W)
    (candidates : a = nativeK5FifteenCriticalLeft W ∨ a = nativeK5FifteenCriticalRight W)
    (same : (reflectTwice W a).historyWord = (nativeK5FifteenCriticalLeft W).historyWord) :
    reflectTwice W a = reflectTwice W (nativeK5FifteenCriticalLeft W) := by
  rw [reflectedHistory] at same
  rcases candidates with h | h
  · rw [h]
  · rw [h] at same
    exact (nativeK5FourteenSquareExchange_pastingWord_ne W same.symm).elim

theorem actOnOriginal (S : Stage) (a : S.carrier) (l : S.l ≠ a) (r : S.r ≠ a) :
    ∃ rho : Word →* Equiv.Perm S.carrier,
      rho (record S (jump S)) S.r = a ∧
      (∀ t, t ≠ S.r → t ≠ a → rho (record S (jump S)) t = t) ∧
      rho (record S (lr S)) S.l ≠ rho (record S (rl S)) S.l := by
  classical
  refine ⟨observe S.l S.r a,?_,?_,?_⟩
  · rw [exchangeValue]; exact Equiv.swap_apply_left _ _
  · intro t i j
    rw [exchangeValue]; exact Equiv.swap_apply_of_ne_of_ne i j
  · exact pointGap _ _ _ (fun e => S.gap (congrArg S.hist e)) l r S

def original : Stage where
  carrier := NativeK5FifteenFourteenFiber W
  hist := nativeK5FifteenHistoryObserver W
  charge := nativeK5FifteenChargeObserver W
  l := nativeK5FifteenCriticalLeft W
  r := nativeK5FifteenCriticalRight W
  gap := nativeK5FourteenSquareExchange_pastingWord_ne W
  blind := nativeK5FourteenPasting_integerBlind (.squareExchange W)

theorem actionAtFiber :
    let S := original W
    let z := reflectTwice W (nativeK5FifteenCriticalLeft W)
    ∃ rho : Word →* Equiv.Perm S.carrier,
      rho (record S (jump S)) S.r = z ∧
      (∀ t, t ≠ S.r → t ≠ z → rho (record S (jump S)) t = t) ∧
      rho (record S (lr S)) S.l ≠ rho (record S (rl S)) S.l :=
  actOnOriginal (original W) _ (rawDifference W _).1 (rawDifference W _).2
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



#print axioms reflectedHistory
#print axioms reflectedTag
#print axioms rawDifference
#print axioms reflectDistinct
#print axioms selectLeft
#print axioms actOnOriginal
#print axioms actionAtFiber
#print axioms effective
#print axioms localSplit
end R85DG
open Lean in
run_cmd do
  let env ← getEnv
  let mut seen : Std.HashSet Name := {}
  let mut todo : Array Name := #[``R85DG.reflectedHistory, ``R85DG.reflectedTag, ``R85DG.rawDifference, ``R85DG.reflectDistinct, ``R85DG.selectLeft, ``R85DG.actOnOriginal, ``R85DG.actionAtFiber, ``R85DG.effective, ``R85DG.localSplit]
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