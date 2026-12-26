import KanshoK2
import Mathlib.Tactic.Abel
open Kuu.F112.Physical Kansho KanshoK2 R85CI R85CL R85BE R85CFSite
namespace KanshoK3
set_option autoImplicit false
set_option maxHeartbeats 4000000

structure Env where
  live : Edge → Bool
  tag : Edge → Bool
  shift : Edge → ZMod 5

abbrev Step := Edge × Bool
abbrev Walk := Step × Step × Step
def src (s : Step) := faceAt s.1 s.2
def dst (s : Step) := faceAt s.1 (!s.2)
def closed (r : Polygon) (w : Walk) : Bool :=
  decide (src w.1 = r ∧ dst w.1 = src w.2.1 ∧ dst w.2.1 = src w.2.2 ∧
    dst w.2.2 = r ∧ r ≠ src w.2.1 ∧ r ≠ src w.2.2 ∧ src w.2.1 ≠ src w.2.2)
def enabled (s : Env) (w : Walk) :=
  s.live w.1.1 && s.live w.2.1.1 && s.live w.2.2.1
def stepValue (s : Env) (a : Step) :=
  if a.2 then -(s.shift a.1) else s.shift a.1
def loopValue (s : Env) (w : Walk) :=
  stepValue s w.1 + stepValue s w.2.1 + stepValue s w.2.2

theorem actual (a : Step) :
    edgeOnFace a.1 (src a) ∧ edgeOnFace a.1 (dst a) :=
  ⟨each_edge_on_faces _ _,each_edge_on_faces _ _⟩

def rebase (s : Env) (g : Polygon → ZMod 5) : Env :=
  { s with shift := fun e => s.shift e + delta g e false }

theorem stepRebase (s : Env) (g : Polygon → ZMod 5) (a : Step) :
    stepValue (rebase s g) a = stepValue s a + (g (dst a) - g (src a)) := by
  rcases a with ⟨e,b⟩
  cases b
  · rfl
  · simp [stepValue,rebase,delta,dst,src,neg_add_rev,add_comm]

theorem invariant (s : Env) (g : Polygon → ZMod 5) (r : Polygon) (w : Walk)
    (h : closed r w = true) : loopValue (rebase s g) w = loopValue s w := by
  simp only [closed,decide_eq_true_eq] at h
  obtain ⟨a,b,c,d,_⟩ := h
  unfold loopValue
  rw [stepRebase,stepRebase,stepRebase,a,b,c,d]
  abel

abbrev Reading := Nat × Bool × Bool
def readLoop (s : Env) (w : Walk) : Reading :=
  ((loopValue s w).val, s.tag w.1.1, s.tag w.2.2.1)
theorem readInvariant (s : Env) (g : Polygon → ZMod 5) (r : Polygon) (w : Walk)
    (h : closed r w = true) : readLoop (rebase s g) w = readLoop s w := by
  unfold readLoop
  rw [invariant s g r w h]
  rfl

def subject (v : Nat) (tag : Bool) : Subject :=
  ⟨"incident",if v = 0 then stable else obstruction,"phase","local","observed",
    if tag then "1" else "0"⟩
def leftOf (c : Reading) := subject c.1 c.2.1
def rightOf (c : Reading) := subject c.1 c.2.2
def interpret (c : Reading) := inspectPair (leftOf c) (rightOf c) true false

theorem veto (c : Reading) (bad : c.1 ≠ 0) :
    (interpret c).relation = .obstructed ∧ (interpret c).proposed = false := by
  rcases c with ⟨n,i,j⟩
  change n ≠ 0 at bad
  simp only [interpret,leftOf,rightOf,subject,if_neg bad]
  exact ⟨rfl,rfl⟩

variable (s : Env) (r : Polygon)
abbrev Paths := {w : Walk // closed r w = true ∧ enabled s w = true}
abbrev Input := Option (Paths s r)
def sense (x : Input s r) (_ : Unit) := x.map (fun w => readLoop s w.val)
def touches (f : Polygon) (w : Walk) : Prop :=
  src w.1 = f ∨ src w.2.1 = f ∨ src w.2.2 = f
def patchAt (f : Polygon) : Input s r → Prop
  | none => True
  | some t => touches f t.val
def active (f : Polygon) := ∃ t : Paths s r, touches f t.val

theorem atRoot (t : Paths s r) : touches r t.val := by
  have h := t.property.1
  simp only [closed,decide_eq_true_eq] at h
  exact Or.inl h.1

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
    localRead s r (writeIn (stage s r) (emit s r t)) = some (readLoop s t.val) := by
  unfold localRead
  rw [dif_pos (show Nonempty (Paths s r) from ⟨t⟩)]
  simp only [readWrite]
  rfl

noncomputable def origin : Origin (stage s r) r where
  History := Paths s r
  source := emit s r
  valid := fun t => enabled s t.val = true
  left := fun u => ((localRead s r u).map leftOf).getD (sample heldBasis)
  right := fun u => ((localRead s r u).map rightOf).getD (sample heldBasis)
  checked := fun u => (localRead s r u).isSome
  spent := fun _ => false

theorem readingBridge (t : Paths s r) :
    derivedNote (stage s r) (origin s r) t = interpret (readLoop s t.val) := by
  simp only [derivedNote,localView,origin,decodeEmit]
  rfl

theorem selfGenerated (t : Paths s r) :
    contemplate (stage s r) (stage s r) (origin s r) (fun _ _ h => h)
      (observed (stage s r) (stage s r) (origin s r) (fun _ _ h => h) t)
      (interpret (readLoop s t.val)) (interpret (readLoop s t.val)).proposed := by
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

theorem noInverse {Y : Type} (x y : Paths s r)
    (same : readLoop s x.val = readLoop s y.val) (ne : x ≠ y) (post : Reading → Y) :
    ¬ ∃ d : Y → Paths s r, ∀ t, d (post (readLoop s t.val)) = t :=
  R85CT.noInverse (fun t : Paths s r => readLoop s t.val) x y same ne post

theorem tagLoss {Y : Type} (x y : Paths s r)
    (same : loopValue s x.val = loopValue s y.val)
    (diff : (readLoop s x.val).2 ≠ (readLoop s y.val).2) (post : ZMod 5 → Y) :
    ¬ ∃ d : Y → Bool × Bool, ∀ t : Paths s r,
        d (post (loopValue s t.val)) = (readLoop s t.val).2 :=
  R85CT.noGo (fun t : Paths s r => loopValue s t.val)
    (fun t => (readLoop s t.val).2) x y same diff post

-- A local decoder uses the actual member path, not a choice of global observer.
def atFace (f : Polygon) (t : Paths s r) (hf : touches f t.val)
    (u : Sections (stage s r)) : Option Reading :=
  decodeQ s r (u.val f ⟨t,hf⟩ (some t) none (distinguish s r t) hf True.intro)

theorem atFaceCorrect (f : Polygon) (t : Paths s r) (hf : touches f t.val)
    (x : Paths s r) :
    atFace s r f t hf (writeIn (stage s r) (emit s r x)) =
      some (readLoop s x.val) := rfl

theorem localAgreement (f : Polygon) (t : Paths s r) (hf : touches f t.val)
    (x : Paths s r) :
    atFace s r f t hf (writeIn (stage s r) (emit s r x)) =
      localRead s r (writeIn (stage s r) (emit s r x)) :=
  (atFaceCorrect s r f t hf x).trans (decodeEmit s r x).symm

theorem sameSection (x y : Paths s r) :
    writeIn (stage s r) (emit s r x) = writeIn (stage s r) (emit s r y) ↔
    readLoop s x.val = readLoop s y.val := by
  constructor
  · intro e
    exact Option.some.inj ((decodeEmit s r x).symm.trans
      ((congrArg (localRead s r) e).trans (decodeEmit s r y)))
  · intro e
    apply congrArg (writeIn (stage s r))
    funext i j h
    apply Quotient.sound
    intro a _
    change some (readLoop s x.val) = some (readLoop s y.val)
    rw [e]

theorem separated (x y : Paths s r) (ne : x ≠ y) (same : readLoop s x.val = readLoop s y.val) :
    ∃ a b : R85CM.Fill (stage s r) (emit s r) (writeIn (stage s r) (emit s r x)),
      a ≠ b := by
  refine ⟨⟨x,rfl⟩,⟨y,((sameSection s r x y).mpr same).symm⟩,?_⟩
  intro e
  exact ne (congrArg Subtype.val e)
#print axioms actual
#print axioms stepRebase
#print axioms invariant
#print axioms readInvariant
#print axioms veto
#print axioms atRoot
#print axioms containsRoot
#print axioms supportIff
#print axioms decodeEmit
#print axioms readingBridge
#print axioms selfGenerated
#print axioms unsupported
#print axioms noInverse
#print axioms tagLoss
#print axioms atFaceCorrect
#print axioms localAgreement
#print axioms sameSection
#print axioms separated
end KanshoK3
