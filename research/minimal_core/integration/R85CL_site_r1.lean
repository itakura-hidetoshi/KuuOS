import R85CL
import R85CKSite
open R85CI R85CJ R85CK R85BE R85CB R85CE
namespace R85CL
variable {X A Y I : Type} {R S T : X → A → Y}
variable (p : Stage R I) (q : Stage S I) (r : Stage T I)

def Link := ∀ x y, (W R p.obs).r x y → (W S q.obs).r x y

def remap (h : Link p q) : Q R p.obs → Q S q.obs :=
  Quotient.lift (Quotient.mk (W S q.obs)) (fun x y e => Quotient.sound (h x y e))

def convertData (h : Link p q) (f : Data R p.obs) : Data S q.obs :=
  fun x y d => remap p q h (f x y (fun e => d (h x y e)))

noncomputable def ship (h : Link p q) (v : Sections p) : Sections q :=
  writeIn q (convertData p q h (readOut p v))

theorem dynamicComp (h : Link p q) (k : Link q r) :
    ship q r k ∘ ship p q h = ship p r (fun x y e => k x y (h x y e)) := by
  funext v
  change writeIn r (convertData q r k (readOut q (writeIn q
    (convertData p q h (readOut p v))))) = _
  rw [readWrite]
  unfold ship
  apply congrArg (writeIn r)
  funext x y d
  have key (z : Q R p.obs) : remap q r k (remap p q h z) =
      remap p r (fun a b e => k a b (h a b e)) z :=
    Quotient.inductionOn z (fun _ => rfl)
  exact key (readOut p v x y (fun e => d (k x y (h x y e))))

theorem fixed (u : Stage R I) (h : ReflectsW R p.obs u.obs) :
    ship p u h = send p u h := by
  funext v
  unfold ship send restore carry
  apply congrArg (writeIn u)
  funext x y d
  have key (z : Q R p.obs) : remap p u h z = back R p.obs u.obs h z :=
    Quotient.inductionOn z (fun _ => rfl)
  exact key (readOut p v x y (fun e => d (h x y e)))

theorem dynamicUnit : ship p p (fun _ _ e => e) = id :=
  (fixed p p (fun _ _ e => e)).trans (sendUnit p)

theorem dynamicRound (h : Link p q) (k : Link q p) :
    ship q p k ∘ ship p q h = id :=
  (dynamicComp p q p h k).trans (dynamicUnit p)

inductive Route (p : Stage R I) :
    {U : X → A → Y} → (v : Stage U I) → (Sections p → Sections v) → Prop where
  | start : Route p p id
  | extend {U V : X → A → Y} {v : Stage U I} {w : Stage V I}
      {f : Sections p → Sections v} (h : Link v w) :
      Route p v f → Route p w (ship v w h ∘ f)

theorem collapse {f : Sections p → Sections q} (path : Route p q f) :
    ∃ h : Link p q, f = ship p q h := by
  induction path with
  | start => exact ⟨fun _ _ e => e,(dynamicUnit p).symm⟩
  | extend h _ ih =>
    obtain ⟨k,rfl⟩ := ih
    exact ⟨fun x y e => h x y (k x y e),dynamicComp _ _ _ k h⟩

theorem independent {f g : Sections p → Sections q}
    (a : Route p q f) (b : Route p q g) : f = g := by
  obtain ⟨h,e⟩ := collapse p q a
  obtain ⟨k,d⟩ := collapse p q b
  exact e.trans d.symm

theorem refinement (u v : Stage R I)
    (cover : R85CH.Good (demand R (both p.obs u.obs)) v.regions v.live)
    (h : ReflectsW R p.obs u.obs) :
    move (common p u v cover) u (fun _ c => Or.inr c) ∘
      send p (common p u v cover) ((unionIff R p.obs u.obs).mpr h) =
    ship p u h :=
  (viaCommon p u v cover h).trans (fixed p u h).symm

section Evidence
variable {D E F : Type} {H : D → Type} {K : E → Type} {L : F → Type}

def liftH (f : D → E) (a : ∀ x, H x → K (f x)) : Sigma H → Sigma K :=
  fun z => ⟨f z.1,a z.1 z.2⟩

theorem historyComp (f : D → E) (g : E → F)
    (a : ∀ x, H x → K (f x)) (b : ∀ y, K y → L (g y)) :
    liftH (H := K) (K := L) g b ∘ liftH (H := H) (K := K) f a = liftH (H := H) (K := L) (g ∘ f) (fun x z => b (f x) (a x z)) := rfl

theorem historyIff (f : D → E) (a b : ∀ x, H x → K (f x)) :
    liftH (H := H) (K := K) f a = liftH (H := H) (K := K) f b ↔ ∀ x z, a x z = b x z := by
  constructor
  · intro e x z
    have h : (⟨f x,a x z⟩ : Sigma K) = ⟨f x,b x z⟩ :=
      congrFun e ⟨x,z⟩
    exact eq_of_heq (Sigma.mk.inj h).2
  · intro e
    have same : a = b := funext fun x => funext (e x)
    rw [same]

theorem obstruction (f : D → E) (x : D) (noneHere : IsEmpty (K (f x)))
    (a : ∀ y, H y → K (f y)) : IsEmpty (H x) :=
  ⟨fun z => noneHere.false (a x z)⟩

theorem routeHistory {f g : Sections p → Sections q}
    (u : Route p q f) (v : Route p q g)
    {B : Sections p → Type} {C : Sections q → Type}
    (a : ∀ x, B x → C (f x)) (b : ∀ x, B x → C (g x)) :
    liftH (H := B) (K := C) f a = liftH (H := B) (K := C) g b ↔ ∀ x z, HEq (a x z) (b x z) := by
  have e := independent p q u v
  subst g
  rw [historyIff (H := B) (K := C)]
  exact ⟨fun h x z => heq_of_eq (h x z),fun h x z => eq_of_heq (h x z)⟩
end Evidence
#print axioms dynamicComp
#print axioms fixed
#print axioms dynamicUnit
#print axioms dynamicRound
#print axioms collapse
#print axioms independent
#print axioms refinement
#print axioms historyComp
#print axioms historyIff
#print axioms obstruction
#print axioms routeHistory
end R85CL
