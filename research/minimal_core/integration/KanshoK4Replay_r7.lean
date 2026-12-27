import KanshoK4
open KanshoK4 KanshoK3 Kuu.F112.Physical
namespace Replay4
set_option autoImplicit false
def project (m : Bool × Bool) (x : Reading) : Reading :=
  (x.1,m.1 && x.2.1,m.2 && x.2.2)
def fits (xs : List Reading) (m : Bool × Bool) : Bool :=
  xs.all fun x => xs.all fun y => decide (project m x = project m y → x = y)

theorem fitIff (xs : List Reading) (m : Bool × Bool) :
    fits xs m = true ↔ ∀ x ∈ xs, ∀ y ∈ xs, project m x = project m y → x = y := by
  simp only [fits,List.all_eq_true,decide_eq_true_eq]

def audit (xs : List Reading) : Bool :=
  match xs with
  | [] => false
  | a::l => decide (a.1 = 0) && l.all (fun b => decide (b = a))

def repeatCheck (xs : List Reading) : Nat → Bool
  | 0 => audit xs
  | n+1 => audit xs && repeatCheck xs n

theorem noBootstrap (xs : List Reading) (n : Nat) :
    repeatCheck xs n = audit xs := by
  induction n with
  | zero => rfl
  | succ n ih => rw [repeatCheck,ih]; cases audit xs <;> rfl

theorem iffDecoder (xs : List Reading) (m : Bool × Bool) :
    fits xs m = true ↔ ∃ d : Reading → Reading, ∀ x ∈ xs, d (project m x) = x := by
  rw [fitIff]
  constructor
  · intro h
    obtain ⟨d,hd⟩ := (R85CT.descends
      (fun x : {u // u ∈ xs} => project m x.val) Subtype.val (0,false,false)).mpr
        (fun x y eq => h x.val x.property y.val y.property eq)
    exact ⟨d,fun x hx => hd ⟨x,hx⟩⟩
  · rintro ⟨d,h⟩ x hx y hy eq
    exact (h x hx).symm.trans ((congrArg d eq).trans (h y hy))

-- Only when the batch covers every realized reading can finite success justify a reverse Link.
theorem atlasDecoder (s : Env) (r : Polygon) (xs : List Reading) (m : Bool × Bool)
    (cover : ∀ x, x ∈ xs ↔ ∃ t : KanshoK4.Paths s r, mark s t.val = x) :
    fits xs m = true ↔ R85CL.Link (KanshoK4.stage s r) (reduced s r (project m)) ∧
      R85CL.Link (reduced s r (project m)) (KanshoK4.stage s r) := by
  rw [fitIff,reverseLink]
  constructor
  · intro h
    exact ⟨forward s r _,fun x y eq =>
      h _ ((cover _).mpr ⟨x,rfl⟩) _ ((cover _).mpr ⟨y,rfl⟩) eq⟩
  · rintro ⟨_,rev⟩ x hx y hy eq
    obtain ⟨a,rfl⟩ := (cover x).mp hx
    obtain ⟨b,rfl⟩ := (cover y).mp hy
    exact rev a b eq

def masks : List (Bool × Bool) := [(false,false),(true,false),(false,true),(true,true)]
def pattern (m : Bool × Bool) := m.1.toNat + 2*m.2.toNat
def batch (r : Polygon) (t : Nat) : Env :=
  let s : Env := {
    live := fun e => decide (t ≠ 1 ∧ (Replay.edgeID e + 11*t)%17 ≠ 3)
    tag := fun e => decide ((Replay.edgeID e + 3*t + Replay.code r)%7 < t%4)
    shift := fun e => if (Replay.edgeID e + t)%19 = 0 then
      (if Replay.code (faceAt e false) < Replay.code (faceAt e true) then 1 else -1) else 0 }
  rebase s (fun f => ((t * (Replay.code f + 2) : Nat) : ZMod 5))

-- Synthetic cardinalities on readings. No inference of a genuine filler from a phase.
def multiplicity (i : Nat) (c : Reading) : Nat :=
  if i = 1 && c.1 != 0 then 0 else if i = 2 && c.2.1 then 0 else 2

def run : IO Unit := do
  for r in Replay.roots do
    let paths := Replay.routes r
    for t in List.range 16 do
      let s := batch r t
      let mut acc : List Reading := []
      for w in paths do
        for n in [1,2,3,5,8,13,32] do
          let l := (List.replicate n (three w)).flatten
          if up s l then
            let c := mark s l
            acc := c :: acc
            IO.println (Replay.line [Replay.code r,t,Replay.code (src w.2.1),Replay.code (src w.2.2),
              n,c.1,c.2.1.toNat,c.2.2.toNat,Replay.relation (interpret c).relation])
      let ok := masks.filter (fits acc)
      IO.println (Replay.line [Replay.code r,t,acc.length,(repeatCheck acc 12).toNat,
        (ok.map pattern).sum,ok.length,(ok.map (fun m => (2 : Nat) ^ pattern m)).sum])
      for i in [0,1,2] do
        let ys := acc.filter fun c => multiplicity i c != 0
        let guarded := (ys.length == acc.length) && repeatCheck ys 12
        IO.println (Replay.line [Replay.code r,t,i,ys.length,(acc.map (multiplicity i)).sum,
          (repeatCheck ys 12).toNat,guarded.toNat,acc.length])
#print axioms atlasDecoder
#print axioms fitIff
#print axioms noBootstrap
#print axioms iffDecoder
end Replay4
