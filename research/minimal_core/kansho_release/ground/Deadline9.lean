import Std
/- Copyright Hidetoshi Itakura. Apache-2.0. -/
namespace Kansho.Deadline9
structure Job where
  due : Nat
  cost : Nat
  pos : 0 < cost

def demand (t : Nat) : List Job → Nat
  | [] => 0
  | j :: js => (if j.due ≤ t then j.cost else 0) + demand t js

def fits (lag start : Nat) : List Job → Prop
  | [] => True
  | j :: js => start + j.cost ≤ j.due + lag ∧ fits lag (start + j.cost) js

def capacity (lag start : Nat) (xs : List Job) : Prop :=
  ∀ t, 0 < demand t xs → start + demand t xs ≤ t + lag

theorem necessary (lag start : Nat) (xs : List Job) (h : fits lag start xs) :
    capacity lag start xs := by
  induction xs generalizing start with
  | nil => intro t p; simp [demand] at p
  | cons j js ih =>
    obtain ⟨a,b⟩ := h
    intro t p
    simp only [demand] at p ⊢
    by_cases m : 0 < demand t js
    · have q := ih _ b t m
      split <;> omega
    split at p <;> split <;> omega

theorem sufficient (lag start : Nat) (xs : List Job)
    (ord : xs.Pairwise (fun a b => a.due ≤ b.due))
    (h : capacity lag start xs) : fits lag start xs := by
  induction xs generalizing start with
  | nil => exact True.intro
  | cons j js ih =>
    obtain ⟨a,b⟩ := List.pairwise_cons.mp ord
    constructor
    · have u := h j.due
      have p := j.pos
      simp only [demand,if_pos (Nat.le_refl j.due)] at u
      omega
    apply ih _ b
    intro t m
    have w : ∃ x ∈ js, x.due ≤ t := by
      apply Classical.byContradiction
      intro n
      have z : ∀ ys : List Job, (∀ x ∈ ys, ¬ x.due ≤ t) → demand t ys = 0 := by
        intro ys
        induction ys with
        | nil => intro _; rfl
        | cons x ys step =>
          intro k
          rw [demand,if_neg (k x (by simp)),step (fun y l => k y (List.mem_cons_of_mem x l)),Nat.add_zero]
      rw [z js (fun x l u => n ⟨x,l,u⟩)] at m
      omega
    obtain ⟨x,l,r⟩ := w
    have u := h t
    simp only [demand,if_pos (Nat.le_trans (a x l) r)] at u
    omega

theorem invariant (t : Nat) {xs ys : List Job} (p : xs.Perm ys) :
    demand t xs = demand t ys := by
  induction p with
  | nil => rfl
  | cons _ _ ih => simp only [demand,ih]
  | swap => simp only [demand]; omega
  | trans _ _ i k => exact i.trans k

theorem optimal (lag : Nat) (xs : List Job)
    (ord : xs.Pairwise (fun a b => a.due ≤ b.due)) :
    (∃ ys, xs.Perm ys ∧ fits lag 0 ys) ↔ capacity lag 0 xs := by
  constructor
  · rintro ⟨ys,p,h⟩ t
    rw [invariant t p]
    exact necessary lag 0 ys h t
  exact fun h => ⟨xs,List.Perm.refl _,sufficient lag 0 xs ord h⟩
#print axioms necessary
#print axioms sufficient
#print axioms invariant
#print axioms optimal
end Kansho.Deadline9
