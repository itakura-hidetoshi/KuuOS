import R85BT
namespace R85BU
variable {X Y : Type}

theorem spend (x : X) (xs : List X) (h : x ∈ xs) :
    ∃ ys : List X, xs.length = ys.length + 1 ∧
      ∀ z ∈ xs, z ≠ x → z ∈ ys := by
  induction xs with
  | nil => simp at h
  | cons a as' ih =>
    rcases List.mem_cons.mp h with e | m
    · subst a
      refine ⟨as', rfl, ?_⟩
      intro z hz ne
      exact (List.mem_cons.mp hz).resolve_left ne
    · obtain ⟨ys, len, keep⟩ := ih m
      refine ⟨a :: ys, by simp [len], ?_⟩
      intro z hz ne
      rcases List.mem_cons.mp hz with eq | mem
      · exact List.mem_cons.mpr (.inl eq)
      · exact List.mem_cons.mpr (.inr (keep z mem ne))

theorem distinctBound (ds supply : List X) (nd : ds.Nodup)
    (cover : ∀ x ∈ ds, x ∈ supply) : ds.length ≤ supply.length := by
  induction ds generalizing supply with
  | nil => exact Nat.zero_le _
  | cons a tail ih =>
    obtain ⟨absent, rest⟩ := List.nodup_cons.mp nd
    obtain ⟨ys, len, keep⟩ := spend a supply (cover a (by simp))
    rw [len, List.length_cons]
    apply Nat.succ_le_succ
    apply ih ys rest
    intro z hz
    exact keep z (cover z (List.mem_cons.mpr (.inr hz))) (fun e => absent (e ▸ hz))

theorem loadFloor (ds initial loads : List X) (m : Nat)
    (nd : ds.Nodup) (cap : initial.length ≤ m)
    (serve : ∀ x ∈ ds, x ∈ initial ∨ x ∈ loads) :
    ds.length - m ≤ loads.length := by
  have h := distinctBound ds (initial ++ loads) nd
    (fun x hx => List.mem_append.mpr (serve x hx))
  rw [List.length_append] at h
  omega

def eligible [DecidableEq Y] (xs : List X) (f g : X → Y)
    (offline archive authority : Prop) :=
  offline ∧ archive ∧ authority ∧ ∀ y, R85BT.rows xs f y = R85BT.rows xs g y

theorem graveGate [DecidableEq Y] (xs : List X) (f g : X → Y)
    (offline archive authority : Prop) :
    eligible xs f g offline archive authority ↔
      offline ∧ archive ∧ authority ∧ ∀ x ∈ xs, f x = g x := by
  unfold eligible
  rw [R85BT.iffRows xs f g]

theorem extendBlock [DecidableEq Y] (xs : List X) (f g : X → Y)
    (offline archive authority : Prop) (x : X) (diff : f x ≠ g x) :
    ¬ eligible (x :: xs) f g offline archive authority := by
  intro h
  exact diff (((graveGate _ _ _ _ _ _).mp h).2.2.2 x (by simp))

theorem overhead (builds build lookups lookup monitor scans scan saved : Nat)
    (account : lookups * lookup + saved = scans * scan)
    (high : saved ≤ builds * build + monitor) :
    ¬ builds * build + lookups * lookup + monitor < scans * scan := by
  intro h
  have bound := (R85BK.balance builds build lookups lookup (monitor+1) scans scan saved account).mp
    (by omega)
  omega

#print axioms spend
#print axioms distinctBound
#print axioms loadFloor
#print axioms graveGate
#print axioms extendBlock
#print axioms overhead
end R85BU
