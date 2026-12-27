import R85BO
namespace R85BP
open R85BO
variable {N V X A : Type}

def Ready (saved live : V) (g : N → Option N) (fault : (N → Prop) → Prop) :=
  saved = live ∧ ∀ d, fault d → Fits (fun x => ∃ p, d p ∧ g p = some x)

def One (d : N → Prop) := ∃ p, ∀ q, d q ↔ q = p

theorem singleReady (v : V) (g : N → Option N) :
    Ready v v g One := by
  refine ⟨rfl, ?_⟩
  intro d h
  obtain ⟨p,e⟩ := h
  obtain ⟨slot,b⟩ := single g (fun _ => True) p
  refine ⟨slot, ?_⟩
  rintro x ⟨q,hq,a⟩
  have eq := (e q).mp hq
  subst q
  exact b x ⟨trivial,a⟩

theorem stale (v w : V) (g : N → Option N) (fault : (N → Prop) → Prop)
    (ne : v ≠ w) : ¬ Ready v w g fault :=
  fun h => ne h.1

theorem dualHold (v : V) (g : N → Option N) (fault : (N → Prop) → Prop)
    (p q x y : N) (f : fault (fun i => i = p ∨ i = q))
    (a : g p = some x) (b : g q = some y) (ne : x ≠ y) :
    ¬ Ready v v g fault := by
  intro h
  obtain ⟨slot,t⟩ := h.2 _ f
  apply twoLosses g p q x y a b ne
  refine ⟨slot, ?_⟩
  intro i hi
  rcases hi with u | u
  · exact t i ⟨p,Or.inl rfl,u⟩
  · exact t i ⟨q,Or.inr rfl,u⟩

def replay (T : A → X → X) (x : X) (w : List A) := w.foldl (fun s a => T a s) x

theorem resume (T : A → X → X) (x : X) (past gap : List A) :
    replay T (replay T x past) gap = replay T x (past ++ gap) := by
  simp only [replay, List.foldl_append]

theorem restored (T : A → X → X) (x : X) (past gap future : List A) :
    replay T (replay T (replay T x past) gap) future =
    replay T x (past ++ gap ++ future) := by
  rw [resume T x past gap, resume]

theorem noBlindResume :
    ∃ T : Bool → Bool → Bool, ∃ x : Bool,
      replay T x [true] ≠ replay T x [false] := by
  exact ⟨fun a _ => a, false, by decide⟩

end R85BP
#print axioms R85BP.singleReady
#print axioms R85BP.stale
#print axioms R85BP.dualHold
#print axioms R85BP.resume
#print axioms R85BP.restored
#print axioms R85BP.noBlindResume
