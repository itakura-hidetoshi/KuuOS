/-!
T1564 1.1 に触発された形式例。仏教上の無生や縁起を証明するものではない。
Standalone candidate. 実行状態は ../verification/index.jsonl に記録する。
-/

namespace KuuOS.MadhyamakaReading.Ch01V01

theorem projection_barrier {W R A : Type} (q : W → R) (outcome : W → A)
    (u v : W) (same : q u = q v) (diff : outcome u ≠ outcome v) :
    ¬ ∃ rule : R → A, ∀ w : W, rule (q w) = outcome w := by
  intro hf
  obtain ⟨rule, h⟩ := hf
  exact diff ((h u).symm.trans ((congrArg rule same).trans (h v)))

def warranted (w : Bool × Bool) : Bool :=
  w.1 && w.2

theorem observation_only_not_sufficient :
    ¬ ∃ rule : Bool → Bool, ∀ w : Bool × Bool, rule w.1 = warranted w := by
  exact projection_barrier Prod.fst warranted
    (true, true) (true, false) rfl (by decide)

theorem locally_warranted : warranted (true, true) = true := rfl

#print axioms projection_barrier
#print axioms observation_only_not_sufficient

end KuuOS.MadhyamakaReading.Ch01V01
