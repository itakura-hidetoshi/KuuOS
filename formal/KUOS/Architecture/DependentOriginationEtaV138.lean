import KUOS.Architecture.DependentOriginationEtaV137

/-! Recurrent transport, retry and star descent. Copyright Hidetoshi Itakura. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV138
open KUOS.Architecture.DependentOriginationEtaV137
open KUOS.Architecture.DependentOriginationEtaV136
open KUOS.Architecture.DependentOriginationEtaV135
open KUOS.Architecture.DependentOriginationEtaV134
open KUOS.Architecture.DependentOriginationEtaV133
open KUOS.Architecture.DependentOriginationEtaV132
open Kuu.F112.Physical
open KUOS.Architecture.WuxingCyclicPaths
open KUOS.Architecture.DependentOriginationEtaV128
open KUOS.Architecture.DependentOriginationEtaV129
open KUOS.Architecture.DependentOriginationEtaV130
open KUOS.Architecture.DependentOriginationEtaV131
open KUOS.Architecture.C60PoleExchange
set_option autoImplicit false
set_option backward.isDefEq.respectTransparency false
set_option warningAsError true
set_option maxHeartbeats 3000000
set_option maxRecDepth 16384





def localVote (a b : Cell) : Bool :=
  decide ((fastPush a b).1.2.val^2 + (fastPush a b).2.2.val^2 ≤ a.2.val^2 + b.2.val^2)

def smoke138 : Bool := localVote (0,2) (1,1) && !(localVote (0,1) (0,1))

noncomputable section

def island : Network := fun f =>
  (if f = .pentagon .north ∨ f = .hexagon (.top 0) then 1 else 0,1)

set_option maxHeartbeats 24000000 in
theorem neighbours : ∀ f : Polygon, ∃ c : Link, headFace c = f ∧
    (island (tailFace c)).1 = (island f).1 := by decide

def undo (f : Polygon) := Classical.choose (neighbours f)

theorem restoreOne (c : Link) :
    imitate (undo (headFace c)) (imitate c island) = island := by
  let d := undo (headFace c)
  have k : headFace d = headFace c ∧ (island (tailFace d)).1 = (island (headFace c)).1 :=
    Classical.choose_spec (neighbours _)
  have ne : tailFace d ≠ headFace c := fun h => different d (h.trans k.1.symm)
  change imitate d _ = _
  funext f
  rw [copyRule,k.1]
  by_cases a : f = headFace c
  · subst f
    rw [if_pos rfl,copyRule,if_neg ne,copyRule,if_pos rfl,k.2]
  · rw [if_neg a,copyRule,if_neg a]

def cycleEdge (n : ℕ) : Link :=
  (Fintype.equivFinOfCardEq allEdgesCount.2.1).symm ⟨n % 180,by omega⟩

def weakOrder (n : ℕ) :=
  let c := cycleEdge (n/2)
  if n % 2 = 0 then c else undo (headFace c)

def flicker (n : ℕ) :=
  if n % 2 = 0 then island else imitate (cycleEdge (n/2)) island

theorem weakStep (n : ℕ) : flicker (n+1) = imitate (weakOrder n) (flicker n) := by
  by_cases h : n % 2 = 0
  · have k : (n+1) % 2 ≠ 0 := by omega
    simp [weakOrder,flicker,h,k,show (n+1)/2 = n/2 by omega]
  · have k : (n+1) % 2 = 0 := by omega
    simp only [weakOrder,flicker,if_pos k,if_neg h,restoreOne]

theorem visits (c : Link) (n : ℕ) : ∃ m ≥ n, weakOrder m = c := by
  let e : Link ≃ Fin 180 := Fintype.equivFinOfCardEq allEdgesCount.2.1
  let j := (e c).val
  let m := 2 * (j + 180*n)
  have bound : j < 180 := (e c).isLt
  refine ⟨m,by unfold m; omega,?_⟩
  have p : m % 2 = 0 := by unfold m; omega
  simp only [weakOrder,if_pos p]
  apply e.injective
  change e (e.symm ⟨(m/2) % 180,by omega⟩) = e c
  rw [Equiv.apply_symm_apply]
  apply Fin.ext
  change (m/2) % 180 = j
  unfold m
  omega

theorem weakFailure : (∀ n, ¬ sync (flicker n)) ∧ ¬ fair flicker weakOrder := by
  have h : ¬ ∃ n, sync (flicker n) := by
    rintro ⟨n,t⟩
    have a : flicker (2*n) = flicker n := by
      suffices ∀ m ≥ n, flicker m = flicker n from this _ (by omega)
      intro m k
      induction m, k using Nat.le_induction with
      | base => rfl
      | succ m _ ih => rw [weakStep,ih,frozen _ t]
    rw [← a,flicker,if_pos (show 2*n % 2 = 0 by omega)] at t
    exact (by decide : (island (.pentagon .north)).1 ≠ (island (.pentagon .south)).1)
      (t _ _)
  refine ⟨not_exists.mp h,fun k => ?_⟩
  obtain ⟨n,s,_⟩ := fairLock _ _ weakStep k
  exact h ⟨n,s⟩

abbrev Rate := Polygon → FivePhase
def drift (w b : Rate) (X : Network) : Network :=
  fun f => ((X f).1 + (w f + b f),(X f).2)

theorem slip (w b : Rate) (X : Network) (s : sync X) :
    sync (drift w b X) ↔ ∀ i j, w i + b i = w j + b j := by
  unfold sync drift
  apply forall_congr'
  intro i
  apply forall_congr'
  intro j
  change (X i).1 + (w i + b i) = (X j).1 + (w j + b j) ↔ _
  rw [s i j,add_right_inj]

def compensate (w : Rate) (r : FivePhase) : Rate := fun f => r - w f

theorem entrain (w : Rate) (r : FivePhase) (X : Network) :
    drift w (compensate w r) X = rotateAll r X := by
  funext f
  simp [drift,compensate,rotateAll]

theorem detune (w : Rate) (i j : Polygon) (ne : w i ≠ w j)
    (X : Network) (s : sync X) (c : Link) :
    ¬ sync (drift w (fun _ => 0) (imitate c X)) := by
  rw [frozen X s,slip _ _ _ s]
  exact fun h => ne (by simpa using h i j)

theorem controlledLock (w : Rate) (x : ℕ → Network) (u : ℕ → Link)
    (step : ∀ n, x (n+1) = imitate (u n) (x n)) (hf : fair x u)
    (p : ℕ → FivePhase) (hp : ∀ n, p (n+1) = p n + 1) :
    (∀ n, rotateAll (p (n+1)) (x (n+1)) =
      drift w (compensate w 1) (imitate (u n) (rotateAll (p n) (x n)))) ∧
    ∃ n, ∀ m ≥ n, sync (rotateAll (p m) (x m)) := by
  simp only [entrain]
  exact rotatingLock x u step hf p hp


def relaxEdge (c : Link) (X : Network) :=
  if localVote (X (tailFace c)) (X (headFace c)) then transport c X else X

theorem ballot (c : Link) (X : Network) :
    localVote (X (tailFace c)) (X (headFace c)) = true ↔
    total energy (transport c X) ≤ total energy X := by
  have k := book energy X c
  rw [(ends c X).1,(ends c X).2] at k
  have h : ∀ a b, localVote a b = true ↔
      energy (push a b).1 + energy (push a b).2 ≤ energy a + energy b := by decide
  rw [h]
  omega

theorem admitted (c : Link) (X : Network)
    (h : total energy (transport c X) ≤ total energy X) : relaxEdge c X = transport c X :=
  if_pos ((ballot c X).mpr h)

theorem descent (c : Link) (X : Network) :
    total stock (relaxEdge c X) = total stock X ∧ total energy (relaxEdge c X) ≤ total energy X := by
  unfold relaxEdge
  split
  · rename_i h
    exact ⟨conserved c X,(ballot c X).mp h⟩
  · exact ⟨rfl,le_rfl⟩

theorem recurringMove (x : ℕ → Network) (u : ℕ → Link)
    (step : ∀ n, x (n+1) = relaxEdge (u n) (x n)) (hf : fair x u)
    (Y : Network) (a : recurrent x Y) (c : Link)
    (h : total energy (transport c Y) ≤ total energy Y) : recurrent x (transport c Y) := by
  intro n
  obtain ⟨m,k,t,e⟩ := hf Y a c n
  exact ⟨m+1,by omega,by rw [step,t,e,admitted c Y h]⟩

theorem optimalTail (x : ℕ → Network) (u : ℕ → Link)
    (step : ∀ n, x (n+1) = relaxEdge (u n) (x n)) (hf : fair x u) :
    ∃ n, ∀ m ≥ n, minimumAtMass (x m) ∧ total stock (x m) = total stock (x 0) := by
  have mono : Antitone (fun n => total energy (x n)) := by
    apply antitone_nat_of_succ_le
    intro n
    dsimp only
    rw [step]
    exact (descent _ _).2
  have mass (n : ℕ) : total stock (x n) = total stock (x 0) := by
    induction n with
    | zero => rfl
    | succ n ih => rw [step,(descent _ _).1,ih]
  obtain ⟨Y,a⟩ := returns x
  have opt : minimumAtMass Y := by
    by_contra bad
    obtain ⟨Z,p,c,h⟩ := (zeroBarrier Y).mpr bad
    have z : recurrent x Z := by
      clear h
      induction p with
      | start => exact a
      | step d _ e ih => exact recurringMove x u step hf _ ih d e.le
    obtain ⟨n,_,i⟩ := recurringMove x u step hf Z z c h.le 0
    obtain ⟨m,k,j⟩ := z n
    have t : total energy (x m) ≤ total energy (x n) := mono k
    rw [j,i] at t
    exact (not_lt_of_ge t) h
  obtain ⟨n,_,e⟩ := a 0
  refine ⟨n,?_⟩
  intro m k
  refine ⟨?_,mass m⟩
  intro Z h
  have t : total energy (x m) ≤ total energy (x n) := mono k
  rw [e] at t
  exact le_trans t (opt Z (by rw [h,mass m,← e,mass n]))

def contact (X : Network) (e : Edge) : ℕ :=
  if wants X (e,false) || wants X (e,true) then 1 else 0
def contacts (X : Network) : ℕ := ∑ e, contact X e
def interaction (X : Network) : ℤ := 3 * (contacts X : ℤ) - 4 * (total full X : ℤ)
def cost (T : ℕ) (X : Network) := freeCost interaction T X

theorem formula (T : ℕ) (X : Network) (h : total stock X = total stock flatState) :
    cost T X - cost T flatState =
      3 * (contacts X : ℤ) + 2 * ((T : ℤ) - 1) * total full X := by
  have k : total full flatState = 0 := Finset.sum_eq_zero (fun _ _ => rfl)
  have z : contacts flatState = 0 := Finset.sum_eq_zero (fun _ _ => rfl)
  unfold cost
  rw [costGap _ _ _ _ h,energyCount,energyCount,h]
  unfold interaction
  rw [k,z]
  push_cast
  ring

theorem firstFull (c : Link) : total full (transport c flatState) = 1 := by
  have e := book full flatState c
  rw [(ends c flatState).1,(ends c flatState).2] at e
  have z : total full flatState = 0 := Finset.sum_eq_zero (fun _ _ => rfl)
  have a : full (flatState (tailFace c)) + full (flatState (headFace c)) = 0 := rfl
  have b : full (push (flatState (tailFace c)) (flatState (headFace c))).1 +
      full (push (flatState (tailFace c)) (flatState (headFace c))).2 = 1 := rfl
  rw [z,a,b,Nat.add_zero,Nat.zero_add] at e
  exact e

theorem firstReverse (c : Link) : wants (transport c flatState) (oppositeLink c) = true := by
  have q : stock (transport c flatState (headFace c)) = 2 ∧
      stock (transport c flatState (tailFace c)) = 0 := by
    rw [(ends c flatState).1,(ends c flatState).2]
    exact ⟨rfl,rfl⟩
  unfold wants
  apply decide_eq_true
  simpa only [oppositeLink,tailFace,headFace,Bool.not_not,stock] using q

theorem touching (X : Network) (c : Link) (h : wants X c = true) : 1 ≤ contacts X := by
  have k : contact X c.1 = 1 := by
    rcases c with ⟨e,b⟩
    cases b <;> simp [contact,h]
  rw [← k]
  exact Finset.single_le_sum (f := contact X) (fun _ _ => Nat.zero_le _) (Finset.mem_univ _)

theorem firstCost (a b : ℤ) (T n d : ℕ) (one : d = 1) (p : 1 ≤ n)
    (eq : b - a = 3 * (n : ℤ) + 2 * ((T : ℤ) - 1) * d) : a + 1 ≤ b := by
  rw [one] at eq
  norm_num at eq
  omega

theorem barrier (c : Link) (T : ℕ) :
    cost T flatState + 1 ≤ cost T (transport c flatState) :=
  firstCost (cost T flatState) (cost T (transport c flatState)) T
    (contacts (transport c flatState)) (total full (transport c flatState))
    (firstFull c) (touching (transport c flatState) (oppositeLink c) (firstReverse c))
    (formula T (transport c flatState) (conserved c flatState))

def firstHop := liftPort (back leftPort)
def nextHop := liftPort (⟨.north,.s2⟩,false)
def escaped := transport nextHop (transport firstHop flatState)

set_option maxHeartbeats 24000000 in
theorem beyondBarrier :
    total stock escaped = total stock flatState ∧ cost 0 escaped + 2 = cost 0 flatState := by
  have h : total stock escaped = total stock flatState :=
    (conserved _ _).trans (conserved _ _)
  have z : contacts escaped = 0 :=
    Finset.sum_eq_zero (fun i _ => (by decide : ∀ e, contact escaped e = 0) i)
  have k : total full escaped = 1 := by
    have a := book full flatState firstHop
    have b := book full (transport firstHop flatState) nextHop
    have t : total full flatState = 0 := Finset.sum_eq_zero (fun _ _ => rfl)
    change total full (transport firstHop flatState) + 0 = total full flatState + 1 at a
    change total full escaped + 1 = total full (transport firstHop flatState) + 1 at b
    omega
  have q := formula 0 escaped h
  rw [z,k] at q
  norm_num at q
  exact ⟨h,by omega⟩


/-- Re-read at every attempt. Correctness is required only for the stable suffix. -/
def retry (version : ℕ → Link → ℕ) (sample : ℕ → Link → Votes) (old : EdgeLog) :
    ℕ → EdgeLog
  | 0 => old
  | n+1 => writeIf (version n) (version (n+1)) (fun c => major (sample n c))
      (retry version sample old n)

theorem retryLaw (v : ℕ → Link → ℕ) (q : ℕ → Link → Votes) (old : EdgeLog)
    (n : ℕ) (c : Link) (a : FivePhase) (k : (dissent (q n c) a).card ≤ 2) :
    retry v q old (n+1) c = if v n c = v (n+1) c then a else retry v q old n c := by
  simp only [retry,writeIf,settle,majorLaw _ _ k]

theorem retryLimit (v : ℕ → Link → ℕ) (q : ℕ → Link → Votes) (old goal : EdgeLog)
    (h : ∀ c, ∃ N, ∀ n ≥ N, v n c = v (n+1) c ∧ (dissent (q n c) (goal c)).card ≤ 2) :
    ∃ N, ∀ n ≥ N, retry v q old n = goal := by
  choose b hb using h
  refine ⟨Finset.univ.sup b + 1,?_⟩
  intro n hn
  cases n with
  | zero => omega
  | succ m =>
    funext c
    have a : b c ≤ Finset.univ.sup b := Finset.le_sup (f := b) (Finset.mem_univ c)
    obtain ⟨e,k⟩ := hb c m (by omega)
    rw [retryLaw v q old m c (goal c) k,if_pos e]

section Stars
open CategoryTheory Opposite
open scoped CategoryTheory.Bicategory CategoryTheory.Pseudofunctor.StrongTrans
open KUOS.Architecture.DependentOriginationEtaV125 (constructed)
open KUOS.Architecture.DependentOriginationEtaV126 (observe stackEta observedKernel localAgreement orderVisible)
open KUOS.Architecture.DependentOriginationEtaV127 (localReturn retainedIff)

abbrev Patch := Set Link
def starAt (f : Polygon) : Patch := {c | touches c f = true}
def smallPatch (Y : Patch) := ∃ f, Y ⊆ starAt f

theorem starUnion (c : Link) : c ∈ starAt (tailFace c) ∧ c ∈ starAt (headFace c) := by
  simp [starAt,touches]

def starSite : GrothendieckTopology Patch where
  sieves X := {R | ∀ (Y : Patch) (i : Y ⟶ X), smallPatch Y → R i}
  top_mem' := by intro X Y i h; trivial
  pullback_stable' := by
    intro X Z R g h Y i k
    exact h Y (i ≫ g) k
  transitive' := by
    intro X R hr T h Y i k
    have p := h (Y := Y) (f := i) (hr Y i k)
    have q : T (𝟙 Y ≫ i) := p Y (𝟙 Y) k
    simpa using q

def starSieve (X : Patch) : Sieve X where
  arrows := fun {Y} _ => smallPatch Y
  downward_closed := by
    intro Y Z i h g
    obtain ⟨f,k⟩ := h
    exact ⟨f,Set.Subset.trans (leOfHom g) k⟩

theorem starCover (X : Patch) : starSieve X ∈ starSite X := fun _ _ h => h

theorem properCover : starSieve Set.univ ≠ ⊤ := by
  intro h
  have k : starSieve Set.univ (𝟙 (Set.univ : Patch)) := by rw [h]; trivial
  obtain ⟨f,a⟩ := (show smallPatch Set.univ from k)
  have t : ∀ f : Polygon, ∃ c : Link, touches c f = false := by decide
  obtain ⟨c,u⟩ := t f
  have e : touches c f = true := a (Set.mem_univ c)
  rw [u] at e
  contradiction

def starSystem : Pseudofunctor (LocallyDiscrete Patchᵒᵖ) Cat.{0,0} where
  obj _ := Cat.of Stage
  map _ := 𝟙 (Cat.of Stage)
  map₂ _ := 𝟙 (𝟙 (Cat.of Stage))
  mapId _ := Iso.refl _
  mapComp _ _ := Iso.refl _
  map₂_id _ := rfl
  map₂_comp _ _ := (Category.id_comp _).symm
  map₂_whisker_left := by
    intros
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext a
    apply Subtype.ext
    rfl
  map₂_whisker_right k h := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext a
    apply Subtype.ext
    rfl
  map₂_associator f g h := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext a
    apply Subtype.ext
    rfl
  map₂_left_unitor f := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext a
    apply Subtype.ext
    rfl
  map₂_right_unitor f := by
    apply Cat.Hom₂.ext
    apply NatTrans.ext
    funext a
    apply Subtype.ext
    rfl


def starEta := actionContext starSite starSystem
def starRecovery :
    (stackEta starSite).app starSystem ≫
      extend starSite starSystem ((constructed starSite).out starSystem) starEta ≅ starEta :=
  recoverContext starSite starSystem

def viewAt (U : Patch) : Stage ⥤ ((constructed starSite).out starSystem).val.obj ⟨op U⟩ :=
  observe starSite starSystem U

theorem visibleOrder (U : Patch) (x : Stage) (a b : x ⟶ x) :
    (viewAt U).map a ≫ (viewAt U).map b ≠ (viewAt U).map b ≫ (viewAt U).map a ↔
    ¬ localAgreement starSite starSystem U (a := x) (b := x) (a ≫ b) (b ≫ a) :=
  orderVisible starSite starSystem U (a := x) a b

theorem visibleDirection (U : Patch) (x y : Stage) (a : x ⟶ y) (ne : a.val ≠ []) :
    ¬ IsIso a ∧ (¬ IsIso ((viewAt U).map a) ↔
      ¬ localReturn starSite starSystem (X := U) (A := x) (B := y) a) :=
  ⟨directedScript a ne,retainedIff starSite starSystem (X := U) (A := x) (B := y) a⟩

/-- A triangular filling is an extension along an existing prefix. -/
theorem visibleGap (U : Patch) [(viewAt U).Full] (x y z : Stage) (a : x ⟶ y) (b : x ⟶ z) :
    (¬ ∃ d : (viewAt U).obj y ⟶ (viewAt U).obj z, (viewAt U).map a ≫ d = (viewAt U).map b) ↔
    ∀ c : y ⟶ z, ¬ localAgreement starSite starSystem U (a := x) (b := z) (a ≫ c) b := by
  have k (c : y ⟶ z) : (viewAt U).map a ≫ (viewAt U).map c = (viewAt U).map b ↔
      localAgreement starSite starSystem U (a := x) (b := z) (a ≫ c) b := by
    rw [← Functor.map_comp]
    exact observedKernel starSite starSystem U (a := x) (b := z) _ _
  constructor
  · intro h c e
    exact h ⟨_,(k c).mpr e⟩
  · rintro h ⟨d,e⟩
    exact h ((viewAt U).preimage d) ((k _).mp (by rw [Functor.map_preimage,e]))

end Stars
end
#print axioms localVote
#print axioms smoke138
#print axioms island
#print axioms neighbours
#print axioms undo
#print axioms restoreOne
#print axioms cycleEdge
#print axioms weakOrder
#print axioms flicker
#print axioms weakStep
#print axioms visits
#print axioms weakFailure
#print axioms Rate
#print axioms drift
#print axioms slip
#print axioms compensate
#print axioms entrain
#print axioms detune
#print axioms controlledLock
#print axioms relaxEdge
#print axioms ballot
#print axioms admitted
#print axioms descent
#print axioms recurringMove
#print axioms optimalTail
#print axioms contact
#print axioms contacts
#print axioms interaction
#print axioms cost
#print axioms formula
#print axioms firstFull
#print axioms firstReverse
#print axioms touching
#print axioms firstCost
#print axioms barrier
#print axioms firstHop
#print axioms nextHop
#print axioms escaped
#print axioms beyondBarrier
#print axioms retry
#print axioms retryLaw
#print axioms retryLimit
#print axioms Patch
#print axioms starAt
#print axioms smallPatch
#print axioms starUnion
#print axioms starSite
#print axioms starSieve
#print axioms starCover
#print axioms properCover
#print axioms starSystem
#print axioms starEta
#print axioms starRecovery
#print axioms viewAt
#print axioms visibleOrder
#print axioms visibleDirection
#print axioms visibleGap
end KUOS.Architecture.DependentOriginationEtaV138
