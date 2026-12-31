import KUOS.Architecture.DependentOriginationEtaPrimeBoundary

/-! Naturality of based pentagon defects and normalized six-block obstructions.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaPrimePrism
open KUOS.Architecture.DependentOriginationEtaPrimeBoundary
open KUOS.Architecture.DependentOriginationEtaV186
open KUOS.Architecture.DependentOriginationEtaPrimeWeight
open KUOS.Architecture.DependentOriginationEtaV149Cells
open KUOS.Architecture.DependentOriginationEtaV183 (frame183 chain183)
open KUOS.Architecture.DependentOriginationEtaV189 (squares189)
open KUOS.Architecture.DependentOriginationEtaPrimeOverlap
open KUOS.Architecture.DependentOriginationEtaPrimeIncidence
open KUOS.Architecture.DependentOriginationEtaPrimeRelay
open KUOS.Architecture.DependentOriginationEtaPrimeDescent
open KUOS.Architecture.DependentOriginationEtaPrimeNorm
open CategoryTheory CategoryTheory.Bicategory
open scoped CategoryTheory.Bicategory CategoryTheory.Pseudofunctor.StrongTrans
open Kuu.F112.Physical
open KUOS.Architecture.C60PoleExchange
open KUOS.DependentOriginationForwardSwallowtailPredicateV5_65.Generic.IncoherentBiadjunctionDatum
open KUOS.DependentOriginationReverseSwallowtailPredicateV5_66.Generic.IncoherentBiadjunctionDatum
open KUOS.Architecture.DependentOriginationEtaV22 (LocalAndEssential)
open KUOS.Architecture.DependentOriginationEtaV53 (admissible)
open KUOS.Architecture.DependentOriginationEtaV118 (generators)
open KUOS.Architecture.DependentOriginationEtaV125 (constructed)
open KUOS.Architecture.DependentOriginationEtaV141 (Extensions restriction inverseRestriction)
open KUOS.Architecture.DependentOriginationEtaV142
open KUOS.Architecture.DependentOriginationEtaV143
open KUOS.Architecture.DependentOriginationEtaV145
open KUOS.Architecture.DependentOriginationEtaV146 (observe)
open KUOS.Architecture.DependentOriginationEtaV158
open KUOS.Architecture.DependentOriginationEtaV159
open KUOS.Architecture.DependentOriginationEtaV160
open KUOS.Architecture.DependentOriginationEtaV161
open KUOS.Architecture.DependentOriginationEtaV165
open KUOS.Architecture.DependentOriginationEtaV176
open KUOS.Architecture.DependentOriginationEtaV177
open KUOS.Architecture.DependentOriginationEtaV183 (face183)
open KUOS.Architecture.DependentOriginationEtaV180
open KUOS.Architecture.DependentOriginationEtaV186 (observeGroup186)
open KUOS.Architecture.DependentOriginationEtaV188
open KUOS.Architecture.DependentOriginationEtaV192
open KUOS.Architecture.DependentOriginationEtaV199
open KUOS.Architecture.DependentOriginationEtaV201
open KUOS.Architecture.DependentOriginationEtaV208
open KUOS.Architecture.DependentOriginationEtaV209
open KUOS.Architecture.DependentOriginationEtaV212
open KUOS.Architecture.DependentOriginationEtaV213
open KUOS.Architecture.DependentOriginationEtaV214
open KUOS.Architecture.DependentOriginationEtaV215
open KUOS.Architecture.DependentOriginationEtaV216
open KUOS.Architecture.DependentOriginationEtaV216Prime
open KUOS.Architecture.DependentOriginationEtaMandalaV1
open KUOS.Architecture.DependentOriginationEtaPrimeTransfer
open KUOS.Architecture.DependentOriginationEtaPrimeResidual
open KUOS.Architecture.DependentOriginationEtaPrimeLimit
open KUOS.Architecture.DependentOriginationEtaPrimeCompletion
open KUOS.Architecture.DependentOriginationEtaPrimeCone
open KUOS.Architecture.DependentOriginationEtaPrimeWindow
open KUOS.Architecture.DependentOriginationEtaPrimeSignal
open KUOS.Architecture.DependentOriginationEtaPrimeFocus

set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 32768
set_option maxHeartbeats 16000000
noncomputable section
universe u w

section Compare

variable {K : ℕ → Type u} [∀ n, Category.{u} (K n)]
  {J : ∀ n, GrothendieckTopology (K n)}
  {E : Type w} [Bicategory.{u,u} E]
  (hc : SmallCocomplete.{u} E) (f : ∀ n, Change (J n) (J (n+1)) E)
variable {i j : ℕ}
local notation "Br" => DependentOriginationEtaV158.Bracket
set_option backward.isDefEq.respectTransparency true

local notation "Obs" => Sample209 hc f i j


theorem cancelPP {A : Type*} [Group A] (ab : ∀ a b : A, a*b = b*a)
    {p q a b c d e l m n o t x y z u v : A}
    (f₀ : b*a*p = e*d*c) (f₁ : m*l*q = t*o*n)
    (h₀ : y*a = l*x) (h₁ : z*b = m*y) (h₂ : u*c = n*x)
    (h₃ : v*d = o*u) (h₄ : z*e = t*v) : p = q := by
  suffices h : m*l*x*p = m*l*x*q from mul_left_cancel h
  calc
    m*l*x*p = z*(b*a*p) := by rw [← mul_assoc z, ← mul_assoc z,h₁,mul_assoc m y,h₀,← mul_assoc m l]
    _ = t*o*n*x := by rw [f₀,← mul_assoc z,← mul_assoc z,h₄,mul_assoc t v,h₃,← mul_assoc t o, mul_assoc (t*o) u,h₂,← mul_assoc]
    _ = m*l*x*q := by rw [← f₁,mul_assoc (m*l),ab q x,← mul_assoc]
#print axioms cancelPP

local notation "L" => spinLink161 hc f

theorem mapPP {k l : ℕ} {o p q t : Br i j} (a : Spin161 o p) (b : Spin161 p t)
    (c : Spin161 o q) (d : Spin161 q t)
    (h : linkChain (L a) (L b) = linkChain (L c) (L d))
    (F : Br i j → Br k l)
    (g : ∀ {u v}, Spin161 u v → Spin161 (F u) (F v))
    (M : ∀ {u v : Br i j}, Link (gather159 hc f u).leg (gather159 hc f v).leg →
      Link (gather159 hc f (F u)).leg (gather159 hc f (F v)).leg)
    (edge : ∀ {u v : Br i j} (s : Spin161 u v), L (g s) = M (u := u) (v := v) (L s))
    (comp : ∀ {u v w : Br i j} (m : Link (gather159 hc f u).leg (gather159 hc f v).leg)
      (n : Link (gather159 hc f v).leg (gather159 hc f w).leg),
      linkChain (M (u := u) (v := v) m) (M (u := v) (v := w) n) =
        M (u := u) (v := w) (linkChain m n)) :
    linkChain (L (g a)) (L (g b)) = linkChain (L (g c)) (L (g d)) := by
  simp only [edge,comp,h]
#print axioms mapPP

theorem siblingPP {k : ℕ} {x x' : Br i k} {y y' : Br k j}
    (a : Spin161 x x') (b : Spin161 y y') :
    linkChain (L (.left a y)) (L (.right x' b)) =
      linkChain (L (.right x b)) (L (.left a y')) := by

  rw [left186 hc f a y,right186 hc f x' b,right186 hc f x b,left186 hc f a y']
  apply slide186
  exact fuse186 hc (gather159 hc f x) (gather159 hc f x') (gather159 hc f y)
    (gather159 hc f y') (change161 hc f x x') (change161 hc f y y')
    (spinLink161 hc f a) (spinLink161 hc f b)
#print axioms siblingPP

variable (le : i ≤ j) (r : Br i j)

theorem firstPP {k l m : ℕ} (a : Br i k) (b : Br k l) (c : Br l m) (d : Br m j)
    {a' : Br i k} (s : Spin161 a a') :
    based199 hc f le r a b c d = based199 hc f le r a' b c d := by
  have h0 := squarePB hc f le r
      (.top (.fork a b) c d)
      (.left (.left s b) (.fork c d))
      (.left (.left (.left s b) c) d)
      (.top (.fork a' b) c d)
      (((squares189 hc f (i := i) (j := j)) le_rfl le_rfl (.fork a b) c d).1 (.left s b))
  have h1 := squarePB hc f le r
      (.top a b (.fork c d))
      (.left s (.fork b (.fork c d)))
      (.left (.left s b) (.fork c d))
      (.top a' b (.fork c d))
      (((squares189 hc f (i := i) (j := j)) le_rfl le_rfl a b (.fork c d)).1 s)
  have h2 := squarePB hc f le r
      (.left (.top a b c) d)
      (.left (.left s (.fork b c)) d)
      (.left (.left (.left s b) c) d)
      (.left (.top a' b c) d)
      (mapPP hc f (.top a b c) (.left s (.fork b c)) (.left (.left s b) c) (.top a' b c)
        (((squares189 hc f (i := i) (j := m)) le_rfl le_rfl a b c).1 s)
        (fun x => (.fork x d)) (fun t => (.left t d)) (left188 hc f d)
        (fun _ => rfl) (leftChain188 hc f d))
  have h3 := squarePB hc f le r
      (.top a (.fork b c) d)
      (.left s (.fork (.fork b c) d))
      (.left (.left s (.fork b c)) d)
      (.top a' (.fork b c) d)
      (((squares189 hc f (i := i) (j := j)) le_rfl le_rfl a (.fork b c) d).1 s)
  have h4 := squarePB hc f le r
      (.right a (.top b c d))
      (.left s (.fork b (.fork c d)))
      (.left s (.fork (.fork b c) d))
      (.right a' (.top b c d))
      (siblingPP hc f s (.top b c d)).symm
  exact cancelPP (A := CategoryTheory.Aut (path159 hc f r le))
    (fun x y => commute180 (path180 hc f le r) y x)
    (facePB hc f le r a b c d) (facePB hc f le r a' b c d) h0 h1 h2 h3 h4
#print axioms firstPP

theorem secondPP {k l m : ℕ} (a : Br i k) (b : Br k l) (c : Br l m) (d : Br m j)
    {b' : Br k l} (s : Spin161 b b') :
    based199 hc f le r a b c d = based199 hc f le r a b' c d := by
  have h0 := squarePB hc f le r
      (.top (.fork a b) c d)
      (.left (.right a s) (.fork c d))
      (.left (.left (.right a s) c) d)
      (.top (.fork a b') c d)
      (((squares189 hc f (i := i) (j := j)) le_rfl le_rfl (.fork a b) c d).1 (.right a s))
  have h1 := squarePB hc f le r
      (.top a b (.fork c d))
      (.right a (.left s (.fork c d)))
      (.left (.right a s) (.fork c d))
      (.top a b' (.fork c d))
      (((squares189 hc f (i := i) (j := j)) le_rfl le_rfl a b (.fork c d)).2.1 s)
  have h2 := squarePB hc f le r
      (.left (.top a b c) d)
      (.left (.right a (.left s c)) d)
      (.left (.left (.right a s) c) d)
      (.left (.top a b' c) d)
      (mapPP hc f (.top a b c) (.right a (.left s c)) (.left (.right a s) c) (.top a b' c)
        (((squares189 hc f (i := i) (j := m)) le_rfl le_rfl a b c).2.1 s)
        (fun x => (.fork x d)) (fun t => (.left t d)) (left188 hc f d)
        (fun _ => rfl) (leftChain188 hc f d))
  have h3 := squarePB hc f le r
      (.top a (.fork b c) d)
      (.right a (.left (.left s c) d))
      (.left (.right a (.left s c)) d)
      (.top a (.fork b' c) d)
      (((squares189 hc f (i := i) (j := j)) le_rfl le_rfl a (.fork b c) d).2.1 (.left s c))
  have h4 := squarePB hc f le r
      (.right a (.top b c d))
      (.right a (.left s (.fork c d)))
      (.right a (.left (.left s c) d))
      (.right a (.top b' c d))
      (mapPP hc f (.top b c d) (.left s (.fork c d)) (.left (.left s c) d) (.top b' c d)
        (((squares189 hc f (i := k) (j := j)) le_rfl le_rfl b c d).1 s)
        (fun x => (.fork a x)) (fun t => (.right a t)) (right188 hc f a)
        (fun _ => rfl) (rightChain188 hc f a))
  exact cancelPP (A := CategoryTheory.Aut (path159 hc f r le))
    (fun x y => commute180 (path180 hc f le r) y x)
    (facePB hc f le r a b c d) (facePB hc f le r a b' c d) h0 h1 h2 h3 h4
#print axioms secondPP

theorem thirdPP {k l m : ℕ} (a : Br i k) (b : Br k l) (c : Br l m) (d : Br m j)
    {c' : Br l m} (s : Spin161 c c') :
    based199 hc f le r a b c d = based199 hc f le r a b c' d := by
  have h0 := squarePB hc f le r
      (.top (.fork a b) c d)
      (.right (.fork a b) (.left s d))
      (.left (.right (.fork a b) s) d)
      (.top (.fork a b) c' d)
      (((squares189 hc f (i := i) (j := j)) le_rfl le_rfl (.fork a b) c d).2.1 s)
  have h1 := squarePB hc f le r
      (.top a b (.fork c d))
      (.right a (.right b (.left s d)))
      (.right (.fork a b) (.left s d))
      (.top a b (.fork c' d))
      (((squares189 hc f (i := i) (j := j)) le_rfl le_rfl a b (.fork c d)).2.2 (.left s d))
  have h2 := squarePB hc f le r
      (.left (.top a b c) d)
      (.left (.right a (.right b s)) d)
      (.left (.right (.fork a b) s) d)
      (.left (.top a b c') d)
      (mapPP hc f (.top a b c) (.right a (.right b s)) (.right (.fork a b) s) (.top a b c')
        (((squares189 hc f (i := i) (j := m)) le_rfl le_rfl a b c).2.2 s)
        (fun x => (.fork x d)) (fun t => (.left t d)) (left188 hc f d)
        (fun _ => rfl) (leftChain188 hc f d))
  have h3 := squarePB hc f le r
      (.top a (.fork b c) d)
      (.right a (.left (.right b s) d))
      (.left (.right a (.right b s)) d)
      (.top a (.fork b c') d)
      (((squares189 hc f (i := i) (j := j)) le_rfl le_rfl a (.fork b c) d).2.1 (.right b s))
  have h4 := squarePB hc f le r
      (.right a (.top b c d))
      (.right a (.right b (.left s d)))
      (.right a (.left (.right b s) d))
      (.right a (.top b c' d))
      (mapPP hc f (.top b c d) (.right b (.left s d)) (.left (.right b s) d) (.top b c' d)
        (((squares189 hc f (i := k) (j := j)) le_rfl le_rfl b c d).2.1 s)
        (fun x => (.fork a x)) (fun t => (.right a t)) (right188 hc f a)
        (fun _ => rfl) (rightChain188 hc f a))
  exact cancelPP (A := CategoryTheory.Aut (path159 hc f r le))
    (fun x y => commute180 (path180 hc f le r) y x)
    (facePB hc f le r a b c d) (facePB hc f le r a b c' d) h0 h1 h2 h3 h4
#print axioms thirdPP

theorem fourthPP {k l m : ℕ} (a : Br i k) (b : Br k l) (c : Br l m) (d : Br m j)
    {d' : Br m j} (s : Spin161 d d') :
    based199 hc f le r a b c d = based199 hc f le r a b c d' := by
  have h0 := squarePB hc f le r
      (.top (.fork a b) c d)
      (.right (.fork a b) (.right c s))
      (.right (.fork (.fork a b) c) s)
      (.top (.fork a b) c d')
      (((squares189 hc f (i := i) (j := j)) le_rfl le_rfl (.fork a b) c d).2.2 s)
  have h1 := squarePB hc f le r
      (.top a b (.fork c d))
      (.right a (.right b (.right c s)))
      (.right (.fork a b) (.right c s))
      (.top a b (.fork c d'))
      (((squares189 hc f (i := i) (j := j)) le_rfl le_rfl a b (.fork c d)).2.2 (.right c s))
  have h2 := squarePB hc f le r
      (.left (.top a b c) d)
      (.right (.fork a (.fork b c)) s)
      (.right (.fork (.fork a b) c) s)
      (.left (.top a b c) d')
      (siblingPP hc f (.top a b c) s)
  have h3 := squarePB hc f le r
      (.top a (.fork b c) d)
      (.right a (.right (.fork b c) s))
      (.right (.fork a (.fork b c)) s)
      (.top a (.fork b c) d')
      (((squares189 hc f (i := i) (j := j)) le_rfl le_rfl a (.fork b c) d).2.2 s)
  have h4 := squarePB hc f le r
      (.right a (.top b c d))
      (.right a (.right b (.right c s)))
      (.right a (.right (.fork b c) s))
      (.right a (.top b c d'))
      (mapPP hc f (.top b c d) (.right b (.right c s)) (.right (.fork b c) s) (.top b c d')
        (((squares189 hc f (i := k) (j := j)) le_rfl le_rfl b c d).2.2 s)
        (fun x => (.fork a x)) (fun t => (.right a t)) (right188 hc f a)
        (fun _ => rfl) (rightChain188 hc f a))
  exact cancelPP (A := CategoryTheory.Aut (path159 hc f r le))
    (fun x y => commute180 (path180 hc f le r) y x)
    (facePB hc f le r a b c d) (facePB hc f le r a b c d') h0 h1 h2 h3 h4
#print axioms fourthPP

theorem seamPP {k l m n o : ℕ} (a : Br i k) (b : Br k l) (c : Br l m)
    (d : Br m n) (e : Br n o) (z : Br o j) :
    let U := foldPI hc f le r (.fork a b) c d e z
    let V := foldPI hc f le r a (.fork b c) d e z
    let W := foldPI hc f le r a b (.fork c d) e z
    let Y := foldPI hc f le r a b c (.fork d e) z
    let Z := foldPI hc f le r a b c d (.fork e z)
    U 0 = V 0 ∧ V 1 = W 1 ∧ W 2 = Y 2 ∧ Y 3 = Z 3 := by
  exact ⟨firstPP hc f le r (.fork (.fork a b) c) d e z (.top a b c),
    secondPP hc f le r a (.fork (.fork b c) d) e z (.top b c d),
    thirdPP hc f le r a b (.fork (.fork c d) e) z (.top c d e),
    fourthPP hc f le r a b c (.fork (.fork d e) z) (.top d e z)⟩
#print axioms seamPP

local notation "Joint" => joint199

theorem mismatchPP (x : Obs) {a b : Joint hc f x.le x.root} {u v : Fin 5}
    (ha : stagePO hc f x u.val a) (hb : stagePO hc f x v.val b)
    (eq : a.val = b.val) (ne : u ≠ v) : rootH hc f x 11 := by
  have nz : ¬ 11 ∣ phasePB u + 10 * phasePB v := by
    exact (show ∀ i j : Fin 5, i ≠ j → ¬ 11 ∣ phasePB i + 10 * phasePB j by decide) u v ne
  exact extractPB hc f x (n := phasePB u) (m := phasePB v) ha.2 hb.2
    (congrArg (baseH hc f x) (Subtype.ext eq)) nz
#print axioms mismatchPP

def conflictPP (x : Obs) : Prop :=
  ∃ (a b : Joint hc f x.le x.root) (u v : Fin 5),
    stagePO hc f x u.val a ∧ stagePO hc f x v.val b ∧ a.val = b.val ∧ u ≠ v
#print axioms conflictPP

theorem exactPP : rulePB hc f i j ↔ pent188 hc f i j := by
  refine ⟨pentPB hc f,?_⟩
  intro ok a b lo hi x _ p t
  have sub : pent188 hc f a b := by
    intro a₁ b₁ c₁ d₁ e₁ l h A B C D
    exact ok (lo.trans l) (h.trans hi) A B C D
  exact (emptyPD hc f sub x p t).elim
#print axioms exactPP

theorem reducePP
    (rule : ∀ {a b : ℕ}, i ≤ a → b ≤ j → ∀ x : Sample209 hc f a b, scan hc f x = x →
      shorterPB hc f x.s x.t → ∀ p, requestH hc f x p →
      testPI hc f x p ∨ (p = 11 ∧ (coverPO hc f x ∨ relationPW hc f x ∨ testPB hc f x ∨ conflictPP hc f x))) :
    rulePB hc f i j := by
  apply (exactPP hc f).mpr
  suffices main : ∀ n : ℕ, ∀ {a b : ℕ}, i ≤ a → b ≤ j → b-a ≤ n → pent188 hc f a b from
    by
      intro o p q u v l r a b c d
      exact main (j-i) le_rfl le_rfl le_rfl l r a b c d
  intro n
  induction n using Nat.strong_induction_on with
  | h n ih =>
    intro a b lo hi len
    by_contra bad
    obtain ⟨x,p,c,h,t⟩ := chooseH hc f bad
    have low : shorterPB hc f x.s x.t := by
      intro u v l r k
      have ls := x.lo
      have rt := x.hi
      intro o p q₀ y z l₁ r₁ a₁ b₁ c₁ d₁
      exact ih (v-u) (by omega) (lo.trans (ls.trans l)) ((r.trans rt).trans hi) le_rfl
        l₁ r₁ a₁ b₁ c₁ d₁
    rcases rule lo hi x h.1 low p t with old|⟨rfl,cov|rel|test|conf⟩
    · exact excludePI hc f x p c h old
    · exact excludePO hc f x c h cov
    · exact blockedH hc f x 11 c h (rootPW hc f x rel)
    · exact excludePB hc f x low c h test
    obtain ⟨u,v,m,n,hu,hv,e,ne⟩ := conf
    exact blockedH hc f x 11 c h (mismatchPP hc f x hu hv e ne)
#print axioms reducePP

/-- Lexicographic order 123 124 125 134 135 145 234 235 245 345.
The initial entry is normalized by multiplication in the order-five subgroup. -/
def tablePP (b c d e f : ℕ) : List ℕ :=
  [1,b,c,d,e,f,(12+d-b)%11,(12+e-c)%11,(11+b+f-c)%11,(11+d+f-e)%11]
#print axioms tablePP

def fullPP (t : List ℕ) : Bool :=
  let s : List ℕ := [1,3,4,5,9]
  t.all (fun x => s.contains x) && s.all (fun x => t.contains x)
#print axioms fullPP

def digitPP (k : Fin 5) : ℕ := phasePB k % 11
#print axioms digitPP

set_option maxHeartbeats 64000000 in
theorem classifyPP : ∀ i j k l m : Fin 5,
    let t := tablePP (digitPP i) (digitPP j) (digitPP k) (digitPP l) (digitPP m)
    fullPP t = true ↔
      t = [1,3,4,5,1,5,3,9,4,9] ∨ t = [1,9,3,1,5,9,4,3,4,5] := by decide
#print axioms classifyPP

theorem excludePP (i j k l m : Fin 5)
    (h : fullPP (tablePP (digitPP i) (digitPP j) (digitPP k) (digitPP l) (digitPP m)) = true)
    (a : digitPP k ≠ 1) (b : digitPP l ≠ 1) : False := by
  rcases (classifyPP i j k l m).mp h with u|v
  · exact b (congrArg (fun t : List ℕ => t[4]!) u)
  exact a (congrArg (fun t : List ℕ => t[3]!) v)
#print axioms excludePP

end Compare
end
end KUOS.Architecture.DependentOriginationEtaPrimePrism
