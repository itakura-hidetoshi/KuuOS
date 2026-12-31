import KUOS.Architecture.DependentOriginationEtaPrimeSix

/-! Opposite cuts and the normalized six-cut census.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaPrimeEnds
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

section Compare

variable {K : ℕ → Type u} [∀ n, Category.{u} (K n)]
  {J : ∀ n, GrothendieckTopology (K n)}
  {E : Type w} [Bicategory.{u,u} E]
  (hc : SmallCocomplete.{u} E) (f : ∀ n, Change (J n) (J (n+1)) E)
variable {i j : ℕ}
local notation "Br" => DependentOriginationEtaV158.Bracket
set_option backward.isDefEq.respectTransparency true

local notation "Obs" => Sample209 hc f i j


/-- One branch for each phase, with no ordering or reflection quotient. -/
def sumEnds (F : ℕ → ℕ) : ℕ := F 1 + F 3 + F 4 + F 5 + F 9
#print axioms sumEnds

def centerEnds (a b c d : ℕ) : ℕ :=
  if a = b then 0 else if a = c then 1 <<< a else if b = d then 1 <<< b else 0
#print axioms centerEnds

/-- Base 10^7 bins: concentrated, one center, ratios 3 or 4, ratios 5 or 9,
and an explicit error bin. Even the unpruned normalized tree has only 5^9 leaves.
Bit mask 570 represents residues 1,3,4,5,9. -/
def binsEnds (m : ℕ) : ℕ :=
  if m = 2 ∨ m = 8 ∨ m = 16 ∨ m = 32 ∨ m = 512 then 10000000
  else if m = 10 ∨ m = 520 ∨ m = 18 ∨ m = 48 ∨ m = 544 then 10000000^2
  else if m = 34 ∨ m = 24 ∨ m = 528 ∨ m = 40 ∨ m = 514 then 10000000^3
  else 10000000^4
#print axioms binsEnds

/-- Coordinates are t(0,j,k). Each new triangle is checked as soon as its
last edge is assigned. No table is discarded for failing a center test. -/
def branchEnds (t013 t023 : ℕ) : ℕ :=
  let t012 : ℕ := 1
  let t123 := (t023 + t012 + 11 - t013) % 11
  if ((570 >>> t123) &&& 1) = 0 then 0 else
  sumEnds (fun t014 =>
    sumEnds (fun t024 =>
      let t124 := (t024 + t012 + 11 - t014) % 11
      if ((570 >>> t124) &&& 1) = 0 then 0 else
      sumEnds (fun t034 =>
        let t134 := (t034 + t013 + 11 - t014) % 11
        if ((570 >>> t134) &&& 1) = 0 then 0 else
        let t234 := (t034 + t023 + 11 - t024) % 11
        if ((570 >>> t234) &&& 1) = 0 then 0 else
        sumEnds (fun t015 =>
          sumEnds (fun t025 =>
            let t125 := (t025 + t012 + 11 - t015) % 11
            if ((570 >>> t125) &&& 1) = 0 then 0 else
            sumEnds (fun t035 =>
              let t135 := (t035 + t013 + 11 - t015) % 11
              if ((570 >>> t135) &&& 1) = 0 then 0 else
              let t235 := (t035 + t023 + 11 - t025) % 11
              if ((570 >>> t235) &&& 1) = 0 then 0 else
              sumEnds (fun t045 =>
                let t145 := (t045 + t014 + 11 - t015) % 11
                if ((570 >>> t145) &&& 1) = 0 then 0 else
                let t245 := (t045 + t024 + 11 - t025) % 11
                if ((570 >>> t245) &&& 1) = 0 then 0 else
                let t345 := (t045 + t034 + 11 - t035) % 11
                if ((570 >>> t345) &&& 1) = 0 then 0 else
                let m012 := (1 : ℕ) <<< t012
                let m013 := (1 : ℕ) <<< t013
                let m023 := (1 : ℕ) <<< t023
                let m123 := (1 : ℕ) <<< t123
                let m014 := (1 : ℕ) <<< t014
                let m024 := (1 : ℕ) <<< t024
                let m124 := (1 : ℕ) <<< t124
                let m034 := (1 : ℕ) <<< t034
                let m134 := (1 : ℕ) <<< t134
                let m234 := (1 : ℕ) <<< t234
                let m015 := (1 : ℕ) <<< t015
                let m025 := (1 : ℕ) <<< t025
                let m125 := (1 : ℕ) <<< t125
                let m035 := (1 : ℕ) <<< t035
                let m135 := (1 : ℕ) <<< t135
                let m235 := (1 : ℕ) <<< t235
                let m045 := (1 : ℕ) <<< t045
                let m145 := (1 : ℕ) <<< t145
                let m245 := (1 : ℕ) <<< t245
                let m345 := (1 : ℕ) <<< t345
                if (m012 ||| m013 ||| m023 ||| m123 ||| m014 ||| m024 ||| m124 ||| m034 ||| m134 ||| m234 ||| m015 ||| m025 ||| m125 ||| m035 ||| m135 ||| m235 ||| m045 ||| m145 ||| m245 ||| m345) ≠ 570 then 0 else
                if (m123 ||| m124 ||| m134 ||| m234 ||| m125 ||| m135 ||| m235 ||| m145 ||| m245 ||| m345) = 570 then 1 else
                if (m023 ||| m024 ||| m034 ||| m234 ||| m025 ||| m035 ||| m235 ||| m045 ||| m245 ||| m345) = 570 then 1 else
                if (m013 ||| m014 ||| m034 ||| m134 ||| m015 ||| m035 ||| m135 ||| m045 ||| m145 ||| m345) = 570 then 1 else
                if (m012 ||| m014 ||| m024 ||| m124 ||| m015 ||| m025 ||| m125 ||| m045 ||| m145 ||| m245) = 570 then 1 else
                if (m012 ||| m013 ||| m023 ||| m123 ||| m015 ||| m025 ||| m125 ||| m035 ||| m135 ||| m235) = 570 then 1 else
                if (m012 ||| m013 ||| m023 ||| m123 ||| m014 ||| m024 ||| m124 ||| m034 ||| m134 ||| m234) = 570 then 1 else
                binsEnds (centerEnds t123 t023 t013 t012 |||
                  centerEnds t124 t024 t014 t012 |||
                  centerEnds t134 t034 t014 t013 |||
                  centerEnds t234 t034 t024 t023 |||
                  centerEnds t234 t134 t124 t123 |||
                  centerEnds t125 t025 t015 t012 |||
                  centerEnds t135 t035 t015 t013 |||
                  centerEnds t235 t035 t025 t023 |||
                  centerEnds t235 t135 t125 t123 |||
                  centerEnds t145 t045 t015 t014 |||
                  centerEnds t245 t045 t025 t024 |||
                  centerEnds t245 t145 t125 t124 |||
                  centerEnds t345 t045 t035 t034 |||
                  centerEnds t345 t145 t135 t134 |||
                  centerEnds t345 t245 t235 t234))))))))
#print axioms branchEnds

def censusEnds : ℕ := sumEnds (fun b => sumEnds (branchEnds b))
#print axioms censusEnds

set_option maxHeartbeats 50000000 in
theorem countEnds : censusEnds =
    66 + 168 * 10000000 + 96 * 10000000^2 + 60 * 10000000^3 := by decide +kernel
#print axioms countEnds

theorem scaleEnds : 5 * censusEnds =
    330 + 840 * 10000000 + 480 * 10000000^2 + 300 * 10000000^3 := by
  exact (congrArg (fun n : ℕ => 5*n) countEnds).trans (by decide)
#print axioms scaleEnds

local notation "Joint" => joint199

def lastEnds (x : Obs) : Set (Joint hc f x.le x.root) :=
  {g | ∃ (k l m : ℕ) (a : Br x.s k) (b : Br k l) (c : Br l m) (d : Br m x.t),
    m+1 = x.t ∧ markSX hc f x a b c d = g}
#print axioms lastEnds

def bothEnds (x : Obs) : Set (Joint hc f x.le x.root) :=
  {g | ∃ (l m : ℕ) (b : Br (x.s+1) l) (c : Br l m) (d : Br m x.t),
    m+1 = x.t ∧ markSX hc f x (.tip x.s) b c d = g}
#print axioms bothEnds

theorem subsetEnds (x : Obs) : lastEnds hc f x ⊆ actualPR hc f x := by
  rintro _ ⟨k,l,m,a,b,c,d,_,rfl⟩
  exact ⟨k,l,m,a,b,c,d,rfl⟩
#print axioms subsetEnds

theorem jointEnds (x : Obs) : bothEnds hc f x ⊆ starSX hc f x ∩ lastEnds hc f x := by
  rintro _ ⟨l,m,b,c,d,e,rfl⟩
  exact ⟨⟨l,m,b,c,d,rfl⟩,⟨_,l,m,.tip x.s,b,c,d,e,rfl⟩⟩
#print axioms jointEnds

theorem backEnds (x : Obs) (low : shorterPB hc f x.s x.t)
    {k l m n : ℕ} (a : Br x.s k) (b : Br k l) (c : Br l m) (d : Br m x.t)
    (z : Br m n) (w : Br n x.t) :
    markSX hc f x (.fork a b) c z w * markSX hc f x a b (.fork c z) w =
      markSX hc f x a (.fork b c) z w * markSX hc f x a b c d := by
  rw [invariantSX hc f x a a b b c c d (.fork z w)]
  exact Subtype.ext (boundaryPB hc f x.le x.root a b c z w low)
#print axioms backEnds

theorem generateEnds (x : Obs) (low : shorterPB hc f x.s x.t)
    (H : Subgroup (Joint hc f x.le x.root)) (hs : lastEnds hc f x ⊆ H) :
    actualPR hc f x ⊆ H := by
  intro g hg
  obtain ⟨k,l,m,a,b,c,d,e⟩ := hg
  have eq : markSX hc f x a b c d = g := Subtype.ext e
  by_cases t : m+1 = x.t
  · exact hs ⟨k,l,m,a,b,c,d,t,eq⟩
  have md := span158 d
  obtain ⟨z⟩ := (generated158 m (x.t-1)).mpr (by omega)
  obtain ⟨w⟩ := (generated158 (x.t-1) x.t).mpr (by omega)
  have last : x.t-1+1 = x.t := by omega
  have ha : markSX hc f x (.fork a b) c z w ∈ H := hs ⟨l,m,x.t-1,.fork a b,c,z,w,last,rfl⟩
  have hb : markSX hc f x a b (.fork c z) w ∈ H := hs ⟨k,l,x.t-1,a,b,.fork c z,w,last,rfl⟩
  have hd : markSX hc f x a (.fork b c) z w ∈ H := hs ⟨k,m,x.t-1,a,.fork b c,z,w,last,rfl⟩
  have h := H.mul_mem (H.inv_mem hd) (H.mul_mem ha hb)
  rw [backEnds hc f x low a b c d z w,inv_mul_cancel_left,eq] at h
  exact h
#print axioms generateEnds

theorem equalEnds (x : Obs) (low : shorterPB hc f x.s x.t) :
    Subgroup.closure (lastEnds hc f x) = Subgroup.closure (starSX hc f x) := by
  rw [closureSX hc f x low]
  apply le_antisymm
  · rw [Subgroup.closure_le]
    exact fun _ h => Subgroup.subset_closure (subsetEnds hc f x h)
  rw [Subgroup.closure_le]
  exact generateEnds hc f x low _ Subgroup.subset_closure
#print axioms equalEnds

theorem meetEnds (x : Obs) (low : shorterPB hc f x.s x.t) :
    Subgroup.closure (starSX hc f x) ⊓ Subgroup.closure (lastEnds hc f x) =
      Subgroup.closure (actualPR hc f x) := by
  rw [equalEnds hc f x low,inf_idem,closureSX hc f x low]
#print axioms meetEnds

section Algebra
variable {A : Type*} [Group A]

theorem exchangeEnds (H : Subgroup A) {a b c d : A}
    (e : a*b = c*d) (hb : b ∈ H) (hc : c ∈ H) : a ∈ H ↔ d ∈ H := by
  constructor
  · intro ha
    have h := H.mul_mem (H.inv_mem hc) (H.mul_mem ha hb)
    rwa [e,inv_mul_cancel_left] at h
  intro hd
  have h := H.mul_mem (H.mul_mem hc hd) (H.inv_mem hb)
  rwa [← e,mul_inv_cancel_right] at h
#print axioms exchangeEnds

theorem differenceEnds (ab : ∀ a b : A, a*b = b*a) {a b c d : A}
    (e : a*b = c*d) : d/a = b/c := by
  letI : CommGroup A := { (inferInstance : Group A) with mul_comm := ab }
  rw [div_eq_div_iff_mul_eq_mul,mul_comm d c,← e,mul_comm a b]
#print axioms differenceEnds

end Algebra

/-- The test may choose either endpoint separately for every pair of inner cuts. -/
def adaptiveEnds (x : Obs) (H : Subgroup (Joint hc f x.le x.root)) : Prop :=
  bothEnds hc f x ⊆ H ∧
  ∀ {l m n : ℕ} (b : Br (x.s+1) l) (c : Br l m) (z : Br m n) (w : Br n x.t),
    n+1 = x.t →
    markSX hc f x (.tip x.s) b c (.fork z w) ∈ H ∨
    markSX hc f x (.fork (.tip x.s) b) c z w ∈ H
#print axioms adaptiveEnds

theorem reduceEnds (x : Obs) (low : shorterPB hc f x.s x.t)
    (H : Subgroup (Joint hc f x.le x.root)) :
    adaptiveEnds hc f x H ↔ actualPR hc f x ⊆ H := by
  constructor
  · rintro ⟨shared,choose⟩
    apply generateSX hc f x low H
    rintro _ ⟨l,m,b,c,d,rfl⟩
    by_cases t : m+1 = x.t
    · exact shared ⟨l,m,b,c,d,t,rfl⟩
    have md := span158 d
    obtain ⟨z⟩ := (generated158 m (x.t-1)).mpr (by omega)
    obtain ⟨w⟩ := (generated158 (x.t-1) x.t).mpr (by omega)
    have last : x.t-1+1 = x.t := by omega
    have hb : markSX hc f x (.tip x.s) b (.fork c z) w ∈ H :=
      shared ⟨l,_,b,.fork c z,w,last,rfl⟩
    have hc' : markSX hc f x (.tip x.s) (.fork b c) z w ∈ H :=
      shared ⟨m,_,.fork b c,z,w,last,rfl⟩
    rw [invariantSX hc f x (.tip x.s) (.tip x.s) b b c c d (.fork z w)]
    rcases choose b c z w last with left|right
    · exact left
    exact (exchangeEnds H (backEnds hc f x low (.tip x.s) b c (.fork z w) z w) hb hc').mp right
  intro all
  refine ⟨fun _ h => all (subsetSX hc f x (jointEnds hc f x h).1),?_⟩
  intro l m n b c z w _
  exact Or.inl (all (subsetSX hc f x ⟨l,m,b,c,.fork z w,rfl⟩))
#print axioms reduceEnds

theorem ratioEnds (x : Obs) (low : shorterPB hc f x.s x.t)
    {l m n : ℕ} (b : Br (x.s+1) l) (c : Br l m) (z : Br m n) (w : Br n x.t) :
    markSX hc f x (.tip x.s) b c (.fork z w) / markSX hc f x (.fork (.tip x.s) b) c z w =
    markSX hc f x (.tip x.s) b (.fork c z) w / markSX hc f x (.tip x.s) (.fork b c) z w :=
  differenceEnds (commH hc f x) (backEnds hc f x low (.tip x.s) b c (.fork z w) z w)
#print axioms ratioEnds

theorem witnessEnds (x : Obs) (low : shorterPB hc f x.s x.t)
    (p : ℕ) (χ : charsR (Joint hc f x.le x.root) p) (h : focusF hc f x p χ) :
    (∃ g ∈ bothEnds hc f x, ¬ memberPI hc f x p g) ∨
    ∃ (l m n : ℕ) (b : Br (x.s+1) l) (c : Br l m) (z : Br m n) (w : Br n x.t),
      n+1 = x.t ∧
      ¬ memberPI hc f x p (markSX hc f x (.tip x.s) b c (.fork z w)) ∧
      ¬ memberPI hc f x p (markSX hc f x (.fork (.tip x.s) b) c z w) := by
  by_contra no
  let H := (spanPR (baseH hc f x) (actualPR hc f x) p).comap (baseH hc f x)
  have key : adaptiveEnds hc f x H := by
    constructor
    · intro g hg
      by_contra bad
      exact no (.inl ⟨g,hg,bad⟩)
    intro l m n b c z w last
    by_contra bad
    exact no (.inr ⟨l,m,n,b,c,z,w,last,fun u => bad (.inl u),fun u => bad (.inr u)⟩)
  obtain ⟨g,hg,ng⟩ := detectSX hc f x low p χ h
  exact ng ((reduceEnds hc f x low H).mp key (subsetSX hc f x hg))
#print axioms witnessEnds

theorem ruleEnds
    (run : ∀ {a b : ℕ}, i ≤ a → b ≤ j → ∀ x : Sample209 hc f a b, scan hc f x = x →
      shorterPB hc f x.s x.t → ∀ p, requestH hc f x p → obstructionPL hc f x p →
      adaptiveEnds hc f x ((spanPR (baseH hc f x) (actualPR hc f x) p).comap (baseH hc f x)) ∨ testPI hc f x p ∨ (p = 11 ∧ (coverPO hc f x ∨ relationPW hc f x ∨ testPB hc f x ∨
        conflictPP hc f x ∨ (¬ exposedPL hc f x ∧ ¬ visiblePL hc f x 11 ∧
          ∃ a b c d e, copiesPT hc f x a b c d e ∧ ∃ u v : Fin 5,
            u ≠ v ∧ stagePO hc f x u.val a ∧ stagePO hc f x v.val b)))) :
    rulePB hc f i j := by
  apply ruleSX hc f
  intro a b lo hi x fixed low p req obs
  rcases run lo hi x fixed low p req obs with ha|other
  · left
    intro g hg
    exact (reduceEnds hc f x low _).mp ha (subsetSX hc f x hg)
  exact Or.inr other
#print axioms ruleEnds

end Compare
end
end KUOS.Architecture.DependentOriginationEtaPrimeEnds
