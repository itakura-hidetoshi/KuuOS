import Replay
open Kuu.F112.Physical Kansho KanshoK2 R85CI R85CL R85BE R85CFSite
open KanshoK3 (Env Step Walk src dst stepValue Reading interpret leftOf rightOf)
namespace KanshoK4
set_option autoImplicit false
set_option maxHeartbeats 6000000

def joins : Polygon → List Step → Polygon → Prop
  | x, [], y => x = y
  | x, a::l, y => src a = x ∧ joins (dst a) l y

def total (s : Env) (l : List Step) := (l.map (stepValue s)).sum

theorem joinAppend (x y z : Polygon) (l m : List Step)
    (h : joins x l y) (k : joins y m z) : joins x (l ++ m) z := by
  induction l generalizing x with
  | nil => change x = y at h; subst x; exact k
  | cons a l ih => exact ⟨h.1,ih _ h.2⟩

theorem along (s : Env) (g : Polygon → ZMod 5) (x y : Polygon) (l : List Step)
    (h : joins x l y) :
    total (KanshoK3.rebase s g) l = total s l + (g y - g x) := by
  induction l generalizing x with
  | nil => change x = y at h; subst x; simp [total]
  | cons a l ih =>
    change src a = x ∧ joins (dst a) l y at h
    change stepValue (KanshoK3.rebase s g) a + total (KanshoK3.rebase s g) l = stepValue s a + total s l + (g y - g x)
    rw [KanshoK3.stepRebase,ih _ h.2,h.1]
    abel

def mark (s : Env) (l : List Step) : Reading :=
  ((total s l).val,(l.head?.map (fun a => s.tag a.1)).getD false,
    (l.getLast?.map (fun a => s.tag a.1)).getD false)

theorem reframe (s : Env) (g : Polygon → ZMod 5) (r : Polygon) (l : List Step)
    (h : joins r l r) : mark (KanshoK3.rebase s g) l = mark s l := by
  unfold mark
  rw [along s g r r l h,sub_self,add_zero]
  rfl

def three (w : Walk) : List Step := [w.1,w.2.1,w.2.2]

theorem extendK3 (s : Env) (w : Walk) : mark s (three w) = KanshoK3.readLoop s w := by
  have e : total s (three w) = KanshoK3.loopValue s w := by
    simp [total,three,KanshoK3.loopValue,add_assoc]
  unfold mark
  rw [e]
  rfl

def up (s : Env) (l : List Step) := l.all (fun a => s.live a.1)
def eligible (r : Polygon) (l : List Step) := l ≠ [] ∧ joins r l r

theorem triangleValid (s : Env) (r : Polygon) (t : KanshoK3.Paths s r) :
    eligible r (three t.val) ∧ up s (three t.val) = true := by
  have h := t.property.1
  simp only [KanshoK3.closed,decide_eq_true_eq] at h
  refine ⟨⟨by simp [three],h.1,h.2.1.symm,h.2.2.1.symm,h.2.2.2.1⟩,?_⟩
  simpa [up,three,KanshoK3.enabled,and_assoc] using t.property.2

variable (s : Env) (r : Polygon)
abbrev Paths := {l : List Step // eligible r l ∧ up s l = true}
abbrev Input := Option (Paths s r)
def sense (x : Input s r) (_ : Unit) := x.map (fun w => mark s w.val)
def touches (f : Polygon) (l : List Step) : Prop := ∃ a ∈ l, src a = f
def patchAt (f : Polygon) : Input s r → Prop
  | none => True
  | some t => touches f t.val
def active (f : Polygon) := ∃ t : Paths s r, touches f t.val

theorem atRoot (t : Paths s r) : touches r t.val := by
  rcases t with ⟨l,⟨ne,h⟩,_⟩
  cases l with
  | nil => exact False.elim (ne rfl)
  | cons a l => exact ⟨a,by simp, h.1⟩

theorem containsRoot (x : Input s r) : patchAt s r r x := by
  cases x with
  | none => trivial
  | some t => exact atRoot s r t

def stage : Stage (sense s r) Polygon where
  obs := fun _ => True
  regions := patchAt s r
  live := active s r
  cover := by
    apply (atlasIff _ _ _).mpr
    intro x y d
    refine ⟨r,?_,containsRoot s r x,containsRoot s r y⟩
    cases x with
    | some t => exact ⟨t,atRoot s r t⟩
    | none =>
      cases y with
      | some t => exact ⟨t,atRoot s r t⟩
      | none => exact False.elim (d (fun _ _ => rfl))

theorem supportIff : (∃ f, (stage s r).live f) ↔ Nonempty (Paths s r) := by
  constructor
  · rintro ⟨_,t,_⟩
    exact ⟨t⟩
  · rintro ⟨t⟩
    exact ⟨r,t,atRoot s r t⟩

def emit (t : Paths s r) : Data (sense s r) (stage s r).obs :=
  fun _ _ _ => Quotient.mk (W (sense s r) (stage s r).obs) (some t)

def distinguish (t : Paths s r) :
    demand (sense s r) (stage s r).obs (some t) none := by
  intro h
  have eq := h () True.intro
  cases eq

def decodeQ : R85CB.Q (sense s r) (stage s r).obs → Option Reading :=
  Quotient.lift (fun x => sense s r x ()) (fun _ _ h => h () True.intro)

noncomputable def localRead (u : Sections (stage s r)) : Option Reading := by
  classical
  exact if h : Nonempty (Paths s r) then
    let t := Classical.choice h
    decodeQ s r (readOut (stage s r) u (some t) none (distinguish s r t))
  else none

theorem decodeEmit (t : Paths s r) :
    localRead s r (writeIn (stage s r) (emit s r t)) = some (mark s t.val) := by
  unfold localRead
  rw [dif_pos (show Nonempty (Paths s r) from ⟨t⟩)]
  simp only [readWrite]
  rfl

noncomputable def origin : Origin (stage s r) r where
  History := Paths s r
  source := emit s r
  valid := fun t => up s t.val = true
  left := fun u => ((localRead s r u).map leftOf).getD (sample heldBasis)
  right := fun u => ((localRead s r u).map rightOf).getD (sample heldBasis)
  checked := fun u => (localRead s r u).isSome
  spent := fun _ => false

theorem readingBridge (t : Paths s r) :
    derivedNote (stage s r) (origin s r) t = interpret (mark s t.val) := by
  simp only [derivedNote,localView,origin,decodeEmit]
  rfl

theorem selfGenerated (t : Paths s r) :
    contemplate (stage s r) (stage s r) (origin s r) (fun _ _ h => h)
      (observed (stage s r) (stage s r) (origin s r) (fun _ _ h => h) t)
      (interpret (mark s t.val)) (interpret (mark s t.val)).proposed := by
  rw [← readingBridge s r t]
  have inj : Function.Injective (ship (stage s r) (stage s r) (fun _ _ h => h)) := by
    rw [dynamicUnit]
    exact Function.injective_id
  exact derivedEnough (stage s r) (stage s r) (origin s r) (fun _ _ h => h) inj t t.property.2

theorem unsupported (off : ¬ Nonempty (Paths s r)) (u : Sections (stage s r))
    (n : Note) (b : Bool) :
    ¬ contemplate (stage s r) (stage s r) (origin s r) (fun _ _ h => h) u n b := by
  intro h
  obtain ⟨t,_⟩ := h.1
  exact off ⟨t.val⟩


theorem patchGrows (v : Env) (more : ∀ a, s.live a = true → v.live a = true)
    (f : Polygon) (h : active s r f) : active v r f := by
  obtain ⟨t,ht⟩ := h
  refine ⟨⟨t.val,t.property.1,List.all_eq_true.mpr ?_⟩,ht⟩
  intro a m
  exact more _ (List.all_eq_true.mp t.property.2 a m)

theorem allOff (off : ∀ a, s.live a = false) (f : Polygon) : ¬ active s r f := by
  rintro ⟨t,a,m,_⟩
  have e : s.live a.1 = true := List.all_eq_true.mp t.property.2 a m
  rw [off] at e
  contradiction

def localTag (t : Paths s r) := (mark s t.val).2
def phase (t : Paths s r) := (mark s t.val).1
def channel (i : Bool) (t : Paths s r) :=
  if i then (localTag s r t).1 else (localTag s r t).2
def validRule (B : Bool → Prop) :=
  ∃ d : Nat × (Subtype B → Bool) → Bool × Bool,
    ∀ t, d (phase s r t,R85CU.extra (channel s r) B t) = localTag s r t

theorem deriveRule (B : Bool → Prop) :
    validRule s r B ↔ ∀ x y, phase s r x = phase s r y →
      localTag s r x ≠ localTag s r y → ∃ i, B i ∧ channel s r i x ≠ channel s r i y :=
  R85CU.hitIff (phase s r) (localTag s r) (channel s r) B (false,false)

theorem optimal (cost : (Bool → Prop) → Nat) :
    ∃ B, validRule s r B ∧ ∀ C, validRule s r C → cost B ≤ cost C := by
  apply R85CU.leastCost
  refine ⟨fun _ => True,?_⟩
  exact ⟨fun z => (z.2 ⟨true,trivial⟩,z.2 ⟨false,trivial⟩),fun _ => rfl⟩

-- Observers are supported fibres, not persistent identifiers.
def born (o : Bool × Bool) := ∃ t : Paths s r, localTag s r t = o
theorem birthIff : (∃ o, born s r o) ↔ (stage s r).live r := by
  constructor
  · rintro ⟨_,t,_⟩
    exact ⟨t,atRoot s r t⟩
  · rintro ⟨t,_⟩
    exact ⟨_,t,rfl⟩

theorem splitIff {X Y Z : Type} (old : X → Y) (fresh : X → Z) (z : Z) :
    (∃ x y, old x = old y ∧ fresh x ≠ fresh y) ↔
    ¬ ∃ d : Y → Z, ∀ t, d (old t) = fresh t := by
  classical
  rw [R85CT.descends old fresh z]
  constructor
  · rintro ⟨x,y,e,n⟩ h
    exact n (h x y e)
  · intro h
    apply Classical.byContradiction
    intro k
    exact h (fun x y e => Classical.byContradiction (fun n => k ⟨x,y,e,n⟩))

-- Every iteration is supported by the current root; no memoized truth.
def agreed (o : Bool × Bool) :=
  Arises (fun l => eligible r l ∧ up s l = true) (fun _ => ())
    (fun l => (mark s l).2) (fun l => (mark s l).1) () o 0

def again (o : Bool × Bool) : Nat → Prop
  | 0 => agreed s r o
  | n+1 => Arises (fun l => eligible r l ∧ up s l = true) (fun _ => ())
      (fun l => (mark s l).2) (fun _ => again o n) () o True

theorem fixedSupport (o : Bool × Bool) (n : Nat) :
    again s r o n ↔ agreed s r o := by
  induction n with
  | zero => exact Iff.rfl
  | succ n ih =>
    rw [again,noPrivilegedReader]
    constructor
    · rintro ⟨⟨l,h⟩,k⟩
      exact ih.mp (Eq.mpr (k l h).2 trivial)
    · intro h
      unfold agreed at h
      have k := (noPrivilegedReader _ _ _ _ _).mp h
      exact ⟨k.1,fun l e => ⟨(k.2 l e).1,propext (iff_true_intro (ih.mpr h))⟩⟩

theorem inversion (n : Nat) (b : Bool) :
    reflectN Bool.not (n+2) b = reflectN Bool.not n b :=
  twoSteps _ b (by decide) n

section Higher
open R85CN R85CO
variable (H : Sections (stage s r) → Type)
theorem retainHigher (x : Sections (stage s r)) (a b : H x)
    (diff : a ≠ b) : pack (stage s r) H x a ≠ pack (stage s r) H x b :=
  fun e => diff ((representation (stage s r) H x).injective e)

theorem obstruction (x : Sections (stage s r)) :
    IsEmpty (Rep (stage s r) H x) ↔ IsEmpty (H x) := by
  let e := representation (stage s r) H x
  exact ⟨fun h => ⟨fun a => h.false (e a)⟩,fun h => ⟨fun a => h.false (e.symm a)⟩⟩
end Higher

theorem noReconstruction {Y : Type} (x y : Paths s r)
    (same : mark s x.val = mark s y.val) (ne : x ≠ y) (post : Reading → Y) :
    ¬ ∃ d : Y → Paths s r, ∀ t, d (post (mark s t.val)) = t :=
  R85CT.noInverse (fun t : Paths s r => mark s t.val) x y same ne post

-- Change the actual observation alphabet on the same root. Keep the underlying witnesses.
def masked (cut : Reading → Reading) (x : Input s r) (a : Unit) :=
  (sense s r x a).map cut
def reduced (cut : Reading → Reading) : Stage (masked s r cut) Polygon where
  obs := fun _ => True
  regions := patchAt s r
  live := active s r
  cover := by
    apply (atlasIff _ _ _).mpr
    intro x y d
    apply R85CI.witness (stage s r) x y
    intro e
    exact d (fun a h => congrArg (Option.map cut) (e a h))

def forward (cut : Reading → Reading) : Link (stage s r) (reduced s r cut) :=
  fun _ _ h a ha => congrArg (Option.map cut) (h a ha)

theorem reverseLink (cut : Reading → Reading) :
    Link (reduced s r cut) (stage s r) ↔
      ∀ x y : Paths s r, cut (mark s x.val) = cut (mark s y.val) →
        mark s x.val = mark s y.val := by
  constructor
  · intro h x y eq
    have k := h (some x) (some y) (fun _ _ => congrArg some eq) () True.intro
    change some (mark s x.val) = some (mark s y.val) at k
    exact Option.some.inj k
  · intro same x y eq a _
    have h := eq a True.intro
    cases x with
    | none =>
      cases y with
      | none => rfl
      | some y => cases h
    | some x =>
      cases y with
      | none => cases h
      | some y =>
        change some (cut (mark s x.val)) = some (cut (mark s y.val)) at h
        exact congrArg some (same x y (Option.some.inj h))

theorem changeObstruction (cut : Reading → Reading)
    (back : Link (reduced s r cut) (stage s r))
    {Z : Type} (face : Z → Data (sense s r) (stage s r).obs) (x : Sections (stage s r)) :
    IsEmpty (R85CM.Fill (stage s r) face x) ↔
      IsEmpty (R85CM.Fill (reduced s r cut)
        (R85CM.pushFace (stage s r) (reduced s r cut) (forward s r cut) face)
        (ship (stage s r) (reduced s r cut) (forward s r cut) x)) := by
  have ret : Function.LeftInverse (ship (reduced s r cut) (stage s r) back)
      (ship (stage s r) (reduced s r cut) (forward s r cut)) :=
    fun z => congrFun (dynamicRound _ _ (forward s r cut) back) z
  exact R85CM.obstructionIff _ _ _ ret.injective face x

theorem mappedEvidence (cut : Reading → Reading)
    {Z : Type} (face : Z → Data (sense s r) (stage s r).obs) (x : Sections (stage s r)) :
    Function.Injective (R85CM.generated (stage s r) (reduced s r cut)
      (forward s r cut) face x) :=
  R85CM.evidenceFaithful _ _ _ face x

theorem noStale (v : Env) (off : ¬ Nonempty (Paths v r)) (o : Bool × Bool)
    (n : Nat) : ¬ again v r o n := by
  intro h
  have a := (fixedSupport v r o n).mp h
  obtain ⟨t,_⟩ := a.1
  exact off ⟨t⟩

def guardedRead (current : Bool) (cached : Option Reading) :=
  if current then cached else none

theorem revoked (cached : Option Reading) : guardedRead false cached = none := rfl

theorem safeRead (current : Bool) (cached : Option Reading) (actual : Reading)
    (sound : current = true → cached = some actual) (v : Reading)
    (used : guardedRead current cached = some v) : v = actual := by
  cases current with
  | false => cases used
  | true => exact Option.some.inj (used.symm.trans (sound rfl))

theorem lagCost (ticks volume reads : Nat) (limit : reads ≤ 2) :
    2 * volume + ticks * reads * volume ≤ (ticks+1) * 2 * volume := by
  have h := Nat.mul_le_mul_right volume (Nat.mul_le_mul_left ticks limit)
  rw [Nat.add_mul, Nat.one_mul, Nat.add_mul]
  omega

-- Across a simultaneous snapshot the tag belongs to a physical edge.
-- Distinct histories can use one tag and retain all their other evidence.
def lastOr (a : Step) (l : List Step) := ((a::l).getLast?).getD a

def exposed (batch : List (Step × List Step)) (e : Edge) : Prop :=
  ∃ w ∈ batch, w.1.1 = e ∨ (lastOr w.1 w.2).1 = e

def signature (tag : Edge → Bool) (w : Step × List Step) :=
  (tag w.1.1,tag (lastOr w.1 w.2).1)

theorem endpointMark (w : Step × List Step) :
    (mark s (w.1::w.2)).2 = signature s.tag w := by
  unfold mark signature lastOr
  have ne : (w.1::w.2).getLast? ≠ none := by simp
  cases h : (w.1::w.2).getLast? with
  | none => exact False.elim (ne h)
  | some b => rfl

def sufficient (batch : List (Step × List Step)) (observe : Edge → Prop) :=
  ∀ a b : Edge → Bool, (∀ e, observe e → a e = b e) →
    ∀ w ∈ batch, signature a w = signature b w

theorem physicalMinimum (batch : List (Step × List Step)) (observe : Edge → Prop) :
    sufficient batch observe ↔ ∀ e, exposed batch e → observe e := by
  classical
  constructor
  · rintro ok e ⟨w,hw,side⟩
    by_contra absent
    have same : ∀ i, observe i → false = decide (i = e) := by
      intro i hi
      have n : i ≠ e := fun h => absent (h ▸ hi)
      simp [n]
    have v := ok (fun _ => false) (fun i => decide (i = e)) same w hw
    rcases side with h|h
    · have c := congrArg Prod.fst v
      simp [signature,h] at c
    · have c := congrArg Prod.snd v
      simp [signature,h] at c
  · intro cover a b eq w hw
    exact Prod.ext (eq _ (cover _ ⟨w,hw,Or.inl rfl⟩))
      (eq _ (cover _ ⟨w,hw,Or.inr rfl⟩))

theorem uniqueMinimum (batch : List (Step × List Step)) (observe : Edge → Prop) :
    (sufficient batch observe ∧ ∀ p, sufficient batch p → ∀ e, observe e → p e) ↔
      observe = exposed batch := by
  have ok := (physicalMinimum batch (exposed batch)).mpr (fun _ h => h)
  constructor
  · rintro ⟨a,b⟩
    funext e
    exact propext ⟨b _ ok e,(physicalMinimum batch observe).mp a e⟩
  · rintro rfl
    exact ⟨ok,fun p h => (physicalMinimum batch p).mp h⟩

theorem hiddenNoGo {Y : Type} (batch : List (Step × List Step)) (observe : Edge → Prop)
    (miss : ∃ e, exposed batch e ∧ ¬ observe e) (post : (Subtype observe → Bool) → Y) :
    ¬ ∃ d : Y → (Step × List Step) → Bool × Bool,
      ∀ tag : Edge → Bool, ∀ w ∈ batch,
        d (post (fun i => tag i.val)) w = signature tag w := by
  rintro ⟨d,h⟩
  obtain ⟨e,he,n⟩ := miss
  apply n
  refine (physicalMinimum batch observe).mp ?_ e he
  intro a b same w hw
  have k : (fun i : Subtype observe => a i.val) = (fun i => b i.val) :=
    funext (fun i => same _ i.property)
  exact (h a w hw).symm.trans ((congrArg (fun z => d (post z) w) k).trans (h b w hw))

section Attested
open R85CN R85CO
variable (H : Sections (stage s r) → Type)

abbrev siteOf (t : Paths s r) := writeIn (stage s r) (emit s r t)
abbrev Witnessed := Σ t : Paths s r, H (siteOf s r t)
abbrev Presented := Σ t : Paths s r, Rep (stage s r) H (siteOf s r t)

noncomputable def present (w : Witnessed s r H) : Presented s r H :=
  ⟨w.1, (representation (stage s r) H (siteOf s r w.1)) w.2⟩

noncomputable def unpackAt (w : Presented s r H) : Witnessed s r H :=
  ⟨w.1, (representation (stage s r) H (siteOf s r w.1)).symm w.2⟩

theorem recoverAt (w : Witnessed s r H) :
    unpackAt s r H (present s r H w) = w := by
  obtain ⟨t,a⟩ := w
  simp [unpackAt,present]
  exact (representation (stage s r) H (siteOf s r t)).symm_apply_apply a

theorem presentAt (w : Presented s r H) :
    present s r H (unpackAt s r H w) = w := by
  obtain ⟨t,a⟩ := w
  simp [unpackAt,present]
  exact (representation (stage s r) H (siteOf s r t)).apply_symm_apply a

-- A missing fibre must not be silently dropped before checking all paths.
def attested (o : Bool × Bool) :=
  (∀ t : Paths s r, Nonempty (Rep (stage s r) H (siteOf s r t))) ∧
  ∃ _ : Presented s r H, ∀ w : Presented s r H,
    localTag s r w.1 = o ∧ phase s r w.1 = 0

theorem attestedIff (o : Bool × Bool) :
    attested s r H o ↔
      (∀ t : Paths s r, Nonempty (H (siteOf s r t))) ∧ agreed s r o := by
  unfold agreed
  rw [noPrivilegedReader]
  constructor
  · rintro ⟨cover,w,k⟩
    refine ⟨fun t => (cover t).map (representation (stage s r) H (siteOf s r t)).symm,
      ⟨w.1.val,w.1.property⟩,?_⟩
    intro l hl
    let t : Paths s r := ⟨l,hl⟩
    obtain ⟨a⟩ := cover t
    exact k ⟨t,a⟩
  · rintro ⟨cover,⟨l,hl⟩,k⟩
    let t : Paths s r := ⟨l,hl⟩
    obtain ⟨a⟩ := cover t
    exact ⟨fun u => (cover u).map (representation (stage s r) H (siteOf s r u)),
      present s r H ⟨t,a⟩,fun w => k w.1.val w.1.property⟩

theorem attestedAgain (o : Bool × Bool) (n : Nat) :
    attested s r H o ↔
      (∀ t : Paths s r, Nonempty (H (siteOf s r t))) ∧ again s r o n := by
  rw [fixedSupport,attestedIff]

theorem missingAt (t : Paths s r) (h : IsEmpty (H (siteOf s r t))) (o : Bool × Bool) :
    ¬ attested s r H o := by
  intro ok
  obtain ⟨a⟩ := ((attestedIff s r H o).mp ok).1 t
  exact h.false a

theorem witnessNoGo {Y : Type} (t : Paths s r) (a b : H (siteOf s r t))
    (ne : a ≠ b) (post : Paths s r → Y) :
    ¬ ∃ d : Y → Presented s r H, ∀ w : Presented s r H, d (post w.1) = w := by
  have diff : present s r H ⟨t,a⟩ ≠ present s r H ⟨t,b⟩ := by
    intro eq
    have e := congrArg (unpackAt s r H) eq
    rw [recoverAt,recoverAt] at e
    exact ne (eq_of_heq (Sigma.mk.inj e).2)
  exact R85CT.noInverse (fun w : Presented s r H => w.1) (present s r H ⟨t,a⟩) (present s r H ⟨t,b⟩) rfl diff post
end Attested
#print axioms joinAppend
#print axioms along
#print axioms reframe
#print axioms extendK3
#print axioms triangleValid
#print axioms atRoot
#print axioms containsRoot
#print axioms supportIff
#print axioms decodeEmit
#print axioms readingBridge
#print axioms selfGenerated
#print axioms unsupported
#print axioms patchGrows
#print axioms allOff
#print axioms deriveRule
#print axioms optimal
#print axioms birthIff
#print axioms splitIff
#print axioms fixedSupport
#print axioms inversion
#print axioms retainHigher
#print axioms obstruction
#print axioms noReconstruction
#print axioms reverseLink
#print axioms changeObstruction
#print axioms mappedEvidence
#print axioms noStale
#print axioms revoked
#print axioms safeRead
#print axioms lagCost
#print axioms endpointMark
#print axioms physicalMinimum
#print axioms uniqueMinimum
#print axioms hiddenNoGo
#print axioms recoverAt
#print axioms presentAt
#print axioms attestedIff
#print axioms attestedAgain
#print axioms missingAt
#print axioms witnessNoGo
end KanshoK4
