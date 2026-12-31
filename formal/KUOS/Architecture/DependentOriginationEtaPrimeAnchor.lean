import KUOS.Architecture.DependentOriginationEtaPrimeEnds

/-! Finite representatives, rotation cancellation and common endpoint tests.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaPrimeAnchor
open KUOS.Architecture.DependentOriginationEtaPrimeEnds
open KUOS.Architecture.DependentOriginationEtaPrimeSix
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

section Finite
variable {A : Type*} [AddCommGroup A]

def readPA (t : ℕ → ℕ → ℕ → A) (i j : ℕ) : A :=
  if 0 < i ∧ i < j ∧ j < 6 then t 0 i j else 0
#print axioms readPA

def finitePA (d : ℕ → ℕ → A) : Prop :=
  ∀ i j, ¬ (0 < i ∧ i < j ∧ j < 6) → d i j = 0
#print axioms finitePA

theorem boundedPA (t : ℕ → ℕ → ℕ → A) : finitePA (readPA t) := by
  intro i j h
  exact if_neg h
#print axioms boundedPA

theorem roundPA (d : ℕ → ℕ → A) (h : finitePA d) : readPA (extendSX d) = d := by
  funext i j
  by_cases ok : 0 < i ∧ i < j ∧ j < 6
  · rw [readPA,if_pos ok]
    rfl
  rw [readPA,if_neg ok,h i j ok]
#print axioms roundPA

theorem preservePA (t : ℕ → ℕ → ℕ → A) (cl : closedSX t)
    (i j k : ℕ) (a : i < j) (b : j < k) (c : k < 6) :
    t i j k = extendSX (readPA t) i j k := by
  have mj : readPA t j k = t 0 j k := if_pos ⟨by omega,b,c⟩
  by_cases e : i = 0
  · subst i
    exact mj.symm
  have mi : readPA t i j = t 0 i j := if_pos ⟨by omega,a,by omega⟩
  have mk : readPA t i k = t 0 i k := if_pos ⟨by omega,by omega,c⟩
  rw [extendSX,if_neg e,mj,mi,mk,eq_sub_iff_add_eq]
  exact cl 0 i j k (by omega) a b c
#print axioms preservePA

theorem splitPA (H : Set A) (t : ℕ → ℕ → ℕ → A) (cl : closedSX t) :
    splitSX H t ↔ splitSX H (extendSX (readPA t)) := by
  have e := preservePA t cl
  have same (x : A) (r : ℕ) :
      occursSX t x r ↔ occursSX (extendSX (readPA t)) x r := by
    constructor
    · rintro ⟨i,j,k,a,b,c,m,n,o,v⟩
      exact ⟨i,j,k,a,b,c,m,n,o,(e i j k a b c).symm.trans v⟩
    rintro ⟨i,j,k,a,b,c,m,n,o,v⟩
    exact ⟨i,j,k,a,b,c,m,n,o,(e i j k a b c).trans v⟩
  constructor
  · rintro ⟨inside,full,miss⟩
    refine ⟨fun i j k a b c => ?_,fun x hx => (same x 6).mp (full x hx),?_⟩
    · rw [← e i j k a b c]
      exact inside i j k a b c
    intro r hr
    obtain ⟨v,hv,no⟩ := miss r hr
    exact ⟨v,hv,fun h => no ((same v r).mpr h)⟩
  intro sp
  exact ((classifySX H t).mpr ⟨_,sp,e⟩).2
#print axioms splitPA

def bijectionPA (H : Set A) :
    {t : ℕ → ℕ → ℕ → A // closedSX t ∧ splitSX H t ∧ extendSX (readPA t) = t} ≃
    {d : ℕ → ℕ → A // finitePA d ∧ splitSX H (extendSX d)} where
  toFun t := ⟨readPA t.val,boundedPA _,(splitPA H _ t.property.1).mp t.property.2.1⟩
  invFun d := ⟨extendSX d.val,extendClosedSX _,d.property.2,congrArg extendSX (roundPA _ d.property.1)⟩
  left_inv t := Subtype.ext t.property.2.2
  right_inv d := Subtype.ext (roundPA _ d.property.1)
#print axioms bijectionPA

theorem canonicalPA (H : Set A) (t : ℕ → ℕ → ℕ → A) (cl : closedSX t) (sp : splitSX H t) :
    ∃! d, (finitePA d ∧ splitSX H (extendSX d)) ∧
      ∀ i j k, i < j → j < k → k < 6 → t i j k = extendSX d i j k := by
  refine ⟨readPA t,⟨⟨boundedPA _,(splitPA H t cl).mp sp⟩,preservePA t cl⟩,?_⟩
  rintro d ⟨⟨h,_⟩,e⟩
  funext i j
  by_cases ok : 0 < i ∧ i < j ∧ j < 6
  · rw [readPA,if_pos ok,e 0 i j ok.1 ok.2.1 ok.2.2]
    simp [extendSX]
  rw [readPA,if_neg ok,h i j ok]
#print axioms canonicalPA

end Finite

section Links
universe a₀ a₁ a₂
variable {D : Type a₀} [Bicategory.{a₂,a₁} D] {A B C F G I M N : D}
  {p : A ⟶ B} {q : C ⟶ F} {r : G ⟶ I} {s : M ⟶ N}

theorem removePA (a : Link p q) (b : Link q r) :
    linkChain (unshift a) (linkChain a b) = b := by
  obtain ⟨⟨e⟩,⟨f⟩,u⟩ := a
  cases e
  cases f
  obtain ⟨⟨g⟩,⟨h⟩,v⟩ := b
  cases g
  cases h
  change fixed (u.symm ≪≫ u ≪≫ v) = fixed v
  apply congrArg DependentOriginationEtaV149Cells.fixed
  apply Iso.ext
  simp
#print axioms removePA

theorem cancelPA {a : Link p q} {b : Link q r} {c : Link p r}
    (e : c = linkChain a b) : linkChain (unshift a) c = b :=
  (congrArg (linkChain (unshift a)) e).trans (removePA a b)
#print axioms cancelPA

theorem stripPA (a : Link p q) (b : Link s r) (z : Link q r) :
    linkChain (linkChain (unshift a) (linkChain a (linkChain z (unshift b)))) b = z := by
  rw [removePA]
  obtain ⟨⟨e⟩,⟨f⟩,u⟩ := z
  cases e
  cases f
  obtain ⟨⟨g⟩,⟨h⟩,v⟩ := b
  cases g
  cases h
  change fixed ((u ≪≫ v.symm) ≪≫ v) = fixed u
  apply congrArg DependentOriginationEtaV149Cells.fixed
  apply Iso.ext
  simp
#print axioms stripPA

end Links

open KUOS.Architecture.DependentOriginationEtaV147
open KUOS.Architecture.DependentOriginationEtaV148
open KUOS.Architecture.DependentOriginationEtaV148Transfer hiding Change
open KUOS.Architecture.DependentOriginationEtaV149
open KUOS.Architecture.DependentOriginationEtaV150
open KUOS.Architecture.DependentOriginationEtaV151Frames
open KUOS.Architecture.DependentOriginationEtaV152
open KUOS.Architecture.DependentOriginationEtaV153
open KUOS.Architecture.DependentOriginationEtaV154
open KUOS.Architecture.DependentOriginationEtaV155
open KUOS.Architecture.DependentOriginationEtaV156
open KUOS.Architecture.DependentOriginationEtaV157
open KUOS.Architecture.DependentOriginationEtaV189 (turn189)

section Direct
variable {K L M N : Type u} [Category.{u} K] [Category.{u} L] [Category.{u} M] [Category.{u} N]
  {J : GrothendieckTopology K} {T : GrothendieckTopology L}
  {S : GrothendieckTopology M} {R : GrothendieckTopology N}
  {E : Type w} [Bicategory.{u,u} E] (hc : SmallCocomplete.{u} E)
  (f : Change J T E) (g : Change T S E) (h : Change S R E)

theorem swapPA :
    linkChain (linkChain (unshift (linkPair (stripA159 hc f g h) (stripB159 hc f g h)))
      (rotate159 hc f g h)) (linkPair (stripC159 hc f g h) (stripD159 hc f g h)) =
      fixed (swapCell (firstLeg hc h) (thirdLeg hc f g)).symm := by
  unfold rotate159
  exact stripPA _ _ _
#print axioms swapPA

end Direct

section Transport
variable {K : ℕ → Type u} [∀ n, Category.{u} (K n)]
  {J : ∀ n, GrothendieckTopology (K n)}
  {E : Type w} [Bicategory.{u,u} E] (hc : SmallCocomplete.{u} E)
  {i j k l : ℕ}

theorem transportPA (x x' : Bundle159 hc (J i) (J j)) (y y' : Bundle159 hc (J j) (J k))
    (z z' : Bundle159 hc (J k) (J l))
    (ex : x.change = x'.change) (ey : y.change = y'.change) (ez : z.change = z'.change)
    (u : Link x.leg x'.leg) (v : Link y.leg y'.leg) (w : Link z.leg z'.leg) :
    linkChain (unshift (beside161 hc (fuse159 hc x y) (fuse159 hc x' y') z z'
      (congrArg₂ joinSites ex ey) ez (beside161 hc x x' y y' ex ey u v) w))
      (linkChain (turned159 hc x y z)
        (beside161 hc x x' (fuse159 hc y z) (fuse159 hc y' z') ex
          (congrArg₂ joinSites ey ez) u (beside161 hc y y' z z' ey ez v w))) =
      turned159 hc x' y' z' := by
  exact cancelPA (turn189 hc x x' y y' z z' ex ey ez u v w)
#print axioms transportPA

end Transport

section Compare

variable {K : ℕ → Type u} [∀ n, Category.{u} (K n)]
  {J : ∀ n, GrothendieckTopology (K n)}
  {E : Type w} [Bicategory.{u,u} E]
  (hc : SmallCocomplete.{u} E) (f : ∀ n, Change (J n) (J (n+1)) E)
variable {i j : ℕ}
local notation "Br" => DependentOriginationEtaV158.Bracket
set_option backward.isDefEq.respectTransparency true

local notation "Obs" => Sample209 hc f i j


local notation "Joint" => joint199

/-- The innermost cut immediately after the initial tip. -/
def pivotPA (x : Obs) : Set (Joint hc f x.le x.root) :=
  {g | ∃ (m : ℕ) (c : Br (x.s+2) m) (d : Br m x.t), m+1 = x.t ∧
    markSX hc f x (.tip x.s) (.tip (x.s+1)) c d = g}
#print axioms pivotPA

theorem singlePA (x : Obs) (u v : Joint hc f x.le x.root)
    (a : u ∈ pivotPA hc f x) (b : v ∈ pivotPA hc f x) : u = v := by
  obtain ⟨m,c,d,e,rfl⟩ := a
  obtain ⟨n,z,w,g,rfl⟩ := b
  have mn : m = n := by omega
  subst n
  exact invariantSX hc f x _ _ _ _ _ _ _ _
#print axioms singlePA

def testsPA (x : Obs) (H : Subgroup (Joint hc f x.le x.root)) : Prop :=
  pivotPA hc f x ⊆ H ∧
  ∀ {m n : ℕ} (c : Br (x.s+2) m) (z : Br m n) (w : Br n x.t), n+1 = x.t →
    markSX hc f x (.tip x.s) (.tip (x.s+1)) c (.fork z w) /
      markSX hc f x (.fork (.tip x.s) (.tip (x.s+1))) c z w ∈ H
#print axioms testsPA

theorem commonPA (x : Obs) (low : shorterPB hc f x.s x.t)
    (H : Subgroup (Joint hc f x.le x.root)) :
    bothEnds hc f x ⊆ H ↔ testsPA hc f x H := by
  constructor
  · intro all
    constructor
    · rintro _ ⟨m,c,d,e,rfl⟩
      exact all ⟨_,m,.tip (x.s+1),c,d,e,rfl⟩
    intro m n c z w last
    rw [ratioEnds hc f x low (.tip (x.s+1)) c z w]
    exact H.div_mem (all ⟨_,n,.tip (x.s+1),.fork c z,w,last,rfl⟩)
      (all ⟨m,n,.fork (.tip (x.s+1)) c,z,w,last,rfl⟩)
  rintro ⟨base,tests⟩ _ ⟨l,m,b,c,d,last,rfl⟩
  have s := span158 b
  by_cases e : l = x.s+2
  · subst l
    rw [invariantSX hc f x (.tip x.s) (.tip x.s) b (.tip (x.s+1)) c c d d]
    exact base ⟨m,c,d,last,rfl⟩
  obtain ⟨a⟩ := (generated158 (x.s+2) l).mpr (by omega)
  have h := tests a c d last
  rw [ratioEnds hc f x low (.tip (x.s+1)) a c d] at h
  have hp : markSX hc f x (.tip x.s) (.tip (x.s+1)) (.fork a c) d ∈ H :=
    base ⟨m,.fork a c,d,last,rfl⟩
  have out := H.mul_mem (H.inv_mem h) hp
  rw [inv_div,div_mul_cancel] at out
  rw [invariantSX hc f x (.tip x.s) (.tip x.s) b (.fork (.tip (x.s+1)) a) c c d d]
  exact out
#print axioms commonPA

theorem obstructionPA (x : Obs) (low : shorterPB hc f x.s x.t)
    (H : Subgroup (Joint hc f x.le x.root)) (base : pivotPA hc f x ⊆ H)
    (g : Joint hc f x.le x.root) (hg : g ∈ bothEnds hc f x) (bad : g ∉ H) :
    ∃ (m n : ℕ) (c : Br (x.s+2) m) (z : Br m n) (w : Br n x.t), n+1 = x.t ∧
      markSX hc f x (.tip x.s) (.tip (x.s+1)) c (.fork z w) /
        markSX hc f x (.fork (.tip x.s) (.tip (x.s+1))) c z w ∉ H := by
  by_contra no
  apply bad
  refine (commonPA hc f x low H).mpr ?_ hg
  refine ⟨base,?_⟩
  intro m n c z w last
  by_contra miss
  exact no ⟨m,n,c,z,w,last,miss⟩
#print axioms obstructionPA

def selectPA (x : Obs) (H : Subgroup (Joint hc f x.le x.root)) : Prop :=
  testsPA hc f x H ∧
  ∀ {l m n : ℕ} (b : Br (x.s+1) l) (c : Br l m) (z : Br m n) (w : Br n x.t),
    n+1 = x.t →
    markSX hc f x (.tip x.s) b c (.fork z w) ∈ H ∨
    markSX hc f x (.fork (.tip x.s) b) c z w ∈ H
#print axioms selectPA

theorem selectIffPA (x : Obs) (low : shorterPB hc f x.s x.t)
    (H : Subgroup (Joint hc f x.le x.root)) :
    selectPA hc f x H ↔ actualPR hc f x ⊆ H := by
  unfold selectPA
  rw [← reduceEnds hc f x low H,adaptiveEnds,commonPA hc f x low H]
#print axioms selectIffPA

theorem rulePA
    (run : ∀ {a b : ℕ}, i ≤ a → b ≤ j → ∀ x : Sample209 hc f a b, scan hc f x = x →
      shorterPB hc f x.s x.t → ∀ p, requestH hc f x p → obstructionPL hc f x p →
      selectPA hc f x ((spanPR (baseH hc f x) (actualPR hc f x) p).comap (baseH hc f x)) ∨ testPI hc f x p ∨ (p = 11 ∧ (coverPO hc f x ∨ relationPW hc f x ∨ testPB hc f x ∨
        conflictPP hc f x ∨ (¬ exposedPL hc f x ∧ ¬ visiblePL hc f x 11 ∧
          ∃ a b c d e, copiesPT hc f x a b c d e ∧ ∃ u v : Fin 5,
            u ≠ v ∧ stagePO hc f x u.val a ∧ stagePO hc f x v.val b)))) :
    rulePB hc f i j := by
  apply ruleEnds hc f
  intro a b lo hi x fixed low p req obs
  rcases run lo hi x fixed low p req obs with ha|other
  · left
    exact (reduceEnds hc f x low _).mpr ((selectIffPA hc f x low _).mp ha)
  exact Or.inr other
#print axioms rulePA

end Compare
end
end KUOS.Architecture.DependentOriginationEtaPrimeAnchor
