import KUOS.Architecture.DependentOriginationEtaPrimeAnchor

/-! Central exchange in the pentagon and the anchored generator.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaPrimeMiddle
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

section Mask

def phasePM (a : ℕ) : Prop := a = 1 ∨ a = 3 ∨ a = 4 ∨ a = 5 ∨ a = 9
#print axioms phasePM

theorem bitPM (n : ℕ) (hn : n < 11) : ((570 >>> n) &&& 1 : ℕ) ≠ 0 ↔ phasePM n := by
  have all : ∀ i : Fin 11, ((570 >>> i.val) &&& 1 : ℕ) ≠ 0 ↔
      i.val = 1 ∨ i.val = 3 ∨ i.val = 4 ∨ i.val = 5 ∨ i.val = 9 := by decide
  exact all ⟨n,hn⟩
#print axioms bitPM

theorem residuePM (a b c : ZMod 11) :
    (a + b - c).val = (a.val + b.val + 11 - c.val) % 11 := by
  have all : ∀ i j k : Fin 11,
      ((i.val : ZMod 11) + (j.val : ZMod 11) - (k.val : ZMod 11)).val =
        (i.val + j.val + 11 - k.val) % 11 := by decide +kernel
  have e := all ⟨a.val,ZMod.val_lt a⟩ ⟨b.val,ZMod.val_lt b⟩ ⟨c.val,ZMod.val_lt c⟩
  simpa only [ZMod.natCast_zmod_val] using e
#print axioms residuePM

/-- A pruning guard on three edge coordinates tests exactly the original face. -/
theorem prunePM (t : ℕ → ℕ → ℕ → ZMod 11) (h : closedSX t)
    {i j k : ℕ} (hi : 0 < i) (ij : i < j) (jk : j < k) (hk : k < 6) :
    let d := readPA t
    let n := ((d j k).val + (d i j).val + 11 - (d i k).val) % 11
    ((570 >>> n) &&& 1 : ℕ) ≠ 0 ↔ phasePM (t i j k).val := by
  have e := preservePA t h i j k ij jk hk
  rw [extendSX,if_neg hi.ne'] at e
  dsimp only
  rw [e,residuePM]
  exact bitPM _ (Nat.mod_lt _ (by decide))
#print axioms prunePM

theorem edgesPM (t : ℕ → ℕ → ℕ → ZMod 11) (h : closedSX t) :
    (∀ i j k, i < j → j < k → k < 6 → phasePM (t i j k).val) ↔
    (∀ j k, 0 < j → j < k → k < 6 → phasePM (readPA t j k).val) ∧
    (∀ i j k, 0 < i → i < j → j < k → k < 6 →
      let d := readPA t
      let n := ((d j k).val + (d i j).val + 11 - (d i k).val) % 11
      ((570 >>> n) &&& 1 : ℕ) ≠ 0) := by
  constructor
  · intro full
    refine ⟨?_,fun i j k hi ij jk hk => (prunePM t h hi ij jk hk).mpr (full i j k ij jk hk)⟩
    intro j k hj jk hk
    rw [readPA,if_pos ⟨hj,jk,hk⟩]
    exact full 0 j k hj jk hk
  rintro ⟨base,pass⟩ i j k ij jk hk
  by_cases hi : i = 0
  · subst i
    have m := base j k ij jk hk
    rwa [readPA,if_pos ⟨ij,jk,hk⟩] at m
  exact (prunePM t h (by omega) ij jk hk).mp (pass i j k (by omega) ij jk hk)
#print axioms edgesPM

end Mask

section Paths
variable {Z : Type*} [Category Z] {A B C D F : Z}

def forcedPM (l : A ≅ B) (r : C ≅ D) (s : A ≅ F) (t : F ≅ D) : B ≅ C :=
  l.symm ≪≫ (s ≪≫ t) ≪≫ r.symm
#print axioms forcedPM

theorem movePM (l : A ≅ B) (m : B ≅ C) (r : C ≅ D) (s : A ≅ F) (t : F ≅ D) :
    (l ≪≫ m ≪≫ r) ≪≫ (s ≪≫ t).symm =
      move192 l (m ≪≫ (forcedPM l r s t).symm) := by
  apply Iso.ext
  change ((l ≪≫ m ≪≫ r) ≪≫ (s ≪≫ t).symm).hom =
    (l ≪≫ (m ≪≫ (forcedPM l r s t).symm) ≪≫ l.symm).hom
  simp [forcedPM]
#print axioms movePM

theorem zeroPM (m n : B ≅ C) :
    (m ≪≫ n.symm) = (1 : CategoryTheory.Aut B) ↔ m = n := by
  constructor
  · intro eq
    apply Iso.ext
    have h := congrArg Iso.hom eq
    change m.hom ≫ n.inv = 𝟙 B at h
    exact (cancel_mono n.inv).mp (h.trans n.hom_inv_id.symm)
  rintro rfl
  apply Iso.ext
  exact m.hom_inv_id
#print axioms zeroPM

theorem reflectPM (u : A ≅ B) (g : CategoryTheory.Aut B) :
    move192 u g = 1 ↔ g = 1 :=
  ⟨fun h => mono192 u (h.trans (map_one (move192 u)).symm),fun h => by rw [h,map_one]⟩
#print axioms reflectPM

end Paths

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

local notation "δ₀" => KUOS.Architecture.DependentOriginationEtaV145.direct

def rebuiltPM :
    Link (preLeg (trSite hc h) (δ₀ hc f g) ≫ δ₀ hc (joinSites f g) h)
      (postLeg (δ₀ hc g h) (trSite hc f) ≫ δ₀ hc f (joinSites g h)) :=
  let a := linkPair (stripA159 hc f g h) (stripB159 hc f g h)
  let b := linkPair (stripC159 hc f g h) (stripD159 hc f g h)
  linkChain a (linkChain (linkChain (linkChain (unshift a) (rotate159 hc f g h)) b) (unshift b))
#print axioms rebuiltPM

theorem restorePM : rebuiltPM hc f g h = rotate159 hc f g h := by
  unfold rebuiltPM
  dsimp only
  rw [swapPA hc f g h]
  rfl
#print axioms restorePM

end Direct

section Transport
variable {K : ℕ → Type u} [∀ n, Category.{u} (K n)]
  {J : ∀ n, GrothendieckTopology (K n)}
  {E : Type w} [Bicategory.{u,u} E] (hc : SmallCocomplete.{u} E)
  {i j k l : ℕ}

local notation "δ₁" => KUOS.Architecture.DependentOriginationEtaV145.direct

def turnPM (x : Bundle159 hc (J i) (J j)) (y : Bundle159 hc (J j) (J k)) (z : Bundle159 hc (J k) (J l)) :=
  across159 (W := Extensions (J l) E) (X := Extensions (J k) E)
    (Y := Extensions (J j) E) (Z := Extensions (J i) E)
    (P := x.src) (Q := y.src) (R := z.src)
    (F := trSite hc x.change) (G := trSite hc y.change) (H := trSite hc z.change)
    (U := trSite hc (joinSites x.change y.change)) (V := trSite hc (joinSites y.change z.change))
    (D := trSite hc (joinSites (joinSites x.change y.change) z.change))
    (D' := trSite hc (joinSites x.change (joinSites y.change z.change)))
    x.leg y.leg z.leg
    (δ₁ hc x.change y.change) (δ₁ hc (joinSites x.change y.change) z.change)
    (δ₁ hc y.change z.change) (δ₁ hc x.change (joinSites y.change z.change))
    (rebuiltPM hc x.change y.change z.change)
#print axioms turnPM

theorem recoverPM (x : Bundle159 hc (J i) (J j)) (y : Bundle159 hc (J j) (J k))
    (z : Bundle159 hc (J k) (J l)) : turnPM hc x y z = turned159 hc x y z := by
  unfold turnPM turned159
  rw [restorePM]
#print axioms recoverPM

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


variable {k l m : ℕ}
local notation "L" => spinLink161 hc f
local notation "Joint" => joint199

def apexPM (p : Br i j) (q : Br j k) (s : Br k l) :
    Link (gather159 hc f (.fork (.fork p q) s)).leg (gather159 hc f (.fork p (.fork q s))).leg := by
  rw [gatherFork159,gatherFork159,gatherFork159,gatherFork159]
  exact turnPM hc (gather159 hc f p) (gather159 hc f q) (gather159 hc f s)
#print axioms apexPM

theorem topPM (p : Br i j) (q : Br j k) (s : Br k l) :
    apexPM hc f p q s = L (.top p q s) := by
  rw [top188]
  unfold apexPM apex188
  simp only [recoverPM]
#print axioms topPM

variable (a : Br i j) (b : Br j k) (c : Br k l) (d : Br l m) (le : i ≤ m)
local notation "Y" => DependentOriginationEtaV158.Bracket.fork (DependentOriginationEtaV158.Bracket.fork a (DependentOriginationEtaV158.Bracket.fork b c)) d
local notation "Z" => DependentOriginationEtaV158.Bracket.fork a (DependentOriginationEtaV158.Bracket.fork (DependentOriginationEtaV158.Bracket.fork b c) d)

def middlePM : path159 hc f Y le ≅ path159 hc f Z le :=
  frame183 (shift159 hc f Y le) (shift159 hc f Z le)
    (apexPM hc f a (DependentOriginationEtaV158.Bracket.fork b c) d)
#print axioms middlePM

def requiredPM : path159 hc f Y le ≅ path159 hc f Z le :=
  forcedPM (spin161 hc f le (.left (.top a b c) d))
    (spin161 hc f le (.right a (.top b c d)))
    (spin161 hc f le (.top (DependentOriginationEtaV158.Bracket.fork a b) c d))
    (spin161 hc f le (.top a b (DependentOriginationEtaV158.Bracket.fork c d)))
#print axioms requiredPM

theorem centralPM :
    circuit192 hc f a b c d le =
      move192 (spin161 hc f le (.left (.top a b c) d))
        (middlePM hc f a b c d le ≪≫ (requiredPM hc f a b c d le).symm) := by
  unfold middlePM
  rw [topPM]
  exact movePM (spin161 hc f le (.left (.top a b c) d))
    (spin161 hc f le (.top a (DependentOriginationEtaV158.Bracket.fork b c) d))
    (spin161 hc f le (.right a (.top b c d)))
    (spin161 hc f le (.top (DependentOriginationEtaV158.Bracket.fork a b) c d))
    (spin161 hc f le (.top a b (DependentOriginationEtaV158.Bracket.fork c d)))
#print axioms centralPM

theorem equalPM (r : Br i m) :
    based199 hc f le r a b c d = 1 ↔
      middlePM hc f a b c d le = requiredPM hc f a b c d le := by
  unfold based199
  rw [centralPM]
  exact (reflectPM _ _).trans ((reflectPM _ _).trans (zeroPM _ _))
#print axioms equalPM

def localPM : Prop :=
  ∀ (A : Extensions (J m) E) (o : Index (K i)),
    ((restriction (J i) E).map₂ ((middlePM hc f a b c d le).hom.as.app A)).hom.as.app o =
      ((restriction (J i) E).map₂ ((requiredPM hc f a b c d le).hom.as.app A)).hom.as.app o
#print axioms localPM

theorem readPM (r : Br i m) :
    based199 hc f le r a b c d = 1 ↔ localPM hc f a b c d le := by
  rw [equalPM]
  constructor
  · intro e
    unfold localPM
    rw [e]
    exact fun _ _ => rfl
  intro same
  apply Iso.ext
  apply Pseudofunctor.StrongTrans.homCategory.ext
  intro A
  exact faithful180 (J i) _ _ (same A)
#print axioms readPM

open KUOS.Architecture.DependentOriginationEtaV183 (cell183)
open KUOS.Architecture.DependentOriginationEtaV194 (detect194 kill194)

set_option maxHeartbeats 400000 in
theorem observeMovePM (A : Extensions (J m) E) (o : Index (K i)) (r s : Br i m)
    (u : path159 hc f r le ≅ path159 hc f s le) (g : CategoryTheory.Aut (path159 hc f s le)) :
    observeGroup186 hc f le A o r (move192 u g) = 1 ↔
      observeGroup186 hc f le A o s g = 1 := by
  let v := cell183 hc f le A o (x := r) (y := s) u
  let w := observeGroup186 hc f le A o s g
  have eq : observeGroup186 hc f le A o r (move192 u g) = move192 v w := Iso.ext rfl
  exact (iff_of_eq (congrArg (fun z => z = 1) eq)).trans (reflectPM v w)
#print axioms observeMovePM

set_option maxHeartbeats 400000 in
theorem observeDiffPM (A : Extensions (J m) E) (o : Index (K i)) (r s : Br i m)
    (g h : path159 hc f r le ≅ path159 hc f s le) :
    observeGroup186 hc f le A o r (g ≪≫ h.symm) = 1 ↔
      cell183 hc f le A o (x := r) (y := s) g = cell183 hc f le A o (x := r) (y := s) h := by
  let a := cell183 hc f le A o (x := r) (y := s) g
  let b := cell183 hc f le A o (x := r) (y := s) h
  have eq : observeGroup186 hc f le A o r (g ≪≫ h.symm) = (a ≪≫ b.symm) := Iso.ext rfl
  exact (iff_of_eq (congrArg (fun z => z = (1 : CategoryTheory.Aut (face183 hc f le A o r))) eq)).trans
    (zeroPM a b)
#print axioms observeDiffPM

set_option maxHeartbeats 600000 in
/-- Transport is faithful even after evaluation at just this object and point. -/
theorem seenPM (r : Br i m) (A : Extensions (J m) E) (o : Index (K i)) :
    observeGroup186 hc f le A o r (based199 hc f le r a b c d) = 1 ↔
      cell183 hc f le A o (x := Y) (y := Z) (middlePM hc f a b c d le) =
      cell183 hc f le A o (x := Y) (y := Z) (requiredPM hc f a b c d le) := by
  let start := DependentOriginationEtaV158.Bracket.fork (.fork (.fork a b) c) d
  unfold based199
  rw [centralPM]
  exact (observeMovePM hc f le A o r start (route165 hc f le start r).symm _).trans
    ((observeMovePM hc f le A o start Y (spin161 hc f le (.left (.top a b c) d)) _).trans
      (observeDiffPM hc f le A o Y Z (middlePM hc f a b c d le) (requiredPM hc f a b c d le)))
#print axioms seenPM

theorem sitePM
    (ok : detect194 (prefix158 (site158 f) i m le)) :
    localPM hc f a b c d le := by
  apply (readPM hc f a b c d le (.fork (.fork (.fork a b) c) d)).mp
  have e := (kill194 hc f a b c d le ok).1
  simpa only [pow_one] using (period199 hc f le (.fork (.fork (.fork a b) c) d) a b c d 1).mpr (by rw [pow_one,e])
#print axioms sitePM

def cleanPM (x : Obs) : Prop :=
  ∀ {n : ℕ} (s : Br (x.s+2) n) (t : Br n x.t), n+1 = x.t →
    localPM hc f (.tip x.s) (.tip (x.s+1)) s t x.le
#print axioms cleanPM

theorem pivotPM (x : Obs) :
    cleanPM hc f x ↔ ∀ g ∈ pivotPA hc f x, g = 1 := by
  constructor
  · rintro pass _ ⟨n,s,t,e,rfl⟩
    exact Subtype.ext ((readPM hc f (.tip x.s) (.tip (x.s+1)) s t x.le x.root).mpr
      (pass s t e))
  intro all n s t e
  apply (readPM hc f (.tip x.s) (.tip (x.s+1)) s t x.le x.root).mp
  exact congrArg Subtype.val (all (markSX hc f x (.tip x.s) (.tip (x.s+1)) s t)
    ⟨n,s,t,e,rfl⟩)
#print axioms pivotPM

theorem missPM (x : Obs) (H : Subgroup (Joint hc f x.le x.root))
    (g : Joint hc f x.le x.root) (hg : g ∈ pivotPA hc f x) (bad : g ∉ H) :
    ∃ (n : ℕ) (s : Br (x.s+2) n) (t : Br n x.t), n+1 = x.t ∧
      ∃ (A : Extensions (J x.t) E) (o : Index (K x.s)),
        ((restriction (J x.s) E).map₂
          ((middlePM hc f (.tip x.s) (.tip (x.s+1)) s t x.le).hom.as.app A)).hom.as.app o ≠
        ((restriction (J x.s) E).map₂
          ((requiredPM hc f (.tip x.s) (.tip (x.s+1)) s t x.le).hom.as.app A)).hom.as.app o := by
  by_contra no
  have pass : cleanPM hc f x := by
    intro n s t e A o
    by_contra ne
    exact no ⟨n,s,t,e,A,o,ne⟩
  apply bad
  rw [(pivotPM hc f x).mp pass g hg]
  exact H.one_mem
#print axioms missPM

def pointPM (x : Obs) : Prop :=
  ∀ {n : ℕ} (s : Br (x.s+2) n) (t : Br n x.t), n+1 = x.t →
    let u := DependentOriginationEtaV158.Bracket.tip x.s
    let v := DependentOriginationEtaV158.Bracket.tip (x.s+1)
    let y := DependentOriginationEtaV158.Bracket.fork (.fork u (.fork v s)) t
    let z := DependentOriginationEtaV158.Bracket.fork u (.fork (.fork v s) t)
    cell183 hc f x.le x.extensionObj x.pointObj (x := y) (y := z)
      (middlePM hc f u v s t x.le) =
    cell183 hc f x.le x.extensionObj x.pointObj (x := y) (y := z)
      (requiredPM hc f u v s t x.le)
#print axioms pointPM

set_option maxHeartbeats 400000 in
theorem kernelPM (x : Obs) (g : Joint hc f x.le x.root) :
    g ∈ (baseH hc f x).ker ↔
      observeGroup186 hc f x.le x.extensionObj x.pointObj x.root g.val = 1 := Iff.rfl
#print axioms kernelPM

set_option maxHeartbeats 500000 in
theorem atMarkPM (x : Obs) {n : ℕ} (s : Br (x.s+2) n) (t : Br n x.t) :
    markSX hc f x (.tip x.s) (.tip (x.s+1)) s t ∈ (baseH hc f x).ker ↔
    let u := DependentOriginationEtaV158.Bracket.tip x.s
    let v := DependentOriginationEtaV158.Bracket.tip (x.s+1)
    let y := DependentOriginationEtaV158.Bracket.fork (.fork u (.fork v s)) t
    let z := DependentOriginationEtaV158.Bracket.fork u (.fork (.fork v s) t)
    cell183 hc f x.le x.extensionObj x.pointObj (x := y) (y := z)
      (middlePM hc f u v s t x.le) =
    cell183 hc f x.le x.extensionObj x.pointObj (x := y) (y := z)
      (requiredPM hc f u v s t x.le) := by
  refine (kernelPM hc f x _).trans ?_
  unfold markSX
  dsimp only
  exact seenPM hc f (.tip x.s) (.tip (x.s+1)) s t x.le x.root x.extensionObj x.pointObj
#print axioms atMarkPM

set_option maxHeartbeats 500000 in
theorem fixedPM (x : Obs) :
    pointPM hc f x ↔ pivotPA hc f x ⊆ (baseH hc f x).ker := by
  constructor
  · rintro pass _ ⟨n,s,t,last,rfl⟩
    exact (atMarkPM hc f x s t).mpr
      (pass s t last)
  intro sub n s t last
  exact (atMarkPM hc f x s t).mp
    (sub (show markSX hc f x (.tip x.s) (.tip (x.s+1)) s t ∈ pivotPA hc f x from
      ⟨n,s,t,last,rfl⟩))
#print axioms fixedPM

theorem sourcePM (x : Obs) (ok : detect194 (prefix158 (site158 f) x.s x.t x.le)) :
    cleanPM hc f x := by
  intro n s t _
  exact sitePM hc f (.tip x.s) (.tip (x.s+1)) s t x.le ok
#print axioms sourcePM

def planPM (x : Obs) (H : Subgroup (Joint hc f x.le x.root)) : Prop :=
  pointPM hc f x ∧
  (∀ {m n : ℕ} (c : Br (x.s+2) m) (z : Br m n) (w : Br n x.t), n+1 = x.t →
    markSX hc f x (.tip x.s) (.tip (x.s+1)) c (.fork z w) /
      markSX hc f x (.fork (.tip x.s) (.tip (x.s+1))) c z w ∈ H) ∧
  ∀ {l m n : ℕ} (b : Br (x.s+1) l) (c : Br l m) (z : Br m n) (w : Br n x.t),
    n+1 = x.t →
    markSX hc f x (.tip x.s) b c (.fork z w) ∈ H ∨
    markSX hc f x (.fork (.tip x.s) b) c z w ∈ H
#print axioms planPM

set_option maxHeartbeats 500000 in
theorem selectPM (x : Obs) (H : Subgroup (Joint hc f x.le x.root))
    (sub : (baseH hc f x).ker ≤ H) (plan : planPM hc f x H) : selectPA hc f x H := by
  refine ⟨⟨?_,plan.2.1⟩,plan.2.2⟩
  intro g hg
  exact sub ((fixedPM hc f x).mp plan.1 hg)
#print axioms selectPM

set_option maxHeartbeats 600000 in
theorem rulePM
    (run : ∀ {a b : ℕ}, i ≤ a → b ≤ j → ∀ x : Sample209 hc f a b, scan hc f x = x →
      shorterPB hc f x.s x.t → ∀ p, requestH hc f x p → obstructionPL hc f x p →
      planPM hc f x ((spanPR (baseH hc f x) (actualPR hc f x) p).comap (baseH hc f x)) ∨ testPI hc f x p ∨ (p = 11 ∧ (coverPO hc f x ∨ relationPW hc f x ∨ testPB hc f x ∨
        conflictPP hc f x ∨ (¬ exposedPL hc f x ∧ ¬ visiblePL hc f x 11 ∧
          ∃ a b c d e, copiesPT hc f x a b c d e ∧ ∃ u v : Fin 5,
            u ≠ v ∧ stagePO hc f x u.val a ∧ stagePO hc f x v.val b)))) :
    rulePB hc f i j := by
  apply rulePA hc f
  intro a b lo hi x fixed low p req obs
  rcases run lo hi x fixed low p req obs with ha|other
  · left
    refine selectPM hc f x _ ?_ ha
    intro g hg
    change baseH hc f x g ∈ spanPR (baseH hc f x) (actualPR hc f x) p
    change baseH hc f x g = 1 at hg
    rw [hg]
    exact Subgroup.one_mem _
  exact Or.inr other
#print axioms rulePM

end Compare
end
end KUOS.Architecture.DependentOriginationEtaPrimeMiddle
