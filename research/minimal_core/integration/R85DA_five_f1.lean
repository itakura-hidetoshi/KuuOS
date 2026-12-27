import Kuu.F112.PolygonNativeF55P94DK5FifteenCellPhysicalBridge
open CategoryTheory Kuu.F112.Physical
namespace R85DA
noncomputable section
set_option maxRecDepth 8192
set_option maxHeartbeats 6000000
universe u
abbrev Word := NativeK5FourteenHistoryWord
structure Stage where
  carrier : Type u
  hist : carrier → Word
  charge : carrier → ℤ
  l : carrier
  r : carrier
  gap : hist l ≠ hist r
  blind : charge l = charge r

abbrev Core (S : Stage) := NativeObserverCoreFifteenCell S.hist S.charge
abbrev Edge (S : Stage) := NativeObserverExtendedFifteenCell S.hist S.charge S.l S.r

def coreWord (S : Stage) {x y : S.carrier} : Core S x y → Word
  | .refl _ => 1
  | .atom _ _ => nativeK5FourteenExchangeLetter
  | .symm p => (coreWord S p)⁻¹
  | .trans p q => coreWord S p * coreWord S q

def record (S : Stage) {x y : S.carrier} : Edge S x y → Word
  | .core p => coreWord S p
  | .squareExchange _ => nativeK5FourteenInverseFrame
  | .symm p => (record S p)⁻¹
  | .trans p q => record S p * record S q

def net (S : Stage) {x y : S.carrier} : Edge S x y → ℤ
  | .core _ => 0
  | .squareExchange _ => 1
  | .symm p => -net S p
  | .trans p q => net S p + net S q

def atomLoop (S : Stage) (x : S.carrier) : Edge S x x := .core (.atom rfl rfl)
def jump (S : Stage) : Edge S S.l S.r := .squareExchange S.blind
def around (S : Stage) : Edge S S.l S.l :=
  .trans (.trans (jump S) (atomLoop S S.r)) (.symm (jump S))
def lr (S : Stage) : Edge S S.l S.l := .trans (atomLoop S S.l) (around S)
def rl (S : Stage) : Edge S S.l S.l := .trans (around S) (atomLoop S S.l)

theorem distinct (S : Stage) : record S (lr S) ≠ record S (rl S) := by
  simp only [lr,rl,around,atomLoop,jump,record,coreWord]
  exact nativeK5FourteenExchangeFrame_noncommute

theorem rawDistinct (S : Stage) : lr S ≠ rl S :=
  fun e => distinct S (congrArg (record S) e)

theorem blind (S : Stage) : net S (lr S) = net S (rl S) := by
  simp only [lr,rl,around,atomLoop,jump,net]
  omega

def liftStage (S : Stage.{u}) : Stage.{u} where
  carrier := Edge S S.l S.l
  hist := record S
  charge := net S
  l := lr S
  r := rl S
  gap := distinct S
  blind := blind S

def tower (S : Stage.{u}) : Nat → Stage.{u}
  | 0 => S
  | n+1 => liftStage (tower S n)

def obstruction (S : Stage) (d : Nat) :=
  Nonempty (Edge S S.l S.r) ∧ ¬ Nonempty (NativeConservativeTower (Core S) d S.l S.r) ∧
    ¬ Nonempty (Edge S S.l S.r → NativeConservativeTower (Core S) d S.l S.r)

theorem allLevels (S : Stage) (n d : Nat) : obstruction (tower S n) d := by
  let T := tower S n
  exact ⟨⟨jump T⟩,nativeObserverFifteen_noFiniteCoreFiller T.hist T.charge T.gap d,
    nativeObserverFifteen_noFiniteCoreRetraction T.hist T.charge T.l T.r T.blind T.gap d⟩

-- If the two ATOM loops are ignored, this selected pair ceases to separate.
theorem eraseAtoms (S : Stage) (read : ∀ {x y}, Edge S x y → Word)
    (concat : ∀ {x y z} (a : Edge S x y) (b : Edge S y z),
      read (.trans a b) = read a * read b)
    (silent : read (atomLoop S S.l) = 1) :
    read (lr S) = read (rl S) := by
  unfold lr rl
  rw [concat,concat,silent,one_mul,mul_one]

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


def start : Stage where
  carrier := NativeK5FifteenFourteenFiber (nativeK5PentagonatorFourteenExchangeThirteen t1 t2 t3 t4 t5)
  hist := nativeK5FifteenHistoryObserver (nativeK5PentagonatorFourteenExchangeThirteen t1 t2 t3 t4 t5)
  charge := nativeK5FifteenChargeObserver (nativeK5PentagonatorFourteenExchangeThirteen t1 t2 t3 t4 t5)
  l := nativeK5PentagonatorFifteenLeftFirst t1 t2 t3 t4 t5
  r := nativeK5PentagonatorFifteenRightFirst t1 t2 t3 t4 t5
  gap := nativeK5PentagonatorFifteen_history_ne t1 t2 t3 t4 t5
  blind := nativeK5PentagonatorFifteen_integerBlind t1 t2 t3 t4 t5

theorem originalTower (n d : Nat) : obstruction (tower (start t1 t2 t3 t4 t5) n) d :=
  allLevels _ n d

theorem sixteen (d : Nat) : obstruction (liftStage (start t1 t2 t3 t4 t5)) d :=
  originalTower t1 t2 t3 t4 t5 1 d
end

#print axioms distinct
#print axioms rawDistinct
#print axioms blind
#print axioms allLevels
#print axioms eraseAtoms
#print axioms originalTower
#print axioms sixteen
end R85DA
open Lean in
run_cmd do
  let env ← getEnv
  let mut seen : Std.HashSet Name := {}
  let mut todo : Array Name := #[``R85DA.distinct, ``R85DA.rawDistinct, ``R85DA.blind, ``R85DA.allLevels, ``R85DA.eraseAtoms, ``R85DA.originalTower, ``R85DA.sixteen]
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