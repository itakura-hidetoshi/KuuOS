import KUOS.Architecture.DependentOriginationEtaPrimeMiddle

/-! Detection on terminal intervals and phase masks after deletion.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaPrimeSuffix
open KUOS.Architecture.DependentOriginationEtaPrimeMiddle
open KUOS.Architecture.DependentOriginationEtaV194 (detect194 kill194 site194 empty194)
open KUOS.Architecture.DependentOriginationEtaV190 (exact190)
open KUOS.Architecture.DependentOriginationEtaPrimeAnchor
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

section Masks

def facesSU (t : ℕ → ℕ → ℕ → ZMod 11) (r : ℕ) : List (ZMod 11) :=
  (List.range 6).flatMap fun k => (List.range k).flatMap fun j =>
    (List.range j).flatMap fun i =>
      if i ≠ r ∧ j ≠ r ∧ k ≠ r then [t i j k] else []
#print axioms facesSU

theorem memberSU (t : ℕ → ℕ → ℕ → ZMod 11) (r : ℕ) (v : ZMod 11) :
    v ∈ facesSU t r ↔ occursSX t v r := by
  simp only [facesSU,List.mem_flatMap,List.mem_range]
  constructor
  · rintro ⟨k,hk,j,jk,i,ij,h⟩
    split at h
    · rename_i he
      exact ⟨i,j,k,ij,jk,hk,he.1,he.2.1,he.2.2,(List.mem_singleton.mp h).symm⟩
    simp at h
  rintro ⟨i,j,k,ij,jk,hk,a,b,c,rfl⟩
  exact ⟨k,hk,j,jk,i,ij,by rw [if_pos ⟨a,b,c⟩]; simp⟩
#print axioms memberSU

def maskSU (xs : List (ZMod 11)) : ℕ :=
  xs.foldr (fun v m => (2 ^ v.val) ||| m) 0
#print axioms maskSU

theorem hitSU (xs : List (ZMod 11)) (v : ZMod 11) :
    (maskSU xs).testBit v.val = true ↔ v ∈ xs := by
  have bit : ∀ a b : Fin 11, Nat.testBit (2 ^ a.val) b.val = true ↔ b.val = a.val := by decide
  induction xs with
  | nil => simp [maskSU]
  | cons a xs ih =>
    change Nat.testBit ((2 ^ a.val) ||| maskSU xs) v.val = true ↔ _
    rw [Nat.testBit_or,Bool.or_eq_true,List.mem_cons]
    refine or_congr ?_ ih
    have e : Nat.testBit (2 ^ a.val) v.val = true ↔ v.val = a.val :=
      bit ⟨a.val,ZMod.val_lt a⟩ ⟨v.val,ZMod.val_lt v⟩
    refine e.trans ⟨?_,fun h => congrArg (fun z : ZMod 11 => z.val) h⟩
    intro h
    simpa only [ZMod.natCast_zmod_val] using congrArg (fun n : ℕ => (n : ZMod 11)) h
#print axioms hitSU

def fullSU (m : ℕ) : Prop :=
  ∀ v : ZMod 11, ((570 >>> v.val) &&& 1 : ℕ) ≠ 0 → m.testBit v.val = true
#print axioms fullSU

theorem coverSU (t : ℕ → ℕ → ℕ → ZMod 11) (r : ℕ) :
    fullSU (maskSU (facesSU t r)) ↔ ∀ v : ZMod 11, phasePM v.val → occursSX t v r := by
  unfold fullSU
  simp only [bitPM _ (ZMod.val_lt _),hitSU,memberSU]
#print axioms coverSU

theorem splitSU (t : ℕ → ℕ → ℕ → ZMod 11) :
    splitSX {v : ZMod 11 | phasePM v.val} t ↔
    (∀ i j k, i < j → j < k → k < 6 → phasePM (t i j k).val) ∧
    fullSU (maskSU (facesSU t 6)) ∧ ∀ r, r < 6 → ¬ fullSU (maskSU (facesSU t r)) := by
  simp only [splitSX,Set.mem_setOf_eq,coverSU]
  constructor
  · rintro ⟨a,b,c⟩
    refine ⟨a,b,?_⟩
    intro r hr all
    obtain ⟨v,hv,miss⟩ := c r hr
    exact miss (all v hv)
  rintro ⟨a,b,c⟩
  refine ⟨a,b,?_⟩
  intro r hr
  by_contra! all
  exact c r hr all
#print axioms splitSU

end Masks

section Sites
variable {K L M : Type u} [Category.{u} K] [Category.{u} L] [Category.{u} M]
  {J : GrothendieckTopology K} {T : GrothendieckTopology L}
  {S : GrothendieckTopology M} {E : Type w} [Bicategory.{u,u} E]

theorem imageSU (a : Change J S E) (b : Change T S E)
    (sub : ∀ x, ∃ y, b.val.obj y = a.val.obj x) (ok : detect194 b) : detect194 a := by
  intro Y x
  obtain ⟨y,eq⟩ := sub x
  rw [← eq]
  intro z test
  apply ok Y y z
  intro X g rigid
  apply test X g
  intro j
  obtain ⟨k,e⟩ := sub j
  rw [← e]
  exact rigid k
#print axioms imageSU

theorem joinSU (a : Change J T E) (b : Change T S E) (ok : detect194 b) :
    detect194 (joinSites a b) :=
  imageSU _ b (fun x => ⟨a.val.obj x,rfl⟩) ok
#print axioms joinSU

end Sites

section Compare

variable {K : ℕ → Type u} [∀ n, Category.{u} (K n)]
  {J : ∀ n, GrothendieckTopology (K n)}
  {E : Type w} [Bicategory.{u,u} E]
  (hc : SmallCocomplete.{u} E) (f : ∀ n, Change (J n) (J (n+1)) E)
variable {i j : ℕ}
local notation "Br" => DependentOriginationEtaV158.Bracket
set_option backward.isDefEq.respectTransparency true

local notation "Obs" => Sample209 hc f i j


variable {k l m : ℕ}
local notation "Joint" => joint199

theorem restrictSU (h : i ≤ j) (e : j < k)
    (ok : detect194 (prefix158 (site158 f) j k e.le)) :
    detect194 (prefix158 (site158 f) i k (h.trans e.le)) := by
  obtain ⟨p⟩ := (generated158 j k).mpr e
  have eq := extend158 (site158 f) p h
  rw [normal158] at eq
  rw [← eq]
  exact joinSU _ _ ok
#print axioms restrictSU

def windowsSU (i j : ℕ) : Prop :=
  ∀ s, i ≤ s → s+4 ≤ j → detect194 (prefix158 (site158 f) s (s+4) (by omega))
#print axioms windowsSU

theorem rangeSU : windowsSU f i j ↔
    ∀ a b, i ≤ a → b ≤ j → ∀ _h : a+4 ≤ b,
      detect194 (prefix158 (site158 f) a b (by omega)) := by
  constructor
  · intro run a b lo hi len
    obtain ⟨s,rfl⟩ : ∃ s, b = s+4 := ⟨b-4,by omega⟩
    exact restrictSU f (show a ≤ s by omega) (by omega) (run s (by omega) hi)
  intro run s lo hi
  exact run s (s+4) lo hi le_rfl
#print axioms rangeSU

theorem lastSU (run : ∀ s, i ≤ s → s+4 ≤ j → detect194 (f (s+3))) :
    windowsSU f i j := by
  intro s lo hi
  have eq := extend158 (site158 f) (.tip (s+3)) (show s ≤ s+3 by omega)
  rw [← eq]
  exact joinSU _ (f (s+3)) (run s lo hi)
#print axioms lastSU

theorem boundarySU (run : ∀ s, i ≤ s → s+4 ≤ j → ∀ x,
    (⊥ : Sieve ((f (s+3)).val.obj x).as.unop.unop) ∈
      J (s+4) ((f (s+3)).val.obj x).as.unop.unop) : windowsSU f i j :=
  lastSU f (fun s lo hi => empty194 _ (run s lo hi))
#print axioms boundarySU

theorem fourSU (run : windowsSU f i j) {a b c d e : ℕ} (lo : i ≤ a) (hi : e ≤ j)
    (p : Br a b) (q : Br b c) (s : Br c d) (t : Br d e) (h : a ≤ e) :
    detect194 (prefix158 (site158 f) a e h) := by
  have A := span158 p
  have B := span158 q
  have C := span158 s
  have D := span158 t
  exact (rangeSU f).mp run a e lo hi (by omega)
#print axioms fourSU

theorem middleSU (run : windowsSU f i j) {a b c d e : ℕ} (lo : i ≤ a) (hi : e ≤ j)
    (p : Br a b) (q : Br b c) (s : Br c d) (t : Br d e) (h : a ≤ e) :
    middlePM hc f p q s t h = requiredPM hc f p q s t h := by
  let r := DependentOriginationEtaV158.Bracket.fork (.fork (.fork p q) s) t
  exact (equalPM hc f p q s t h r).mp ((readPM hc f p q s t h r).mpr
    (sitePM hc f p q s t h (fourSU f run lo hi p q s t h)))
#print axioms middleSU

theorem markSU (run : windowsSU f i j) (x : Obs)
    (a : Br x.s k) (b : Br k l) (c : Br l m) (d : Br m x.t) :
    markSX hc f x a b c d = 1 :=
  Subtype.ext ((equalPM hc f a b c d x.le x.root).mpr
    (middleSU hc f run x.lo x.hi a b c d x.le))
#print axioms markSU

theorem pivotSU (run : windowsSU f i j) (x : Obs) :
    ∀ g ∈ pivotPA hc f x, g = 1 := by
  rintro _ ⟨n,s,t,_,rfl⟩
  exact markSU hc f run x (.tip x.s) (.tip (x.s+1)) s t
#print axioms pivotSU

theorem pointSU (run : windowsSU f i j) (x : Obs) : pointPM hc f x := by
  apply (fixedPM hc f x).mpr
  intro g hg
  rw [pivotSU hc f run x g hg]
  exact Subgroup.one_mem _
#print axioms pointSU

theorem planSU (run : windowsSU f i j) (x : Obs)
    (H : Subgroup (Joint hc f x.le x.root)) : planPM hc f x H := by
  refine ⟨pointSU hc f run x,?_,?_⟩
  · intro m n c z w _
    rw [markSU hc f run x,markSU hc f run x,div_one]
    exact H.one_mem
  intro l m n b c z w _
  left
  rw [markSU hc f run x]
  exact H.one_mem
#print axioms planSU

theorem ruleSU (run : windowsSU f i j) : rulePB hc f i j := by
  apply (exactPP hc f).mpr
  intro a b c d e lo hi p q s t
  have h := (span158 (DependentOriginationEtaV158.Bracket.fork (.fork (.fork p q) s) t)).le
  exact (exact190 hc f p q s t).mpr
    (kill194 hc f p q s t h (fourSU f run lo hi p q s t h)).1
#print axioms ruleSU

theorem shortSU (h : j < i+4) : rulePB hc f i j :=
  ruleSU hc f (by intro s lo hi; omega)
#print axioms shortSU

theorem failureSU (bad : ¬ rulePB hc f i j) :
    ∃ s, i ≤ s ∧ s+4 ≤ j ∧ ¬ detect194 (prefix158 (site158 f) s (s+4) (by omega)) := by
  by_contra! no
  exact bad (ruleSU hc f no)
#print axioms failureSU

end Compare

section Targets
variable {K : ℕ → Type u} [∀ n, Category.{u} (K n)]
  {J : ∀ n, GrothendieckTopology (K n)}
  (hc : SmallCocomplete.{u} Cat.{u,u}) (f : ∀ n, Change (J n) (J (n+1)) Cat.{u,u})
  {i j : ℕ}

theorem targetsSU
    (hi : ∀ s, i ≤ s → s+4 ≤ j → ∀ {X Y : K (s+4)} (g : X ⟶ Y), IsIso g) :
    rulePB hc f i j :=
  ruleSU hc f (lastSU f (fun s lo up => site194 _ (hi s lo up)))
#print axioms targetsSU

end Targets
end
end KUOS.Architecture.DependentOriginationEtaPrimeSuffix
