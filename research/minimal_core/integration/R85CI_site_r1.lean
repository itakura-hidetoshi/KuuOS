import R85CI
import R85CHSite
open R85CH R85CE R85CB R85CFSite
namespace R85CI
variable {I X A Y : Type} (R : X → A → Y)
structure Stage (I : Type) where
  obs : A → Prop
  regions : I → Region X
  live : I → Prop
  cover : Good (demand R obs) regions live

variable {R}
theorem weaker (s : Stage R I) (B : A → Prop) (i : sub B s.obs) :
    Good (demand R B) s.regions s.live :=
  shrink _ _ _ (more R _ _ i) s.cover

abbrev Sections (s : Stage R I) :=
  Local (demand R s.obs) s.regions (Q R s.obs) s.live

def witness (s : Stage R I) : Covers (demand R s.obs) s.regions s.live :=
  (atlasIff _ _ _).mp s.cover

noncomputable def readOut (s : Stage R I) : Sections s → Data R s.obs :=
  glue _ _ _ _ (witness s)
def writeIn (s : Stage R I) : Data R s.obs → Sections s :=
  restrictData _ _ _ _

theorem readWrite (s : Stage R I) (f : Data R s.obs) : readOut s (writeIn s f) = f :=
  globalRound _ _ _ _ (witness s) f

theorem writeRead (s : Stage R I) (v : Sections s) : writeIn s (readOut s v) = v :=
  reconstruct _ _ _ _ (witness s) v

variable {p q r s t : Stage R I}
noncomputable def carry (p q : Stage R I) (f : Data R p.obs → Data R q.obs) :
    Sections p → Sections q := fun v => writeIn q (f (readOut p v))

theorem reflects (f g : Data R p.obs → Data R q.obs) :
    carry p q f = carry p q g ↔ f = g := by
  constructor
  · intro h
    funext x
    exact congrArg (readOut q) (congrFun h (writeIn p x))
  · exact fun h => congrArg (carry p q) h

theorem dynamicPentagon
    (a : Data R p.obs → Data R q.obs) (b : Data R q.obs → Data R r.obs)
    (c : Data R r.obs → Data R s.obs) (d : Data R p.obs → Data R t.obs)
    (e : Data R t.obs → Data R s.obs) :
    carry r s c ∘ carry q r b ∘ carry p q a = carry t s e ∘ carry p t d ↔
    c ∘ b ∘ a = e ∘ d :=
  reflects (p := p) (q := s) (c ∘ b ∘ a) (e ∘ d)

noncomputable def move (p q : Stage R I) (i : sub q.obs p.obs) :
    Sections p → Sections q := carry p q (lower R _ _ i)

theorem unitLaw (p : Stage R I) : move p p (fun _ h => h) = id := by
  funext v
  exact (congrArg (writeIn p) (lowerId R p.obs (readOut p v))).trans (writeRead p v)

theorem compose (i : sub q.obs p.obs) (j : sub r.obs q.obs) :
    move q r j ∘ move p q i = move p r (fun a h => i a (j a h)) := by
  funext v
  exact congrArg (writeIn r) (lowerComp R _ _ _ j i (readOut p v))

theorem five (i : sub q.obs p.obs) (j : sub r.obs q.obs)
    (k : sub s.obs r.obs) (l : sub t.obs p.obs) (m : sub s.obs t.obs) :
    move r s k ∘ move q r j ∘ move p q i = move t s m ∘ move p t l := by
  rw [compose,compose,compose]

#print axioms weaker
#print axioms readWrite
#print axioms writeRead
#print axioms reflects
#print axioms dynamicPentagon
#print axioms unitLaw
#print axioms compose
#print axioms five
end R85CI
