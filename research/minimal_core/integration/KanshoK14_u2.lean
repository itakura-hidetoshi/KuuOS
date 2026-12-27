import K13Five
import K13Image
namespace Kuu.F112.Physical

open CategoryTheory
set_option autoImplicit false
set_option backward.isDefEq.respectTransparency false
set_option maxRecDepth 8192
set_option maxHeartbeats 96000000
section

variable {D E : Type} [Category.{0} D] [Category.{0} E]

section LocalThirteenCellQuotient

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

inductive K14Route {T : Type} (mul : T → T → T) : T → T → Type where
  | assoc (i j k : T) : K14Route mul (mul (mul i j) k) (mul i (mul j k))
  | back {i j} : K14Route mul i j → K14Route mul j i
  | left (x : T) {i j} : K14Route mul i j → K14Route mul (mul x i) (mul x j)
  | right {i j} : K14Route mul i j → (x : T) → K14Route mul (mul i x) (mul j x)
  | chain {i j k} : K14Route mul i j → K14Route mul j k → K14Route mul i k

section Compare
variable {T : Type} (mul : T → T → T)
def k14Length {i j : T} : K14Route mul i j → Nat
  | .assoc _ _ _ => 1
  | .back r => k14Length r
  | .left _ r => k14Length r
  | .right r _ => k14Length r
  | .chain a0 b0 => k14Length a0 + k14Length b0

variable (i j k0 o : T)
def k14Short : K14Route mul (mul (mul (mul i j) k0) o) (mul i (mul j (mul k0 o))) :=
  .chain (.assoc (mul i j) k0 o) (.assoc i j (mul k0 o))
def k14Long : K14Route mul (mul (mul (mul i j) k0) o) (mul i (mul j (mul k0 o))) :=
  .chain (.right (.assoc i j k0) o)
    (.chain (.assoc i (mul j k0) o) (.left i (.assoc j k0 o)))

theorem k14Distinct : k14Short mul i j k0 o ≠ k14Long mul i j k0 o := by
  intro eq
  have bad : (2 : Nat) = 3 := congrArg (k14Length mul) eq
  cases bad

def k14Reach {S : Type} (op : S → S → S) (l r0 : S) (n0 : Nat) :=
  ∃ t0 : K14Route op l r0, k14Length op t0 = n0

theorem k14Map {S : Type} (op : S → S → S) (send : T → S)
    (transfer : ∀ a0 b0, send (mul a0 b0) = op (send a0) (send b0))
    {x0 y0 : T} (r0 : K14Route mul x0 y0) :
    k14Reach op (send x0) (send y0) (k14Length mul r0) := by
  induction r0 with
  | assoc a0 b0 c0 =>
    simp only [transfer,k14Length]
    exact ⟨.assoc _ _ _,rfl⟩
  | back _ ih =>
    obtain ⟨t0,eq⟩ := ih
    exact ⟨.back t0,eq⟩
  | left _ _ ih =>
    obtain ⟨t0,eq⟩ := ih
    simp only [transfer,k14Length]
    exact ⟨.left _ t0,eq⟩
  | right _ _ ih =>
    obtain ⟨t0,eq⟩ := ih
    simp only [transfer,k14Length]
    exact ⟨.right t0 _,eq⟩
  | chain _ _ ih jh =>
    obtain ⟨u0,h0⟩ := ih
    obtain ⟨v0,h1⟩ := jh
    exact ⟨.chain u0 v0,congrArg₂ Nat.add h0 h1⟩
end Compare

open R85CE R85CFSite KanshoK4 K6Site K7Site K8Site
variable (env : KanshoK3.Env)
noncomputable abbrev k14Mul (i j : NativeK5StructuralThirteenCell p U U) : NativeK5StructuralThirteenCell p U U := .trans i j

theorem k14Observed (path : Paths env p) (i j : NativeK5StructuralThirteenCell p U U)
    (move : K14Route k14Mul i j) :
    ∃ w0 : K14Route (k13Join env) (k13Encode env p (NativeK5StructuralThirteenCell p U U) i) (k13Encode env p (NativeK5StructuralThirteenCell p U U) j),
      k14Length _ w0 = k14Length _ move :=
  k14Map k14Mul (k13Join env) (k13Encode env p (NativeK5StructuralThirteenCell p U U))
    (fun i0 j0 => (k13Hom env path i0 j0).symm) move

theorem k14Genuine (path : Paths env p) (i : NativeK5StructuralThirteenCell p U U) :
    k13Encode env p (NativeK5StructuralThirteenCell p U U) (k14Mul (k14Mul i i) i) ≠
      k13Encode env p (NativeK5StructuralThirteenCell p U U) (k14Mul i (k14Mul i i)) :=
  fun eq => k13Brackets i (k13Inject env path eq)

section Decoder
variable {T S : Type} [DecidableEq S] (key : T → S)
def k14Scan (s0 : S) : List T → Option T
  | [] => none
  | x0::xs => if key x0 = s0 then some x0 else k14Scan s0 xs

theorem k14ScanExact (inj : Function.Injective key) (x0 : T) (xs : List T) :
    k14Scan key (key x0) xs = some x0 ↔ x0 ∈ xs := by
  induction xs with
  | nil => simp [k14Scan]
  | cons y0 ys ih =>
    by_cases h0 : key y0 = key x0
    · have eq := inj h0
      subst y0
      simp [k14Scan]
    · have ne : x0 ≠ y0 := fun e0 => h0 (congrArg key e0.symm)
      simp [k14Scan,h0,ne,ih]
theorem k14External (inj : Function.Injective key) (s0 : S) (xs : List T)
    (x0 : T) (cert : key x0 = s0) (present : x0 ∈ xs) :
    k14Scan key s0 xs = some x0 := by
  subst s0
  exact (k14ScanExact key inj x0 xs).mpr present
end Decoder

theorem k14Decode (path : Paths env p) {S : Type} [DecidableEq S]
    (key : NativeK5StructuralThirteenCell p U V → S) (inj : Function.Injective key)
    (m0 : k13Image env p (NativeK5StructuralThirteenCell p U V)) (xs : List (NativeK5StructuralThirteenCell p U V)) :
    k14Scan key (key (k13Read env p _ m0)) xs = some (k13Read env p _ m0) ↔
      ∃ i ∈ xs, k13Encode env p (NativeK5StructuralThirteenCell p U V) i = m0 := by
  rw [k14ScanExact key inj]
  constructor
  · exact fun h0 => ⟨_,h0,k13Sound env p _ m0⟩
  · rintro ⟨i,hi,rfl⟩
    rw [k13Recover env p _ path]
    exact hi

section Transport
variable {I : Type} (patch : I → Region (Paths env p)) (ok : I → Prop)
variable (site : Sieve.ofArrows _ (arrow patch ok) ∈ topology (demand env p)
  (Set.univ : Set (Paths env p)))
variable (lo hi : I → NativeK5StructuralTwelveCell p H K)
abbrev k14Fib (i : I) := NativeK5StructuralThirteenCell p (lo i) (hi i)
local notation "At0" => (localAt (demand env p) patch ok)
include site
theorem k14Transport
    (tr : ∀ i j : I, Coord (demand env p) → (k14Fib lo hi i ≃ k14Fib lo hi j))
    (cocycle : ∀ i j l c, At0 i c → At0 j c → At0 l c →
      ∀ x0 : k14Fib lo hi i, tr j l c (tr i j c x0) = tr i l c x0)
    (part : ∀ i c, At0 i c → k14Fib lo hi i)
    (compatible : ∀ i j c (a0 : At0 i c) (b0 : At0 j c),
      tr i j c (part i c a0) = part j c b0) :
    ∃ choose : Coord (demand env p) → I, (∀ c, At0 (choose c) c) ∧
      ∃! g0 : ∀ c, k14Fib lo hi (choose c), ∀ i c (h0 : At0 i c),
        tr (choose c) i c (g0 c) = part i c h0 := by
  have all : ∀ c : Coord (demand env p), ∃ i, At0 i c := by
    intro c
    exact (siteIff (demand env p) patch ok).mp site c.val.1 c.val.2 c.property
  let pick := fun c => Classical.choose (all c)
  have hit : ∀ c, At0 (pick c) c := fun c => Classical.choose_spec (all c)
  let localData := fun (i : I) (c : Coord (demand env p)) (hc : At0 i c) => tr i (pick c) c (part i c hc)
  have agree : ∀ i j c (a0 : At0 i c) (b0 : At0 j c), localData i c a0 = localData j c b0 := by
    intro i j c a0 b0
    unfold localData
    rw [← compatible i j c a0 b0,cocycle i j (pick c) c a0 b0 (hit c)]
  obtain ⟨whole,hw,_⟩ := (K11Site.glueIff (demand env p) patch ok
    (fun c => k14Fib lo hi (pick c)) site localData).mpr agree
  have glued : ∀ i c (hc : At0 i c), tr (pick c) i c (whole c) = part i c hc := by
    intro i c hc
    rw [hw i c hc]
    unfold localData
    rw [compatible i (pick c) c hc (hit c),compatible (pick c) i c (hit c) hc]
  refine ⟨pick,hit,whole,glued,?_⟩
  intro other ho
  funext c
  exact (tr (pick c) (pick c) c).injective
    ((ho _ c (hit c)).trans (glued _ c (hit c)).symm)
end Transport
end LocalThirteenCellQuotient
end
end Kuu.F112.Physical

#print axioms Kuu.F112.Physical.k14Distinct
#print axioms Kuu.F112.Physical.k14Map
#print axioms Kuu.F112.Physical.k14Observed
#print axioms Kuu.F112.Physical.k14Genuine
#print axioms Kuu.F112.Physical.k14ScanExact
#print axioms Kuu.F112.Physical.k14External
#print axioms Kuu.F112.Physical.k14Decode
#print axioms Kuu.F112.Physical.k14Transport
