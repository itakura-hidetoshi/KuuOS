import R85CJ
import R85CISite
open R85CI R85CB R85CE
namespace R85CJ
variable {X A Y I : Type} {R : X → A → Y} (p q : Stage R I)
noncomputable def restore (h : ReflectsW R q.obs p.obs) :=
  carry q p (raiseData R q.obs p.obs h)

theorem restoreMove (i : sub q.obs p.obs) (h : ReflectsW R q.obs p.obs)
    (v : Sections p) : restore p q h (move p q i v) = v := by
  unfold restore move carry
  rw [readWrite, upDown, writeRead]

theorem moveRestore (i : sub q.obs p.obs) (h : ReflectsW R q.obs p.obs)
    (v : Sections q) : move p q i (restore p q h v) = v := by
  unfold restore move carry
  rw [readWrite, downUp, writeRead]

theorem localIff (i : sub q.obs p.obs) :
    Function.Injective (move p q i) ↔ ReflectsW R q.obs p.obs := by
  constructor
  · intro inj
    apply (faithIff R q.obs p.obs i).mp
    intro f g e
    have same : move p q i (writeIn p f) = move p q i (writeIn p g) := by
      unfold move carry
      rw [readWrite, readWrite, e]
    simpa only [readWrite] using congrArg (readOut p) (inj same)
  · intro h u v e
    exact (restoreMove p q i h u).symm.trans
      ((congrArg (restore p q h) e).trans (restoreMove p q i h v))

#print axioms restoreMove
#print axioms moveRestore
#print axioms localIff
end R85CJ
