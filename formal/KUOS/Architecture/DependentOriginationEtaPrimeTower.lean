import KUOS.Architecture.DependentOriginationEtaPrimeLift

/-! Compatible roots and localized obstructions on the rotation atlas.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaPrimeTower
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


section Algebra
variable {A B : Type*} [Group A] [Group B]

def depthsTW (q : A →* B) (p : ℕ) (g : A) : Prop :=
  ∀ n : ℕ, solublePR q (p^n) g
#print axioms depthsTW

def towerTW (q : A →* B) (p : ℕ) (g : A) : Prop :=
  ∃ r : ℕ → A, r 0 = g ∧ ∀ n, q (r (n+1)^p) = q (r n)
#print axioms towerTW

theorem levelsTW (q : A →* B) (p : ℕ) (g : A) (t : towerTW q p g) :
    depthsTW q p g := by
  obtain ⟨r,rfl,h⟩ := t
  intro n
  refine ⟨r n,?_⟩
  induction n with
  | zero => rw [pow_zero,pow_one]
  | succ n ih =>
    rw [pow_succ',pow_mul,map_pow,h,← map_pow,ih]
#print axioms levelsTW

theorem invariantTW (q : A →* B) (p : ℕ) (g : A) (S : Set A) (hg : g ∈ S)
    (step : ∀ a ∈ S, ∃ b ∈ S, q (b^p) = q a) : towerTW q p g := by
  have nextStep : ∀ a : S, ∃ b : S, q (b.val^p) = q a.val := by
    intro a
    obtain ⟨b,hb,e⟩ := step a.val a.property
    exact ⟨⟨b,hb⟩,e⟩
  let r : ℕ → S := Nat.rec ⟨g,hg⟩ (fun _ a => Classical.choose (nextStep a))
  exact ⟨fun n => (r n).val,rfl,fun n => Classical.choose_spec (nextStep (r n))⟩
#print axioms invariantTW

theorem compatibleTW (q : A →* B) (p : ℕ) (g : A)
    (inj : ∀ a b : A, q (a^p) = q (b^p) → q a = q b) :
    towerTW q p g ↔ depthsTW q p g := by
  refine ⟨levelsTW q p g,fun h => invariantTW q p g (depthsTW q p) h ?_⟩
  intro a ha
  obtain ⟨b,hb⟩ := ha 1
  rw [pow_one] at hb
  refine ⟨b,?_,hb⟩
  intro n
  obtain ⟨c,hc⟩ := ha (n+1)
  rw [pow_succ,pow_mul] at hc
  exact ⟨c,inj _ _ (hc.trans hb.symm)⟩
#print axioms compatibleTW

theorem periodTW (q : A →* B) (p k : ℕ) (g : A)
    (e : q (g^(k*p+1)) = 1) : towerTW q p g := by
  apply invariantTW q p g {a | q (a^(k*p+1)) = 1} e
  intro a ha
  change q (a^(k*p+1)) = 1 at ha
  refine ⟨(a^k)⁻¹,?_,?_⟩
  · change q (((a^k)⁻¹)^(k*p+1)) = 1
    rw [inv_pow,← pow_mul,Nat.mul_comm k (k*p+1),pow_mul,map_inv,map_pow,ha,one_pow,inv_one]
  rw [pow_succ,pow_mul,map_mul] at ha
  rw [inv_pow,map_inv]
  calc
    _ = (q ((a^k)^p))⁻¹ * 1 := (mul_one _).symm
    _ = q a := by rw [← ha,inv_mul_cancel_left]
#print axioms periodTW

/-- Integer lifts of the two phase tables. This only models the five face
relations, without assuming realization by site changes. -/
theorem tablesTW :
    let F : ℤ → Multiplicative ℤ := Multiplicative.ofAdd
    facesPT (F 1) (F 3) (F 4) (F 5) (F 1) (F 5) (F 3) (F (-2)) (F 4) (F 9) ∧
    facesPT (F 1) (F 9) (F 3) (F 1) (F 5) (F 9) (F (-7)) (F 3) (F 15) (F 5) := by
  exact ⟨⟨rfl,rfl,rfl,rfl,rfl⟩,⟨rfl,rfl,rfl,rfl,rfl⟩⟩
#print axioms tablesTW

theorem integerStopTW :
    (∀ a b : ℤ, 11*a = 11*b → a = b) ∧
    (∀ d : ℤ, d = (-2)-9 ∨ d = (-7)-4 ∨ d = 15-4 →
      (∃ r : ℤ, 11*r = d) ∧ ¬ ∃ r : ℤ, 121*r = d) := by
  constructor
  · intro a b h
    omega
  intro d h
  constructor
  · by_cases pos : 0 < d
    · exact ⟨1,by omega⟩
    exact ⟨-1,by omega⟩
  rintro ⟨r,hr⟩
  omega
#print axioms integerStopTW

end Algebra

local notation "Joint" => joint199

theorem imageTW (x : Obs) :
    ((baseH hc f x) '' actualPR hc f x).Finite ∧
    Subgroup.closure ((baseH hc f x) '' actualPR hc f x) = (baseH hc f x).range := by
  refine ⟨(finitePI hc f x).image _,le_antisymm ?_ ?_⟩
  · rw [Subgroup.closure_le]
    rintro _ ⟨a,_,rfl⟩
    exact ⟨a,rfl⟩
  rintro _ ⟨a,rfl⟩
  have sub : spanPR (ambientH hc f x) (seeds199 hc f x.le x.root) 1 ≤
      Subgroup.closure ((baseH hc f x) '' actualPR hc f x) := by
    rw [spanPR,Subgroup.closure_le]
    rintro _ ⟨y,hy,rfl⟩
    change ambientH hc f x (y^1) ∈ Subgroup.closure ((baseH hc f x) '' actualPR hc f x)
    rw [pow_one]
    exact Subgroup.subset_closure ⟨⟨y,Subgroup.subset_closure hy⟩,hy,rfl⟩
  have m := sub (spanPowerPR (A := CategoryTheory.Aut (path159 hc f x.root x.le))
    (fun v w => commute180 (path180 hc f x.le x.root) w v)
    (ambientH hc f x) _ 1 a.val a.property)
  rw [pow_one] at m
  exact m
#print axioms imageTW

theorem descendTW (x : Obs) (p : ℕ) :
    ¬ visiblePL hc f x p ↔ ∀ g : Joint hc f x.le x.root,
      solublePR (baseH hc f x) (p*p) (g^p) → solublePR (baseH hc f x) p g := by
  constructor
  · intro no g h
    by_contra bad
    exact no (nextPL (commH hc f x) _ p g bad h)
  rintro step ⟨z,e,bad⟩
  exact bad (step z (unitPR _ _ _ e))
#print axioms descendTW

theorem noVisibleTW (x : Obs) (p : ℕ)
    (inj : ∀ a b : Joint hc f x.le x.root,
      baseH hc f x (a^p) = baseH hc f x (b^p) → baseH hc f x a = baseH hc f x b) :
    ¬ visiblePL hc f x p := by
  rintro ⟨z,h,no⟩
  exact no (unitPR _ _ _ (inj z 1 (by rw [h,one_pow,map_one])))
#print axioms noVisibleTW

theorem noExposedTW (x : Obs)
    (period : ∀ a b, pairedPT hc f x a b →
      ∃ k : ℕ, baseH hc f x ((b/a)^(k*11+1)) = 1) : ¬ exposedPL hc f x := by
  rintro ⟨a,b,h,_,bad⟩
  obtain ⟨k,e⟩ := period a b h
  exact bad (levelsTW _ 11 _ (periodTW _ 11 k _ e) 2)
#print axioms noExposedTW

def stopTW (x : Obs) (a b : Joint hc f x.le x.root) : Prop :=
  pairedPT hc f x a b ∧ solublePR (baseH hc f x) 11 (b/a) ∧
    ¬ solublePR (baseH hc f x) 121 (b/a)
#print axioms stopTW

theorem localTW (x : Obs) (χ : charsR (Joint hc f x.le x.root) 11)
    (h : focusF hc f x 11 χ) {a b c d e a' b' c' d' e' : Joint hc f x.le x.root}
    {u v : Fin 5} (ne : u ≠ v) (ha : stagePO hc f x u.val a) (hb : stagePO hc f x v.val b)
    (pa : pairedPT hc f x a a') (pb : pairedPT hc f x b b')
    (pc : pairedPT hc f x c c') (pd : pairedPT hc f x d d') (pe : pairedPT hc f x e e')
    (eq : facesPT a e b c a' c' e' d b' d' ∨ facesPT a d e a' c d' b e' b' c') :
    visiblePL hc f x 11 ∨ stopTW hc f x a a' ∨ stopTW hc f x b b' ∨
      stopTW hc f x c c' ∨ stopTW hc f x d d' ∨ stopTW hc f x e e' := by
  by_cases vis : visiblePL hc f x 11
  · exact Or.inl vis
  right
  by_contra no
  have step {y z : Joint hc f x.le x.root} (r : pairedPT hc f x y z)
      (neg : ¬ stopTW hc f x y z) : z/y ∈ deepPL hc f x 11 := by
    apply (levelPL hc f x 11 _).mpr
    by_contra bad
    exact neg ⟨r,gapPL hc f x r,bad⟩
  have sa := step pa (fun t => no (.inl t))
  have sb := step pb (fun t => no (.inr (.inl t)))
  have sc := step pc (fun t => no (.inr (.inr (.inl t))))
  have sd := step pd (fun t => no (.inr (.inr (.inr (.inl t)))))
  have se := step pe (fun t => no (.inr (.inr (.inr (.inr t)))))
  let H := deepPL hc f x 11
  have rb : b/b' ∈ H := by simpa only [inv_div] using H.inv_mem sb
  apply ne
  apply differentPO hc f x χ h u v ha hb
  apply symmPO
  apply closePL hc f x
  apply (descendTW hc f x 11).mp vis
  apply (levelPL hc f x 11 _).mp
  rcases eq with left|right
  · have re : e/e' ∈ H := by simpa only [inv_div] using H.inv_mem se
    rw [firstPL (commH hc f x) left]
    exact combinePL H sa rb sc sd re
  rw [secondPL (commH hc f x) right]
  exact combinePL H sa rb sc sd se
#print axioms localTW

theorem atlasTW (x : Obs) (low : shorterPB hc f x.s x.t)
    (χ : charsR (Joint hc f x.le x.root) 11) (h : focusF hc f x 11 χ)
    {u v w y z : Fin 4 → Joint hc f x.le x.root} (t : atlasPL hc f x u v w y z)
    {i₀ j₀ : Fin 5} (ne : i₀ ≠ j₀) (ha : stagePO hc f x i₀.val (y 3))
    (data :
      (stagePO hc f x j₀.val (w 2) ∧ pairedPT hc f x (y 3) (v 2) ∧
       pairedPT hc f x (w 2) (u 1) ∧ pairedPT hc f x (v 3) (v 1) ∧
       pairedPT hc f x (u 2) (u 0) ∧ pairedPT hc f x (w 3) (u 3)) ∨
      (stagePO hc f x j₀.val (u 3) ∧ pairedPT hc f x (y 3) (v 3) ∧
       pairedPT hc f x (u 3) (u 1) ∧ pairedPT hc f x (v 2) (u 0) ∧
       pairedPT hc f x (w 3) (v 1) ∧ pairedPT hc f x (w 2) (u 2))) :
    visiblePL hc f x 11 ∨ stopTW hc f x (w 2) (u 2) ∨ stopTW hc f x (w 2) (u 1) ∨
      stopTW hc f x (y 3) (v 2) ∨ stopTW hc f x (y 3) (v 3) ∨
      stopTW hc f x (v 3) (v 1) ∨ stopTW hc f x (u 2) (u 0) ∨ stopTW hc f x (w 3) (u 3) ∨
      stopTW hc f x (u 3) (u 1) ∨ stopTW hc f x (v 2) (u 0) ∨ stopTW hc f x (w 3) (v 1) := by
  have eq := facesPL hc f x low t
  rcases data with ⟨hb,p,q,r,s,m⟩|⟨hb,p,q,r,s,m⟩
  · have out := localTW hc f x χ h ne ha hb p q r s m (Or.inl eq)
    rcases out with g|g|g|g|g|g
    · exact .inl g
    · exact .inr (.inr (.inr (.inl g)))
    · exact .inr (.inr (.inl g))
    · exact .inr (.inr (.inr (.inr (.inr (.inl g)))))
    · exact .inr (.inr (.inr (.inr (.inr (.inr (.inl g))))))
    · exact .inr (.inr (.inr (.inr (.inr (.inr (.inr (.inl g)))))))
  have out := localTW hc f x χ h ne ha hb p q r s m (Or.inr eq)
  rcases out with g|g|g|g|g|g
  · exact .inl g
  · exact .inr (.inr (.inr (.inr (.inl g))))
  · exact .inr (.inr (.inr (.inr (.inr (.inr (.inr (.inr (.inl g))))))))
  · exact .inr (.inr (.inr (.inr (.inr (.inr (.inr (.inr (.inr (.inl g)))))))))
  · exact .inr (.inr (.inr (.inr (.inr (.inr (.inr (.inr (.inr (.inr (g))))))))))
  · exact .inr (.inl g)
#print axioms atlasTW

theorem ruleTW
    (run : ∀ {a b : ℕ}, i ≤ a → b ≤ j → ∀ x : Sample209 hc f a b, scan hc f x = x →
      shorterPB hc f x.s x.t → ∀ p, requestH hc f x p → obstructionPL hc f x p →
      (∃ k : ℕ, baseH hc f x ((seed216 hc f x)^(k*p+1)) = 1) ∨
      testPI hc f x p ∨ (p = 11 ∧ (coverPO hc f x ∨ relationPW hc f x ∨ testPB hc f x ∨
        conflictPP hc f x ∨ ((∀ y z, pairedPT hc f x y z → ∃ k : ℕ, baseH hc f x ((z/y)^(k*11+1)) = 1) ∧
          (∀ y z : joint199 hc f x.le x.root, baseH hc f x (y^11) = baseH hc f x (z^11) →
            baseH hc f x y = baseH hc f x z) ∧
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
    rcases run lo hi x h.1 low p t (necessaryPL hc f x p c h) with ⟨k,e⟩|old|⟨rfl,cov|rel|test|conf|extra⟩
    · apply blockedH hc f x p c h
      have sol := levelsTW _ p _ (periodTW _ p k _ e) 1
      rw [pow_one] at sol
      exact sol
    · exact excludePI hc f x p c h old
    · exact excludePO hc f x c h cov
    · exact blockedH hc f x 11 c h (rootPW hc f x rel)
    · exact excludePB hc f x low c h test
    · obtain ⟨u,v,m,n,hu,hv,e,ne⟩ := conf
      exact blockedH hc f x 11 c h (mismatchPP hc f x hu hv e ne)
    obtain ⟨no,vis,a₁,b₁,c₁,d₁,e₁,g,u,v,ne,ha,hb⟩ := extra
    exact noVisibleTW hc f x 11 vis ((detectPL hc f x c h ne ha hb g).resolve_left (noExposedTW hc f x no))
#print axioms ruleTW

end Compare
end
end KUOS.Architecture.DependentOriginationEtaPrimeTower
