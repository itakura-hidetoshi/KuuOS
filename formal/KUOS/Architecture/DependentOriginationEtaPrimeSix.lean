import KUOS.Architecture.DependentOriginationEtaPrimeTower

/-! Six cuts, edge coordinates and first-cut generation for actual rotations.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaPrimeSix
open KUOS.Architecture.DependentOriginationEtaPrimeTower
open KUOS.Architecture.DependentOriginationEtaPrimeLift
open KUOS.Architecture.DependentOriginationEtaPrimePrism
open KUOS.Architecture.DependentOriginationEtaPrimeTorsion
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


section Coordinates
variable {A : Type*} [AddCommGroup A]

/-- On six ordered cuts only the ten entries 0 < i < j < 6 are free. -/
def extendSX (d : ℕ → ℕ → A) (i j k : ℕ) : A :=
  if i = 0 then d j k else d j k + d i j - d i k
#print axioms extendSX

def closedSX (t : ℕ → ℕ → ℕ → A) : Prop :=
  ∀ a b c d : ℕ, a < b → b < c → c < d → d < 6 →
    t b c d + t a b d = t a c d + t a b c
#print axioms closedSX

theorem extendClosedSX (d : ℕ → ℕ → A) : closedSX (extendSX d) := by
  intro a b c e ab bc ce _
  have nb : b ≠ 0 := by omega
  by_cases ha : a = 0
  · simp only [extendSX,if_neg nb,if_pos ha]
    abel
  simp only [extendSX,if_neg nb,if_neg ha]
  abel
#print axioms extendClosedSX

theorem coordinatesSX (t : ℕ → ℕ → ℕ → A) :
    closedSX t ↔ ∀ i j k : ℕ, i < j → j < k → k < 6 →
      t i j k = extendSX (t 0) i j k := by
  constructor
  · intro h i j k ij jk hk
    by_cases e : i = 0
    · subst i
      simp [extendSX]
    rw [extendSX,if_neg e,eq_sub_iff_add_eq]
    exact h 0 i j k (by omega) ij jk hk
  intro h a b c d ab bc cd hd
  rw [h b c d bc cd hd,h a b d ab (by omega) hd,h a c d (by omega) cd hd,
    h a b c ab bc (by omega)]
  exact extendClosedSX _ a b c d ab bc cd hd
#print axioms coordinatesSX

def occursSX (t : ℕ → ℕ → ℕ → A) (v : A) (skipped : ℕ) : Prop :=
  ∃ i j k : ℕ, i < j ∧ j < k ∧ k < 6 ∧ i ≠ skipped ∧ j ≠ skipped ∧ k ≠ skipped ∧ t i j k = v
#print axioms occursSX

def splitSX (H : Set A) (t : ℕ → ℕ → ℕ → A) : Prop :=
  (∀ i j k : ℕ, i < j → j < k → k < 6 → t i j k ∈ H) ∧
  (∀ v ∈ H, occursSX t v 6) ∧ ∀ r : ℕ, r < 6 → ∃ v ∈ H, ¬ occursSX t v r
#print axioms splitSX

theorem classifySX (H : Set A) (t : ℕ → ℕ → ℕ → A) :
    closedSX t ∧ splitSX H t ↔
    ∃ d : ℕ → ℕ → A, splitSX H (extendSX d) ∧
      ∀ i j k : ℕ, i < j → j < k → k < 6 → t i j k = extendSX d i j k := by
  have transport (u v : ℕ → ℕ → ℕ → A)
      (eq : ∀ i j k : ℕ, i < j → j < k → k < 6 → u i j k = v i j k) :
      splitSX H u → splitSX H v := by
    have same (x : A) (r : ℕ) : occursSX u x r ↔ occursSX v x r := by
      constructor
      · rintro ⟨i,j,k,a,b,c,m,n,o,e⟩
        exact ⟨i,j,k,a,b,c,m,n,o,(eq i j k a b c).symm.trans e⟩
      rintro ⟨i,j,k,a,b,c,m,n,o,e⟩
      exact ⟨i,j,k,a,b,c,m,n,o,(eq i j k a b c).trans e⟩
    rintro ⟨hu,full,miss⟩
    refine ⟨fun i j k a b c => ?_,fun x hx => (same x 6).mp (full x hx),?_⟩
    · rw [← eq i j k a b c]
      exact hu i j k a b c
    intro r hr
    obtain ⟨x,hx,no⟩ := miss r hr
    exact ⟨x,hx,fun h => no ((same x r).mpr h)⟩
  constructor
  · rintro ⟨cl,sp⟩
    have eq := (coordinatesSX t).mp cl
    exact ⟨t 0,transport _ _ eq sp,eq⟩
  rintro ⟨d,sp,eq⟩
  refine ⟨?_,transport _ _ (fun i j k a b c => (eq i j k a b c).symm) sp⟩
  intro a b c e ab bc ce he
  rw [eq b c e bc ce he,eq a b e ab (by omega) he,eq a c e (by omega) ce he,
    eq a b c ab bc (by omega)]
  exact extendClosedSX _ a b c e ab bc ce he
#print axioms classifySX

end Coordinates

section Deletion
variable {A : Type*}

/-- One common deletion preserving all phases rules out dispersion. -/
theorem excludeSX (H : Set A) (t : ℕ → ℕ → ℕ → A)
    (r : ℕ) (hr : r < 6) (cover : ∀ v ∈ H, occursSX t v r) : ¬ splitSX H t := by
  intro sp
  obtain ⟨v,hv,miss⟩ := sp.2.2 r hr
  exact miss (cover v hv)
#print axioms excludeSX

theorem disjointSX (H : Set A) (t : ℕ → ℕ → ℕ → A)
    (pair : ∀ v ∈ H, ∃ i j k : ℕ, i < j ∧ j < k ∧ k < 6 ∧ t i j k = v ∧
      occursSX t v i ∧ occursSX t v j ∧ occursSX t v k) : ¬ splitSX H t := by
  apply excludeSX H t 0 (by decide)
  intro v hv
  obtain ⟨i,j,k,ij,jk,hk,e,a,_,_⟩ := pair v hv
  by_cases hi : i = 0
  · exact hi ▸ a
  exact ⟨i,j,k,ij,jk,hk,hi,by omega,by omega,e⟩
#print axioms disjointSX

end Deletion

/-- Two choices of integer representatives for the ordered phases 1,3,4,5,9. -/
def liftSX (mode : Bool) (i : Fin 5) : ℤ :=
  if i.val = 0 then 1 else if i.val = 1 then 3 else
  if i.val = 2 then (if mode then -7 else 4) else
  if i.val = 3 then 5 else if mode then 9 else -2
#print axioms liftSX

theorem residueSX : ∀ mode : Bool, ∀ i : Fin 5,
    liftSX mode i % 11 = liftSX false i % 11 := by decide
#print axioms residueSX

/-- For two normalized central phases every allowed face lifts simultaneously
with a single choice of representatives. No coverage assumption is needed. -/
theorem liftFaceSX : ∀ mode : Bool, ∀ i j k l : Fin 5,
    let a := liftSX mode i
    let b := liftSX mode j
    let c := liftSX mode k
    let d := liftSX mode l
    let z : ℤ := if mode then 5 else 3
    (a+c)%11 = (b+d)%11 →
    (a = c → a = b ∨ a = 1 ∨ a = z) →
    (b = d → b = a ∨ b = 1 ∨ b = z) → a+c = b+d := by decide
#print axioms liftFaceSX

/-- Lexicographic triples on each five-cut restriction, deleting cuts 0 through 5.
These are integer equations only, not a realization by changes of sites. -/
theorem sixTablesSX :
    let F : ℤ → Multiplicative ℤ := Multiplicative.ofAdd
    facesPT (F 1) (F 3) (F (-2)) (F 5) (F (-2)) (F (-2)) (F 3) (F 1) (F 3) (F 5) ∧
    facesPT (F 1) (F 3) (F 1) (F 5) (F 1) (F 1) (F 3) (F 1) (F 3) (F 5) ∧
    facesPT (F 1) (F 1) (F 4) (F 5) (F 1) (F 1) (F 5) (F (-2)) (F (-2)) (F 5) ∧
    facesPT (F 1) (F 1) (F 4) (F 3) (F 1) (F 1) (F 3) (F (-2)) (F (-2)) (F 3) ∧
    facesPT (F 1) (F 1) (F 4) (F 1) (F 1) (F 1) (F 1) (F (-2)) (F (-2)) (F 1) ∧
    facesPT (F 1) (F 1) (F 1) (F 1) (F 3) (F 5) (F 1) (F 3) (F 5) (F 3) := by
  exact ⟨⟨rfl,rfl,rfl,rfl,rfl⟩,
    ⟨rfl,rfl,rfl,rfl,rfl⟩,
    ⟨rfl,rfl,rfl,rfl,rfl⟩,
    ⟨rfl,rfl,rfl,rfl,rfl⟩,
    ⟨rfl,rfl,rfl,rfl,rfl⟩,
    ⟨rfl,rfl,rfl,rfl,rfl⟩⟩
#print axioms sixTablesSX

theorem transportSX {m n : ℕ} {D : Type*} (F : Br m n → D)
    (step : ∀ {a b : Br m n}, Spin161 a b → F a = F b) (x y : Br m n) : F x = F y := by
  have w : Walk161 x y := connected159 (fun {_ _} => Walk161)
    (fun t => .nil t) (fun a => .rev a) (fun a b => .join a b)
    (fun a b => .join (leftWalk161 a _) (rightWalk161 b _)) (fun a b c => .step (.top a b c)) x y
  revert F
  induction w with
  | step s => exact fun _ h => h s
  | nil _ => exact fun _ _ => rfl
  | rev _ ih => exact fun G h => (ih G h).symm
  | join _ _ ih jk => exact fun G h => (ih G h).trans (jk G h)
#print axioms transportSX

local notation "Joint" => joint199

def markSX (x : Obs) {k l m : ℕ} (a : Br x.s k) (b : Br k l) (c : Br l m) (d : Br m x.t) :
    Joint hc f x.le x.root :=
  ⟨based199 hc f x.le x.root a b c d,Subgroup.subset_closure ⟨k,l,m,a,b,c,d,rfl⟩⟩
#print axioms markSX

theorem invariantSX (x : Obs) {k l m : ℕ} (a a' : Br x.s k) (b b' : Br k l)
    (c c' : Br l m) (d d' : Br m x.t) :
    markSX hc f x a b c d = markSX hc f x a' b' c' d' := by
  apply Subtype.ext
  change based199 hc f x.le x.root a b c d = based199 hc f x.le x.root a' b' c' d'
  calc
    _ = based199 hc f x.le x.root a' b c d :=
      transportSX (fun z => based199 hc f x.le x.root z b c d)
        (fun {_ _} s => firstPP hc f x.le x.root _ b c d s) a a'
    _ = based199 hc f x.le x.root a' b' c d :=
      transportSX (fun z => based199 hc f x.le x.root a' z c d)
        (fun {_ _} s => secondPP hc f x.le x.root a' _ c d s) b b'
    _ = based199 hc f x.le x.root a' b' c' d :=
      transportSX (fun z => based199 hc f x.le x.root a' b' z d)
        (fun {_ _} s => thirdPP hc f x.le x.root a' b' _ d s) c c'
    _ = _ := transportSX (fun z => based199 hc f x.le x.root a' b' c' z)
        (fun {_ _} s => fourthPP hc f x.le x.root a' b' c' _ s) d d'
#print axioms invariantSX

theorem coneSX (x : Obs) (low : shorterPB hc f x.s x.t)
    {k l m : ℕ} (a : Br x.s k) (b : Br k l) (c : Br l m) (d : Br m x.t)
    (z : Br (x.s+1) k) :
    markSX hc f x a b c d * markSX hc f x (.tip x.s) z (.fork b c) d =
      markSX hc f x (.tip x.s) (.fork z b) c d * markSX hc f x (.tip x.s) z b (.fork c d) := by
  rw [invariantSX hc f x a (.fork (.tip x.s) z) b b c c d d]
  exact Subtype.ext (boundaryPB hc f x.le x.root (.tip x.s) z b c d low)
#print axioms coneSX

def starSX (x : Obs) : Set (Joint hc f x.le x.root) :=
  {g | ∃ (l m : ℕ) (b : Br (x.s+1) l) (c : Br l m) (d : Br m x.t),
    markSX hc f x (.tip x.s) b c d = g}
#print axioms starSX

theorem subsetSX (x : Obs) : starSX hc f x ⊆ actualPR hc f x := by
  rintro _ ⟨l,m,b,c,d,rfl⟩
  exact ⟨_,l,m,.tip x.s,b,c,d,rfl⟩
#print axioms subsetSX

theorem generateSX (x : Obs) (low : shorterPB hc f x.s x.t)
    (H : Subgroup (Joint hc f x.le x.root)) (hs : starSX hc f x ⊆ H) :
    actualPR hc f x ⊆ H := by
  intro g hg
  obtain ⟨k,l,m,a,b,c,d,e⟩ := hg
  have eq : markSX hc f x a b c d = g := Subtype.ext e
  rw [← eq]
  have ka := span158 a
  by_cases t : k = x.s+1
  · subst k
    rw [invariantSX hc f x a (.tip x.s) b b c c d d]
    exact hs ⟨l,m,b,c,d,rfl⟩
  obtain ⟨z⟩ := (generated158 (x.s+1) k).mpr (by omega)
  have hz : markSX hc f x (.tip x.s) z (.fork b c) d ∈ H := hs ⟨k,m,z,.fork b c,d,rfl⟩
  have hb : markSX hc f x (.tip x.s) (.fork z b) c d ∈ H := hs ⟨l,m,.fork z b,c,d,rfl⟩
  have hd : markSX hc f x (.tip x.s) z b (.fork c d) ∈ H := hs ⟨k,l,z,b,.fork c d,rfl⟩
  have h := H.mul_mem (H.mul_mem hb hd) (H.inv_mem hz)
  rw [← coneSX hc f x low a b c d z,mul_inv_cancel_right] at h
  exact h
#print axioms generateSX

theorem closureSX (x : Obs) (low : shorterPB hc f x.s x.t) :
    Subgroup.closure (starSX hc f x) = Subgroup.closure (actualPR hc f x) := by
  apply le_antisymm
  · rw [Subgroup.closure_le]
    exact fun _ h => Subgroup.subset_closure (subsetSX hc f x h)
  rw [Subgroup.closure_le]
  exact generateSX hc f x low _ Subgroup.subset_closure
#print axioms closureSX

def checkSX (x : Obs) (p : ℕ) : Prop :=
  ∀ g ∈ starSX hc f x, memberPI hc f x p g
#print axioms checkSX

theorem detectSX (x : Obs) (low : shorterPB hc f x.s x.t) (p : ℕ)
    (χ : charsR (Joint hc f x.le x.root) p) (h : focusF hc f x p χ) :
    ∃ g ∈ starSX hc f x, ¬ memberPI hc f x p g := by
  by_contra no
  let H := (spanPR (baseH hc f x) (actualPR hc f x) p).comap (baseH hc f x)
  have sub : starSX hc f x ⊆ H := by
    intro g hg
    by_contra bad
    exact no ⟨g,hg,bad⟩
  exact blockedH hc f x p χ h (solvePI hc f x p _
    (generateSX hc f x low H sub (seedPR hc f x)))
#print axioms detectSX

theorem ruleSX
    (run : ∀ {a b : ℕ}, i ≤ a → b ≤ j → ∀ x : Sample209 hc f a b, scan hc f x = x →
      shorterPB hc f x.s x.t → ∀ p, requestH hc f x p → obstructionPL hc f x p →
      checkSX hc f x p ∨ testPI hc f x p ∨ (p = 11 ∧ (coverPO hc f x ∨ relationPW hc f x ∨ testPB hc f x ∨
        conflictPP hc f x ∨ (¬ exposedPL hc f x ∧ ¬ visiblePL hc f x 11 ∧
          ∃ a b c d e, copiesPT hc f x a b c d e ∧ ∃ u v : Fin 5,
            u ≠ v ∧ stagePO hc f x u.val a ∧ stagePO hc f x v.val b)))) :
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
    rcases run lo hi x h.1 low p t (necessaryPL hc f x p c h) with star|old|⟨rfl,cov|rel|test|conf|extra⟩
    · obtain ⟨g,hg,no⟩ := detectSX hc f x low p c h
      exact no (star g hg)
    · exact excludePI hc f x p c h old
    · exact excludePO hc f x c h cov
    · exact blockedH hc f x 11 c h (rootPW hc f x rel)
    · exact excludePB hc f x low c h test
    · obtain ⟨u,v,m,n,hu,hv,e,ne⟩ := conf
      exact blockedH hc f x 11 c h (mismatchPP hc f x hu hv e ne)
    obtain ⟨no,vis,a₁,b₁,c₁,d₁,e₁,g,u,v,ne,ha,hb⟩ := extra
    exact vis ((detectPL hc f x c h ne ha hb g).resolve_left no)
#print axioms ruleSX

end Compare
end
end KUOS.Architecture.DependentOriginationEtaPrimeSix
