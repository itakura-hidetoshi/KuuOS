import KanshoK3
open Kansho KanshoK2 KanshoK3 Kuu.F112.Physical
namespace Replay
set_option maxRecDepth 8192
set_option maxHeartbeats 8000000
def indices : List (ZMod 5) := [0,1,2,3,4]
def vertices : List Vertex :=
  [.north,.south] ++ indices.flatMap fun i => [.upper i,.lower i]
def roots : List Polygon :=
  vertices.map Polygon.pentagon ++ indices.flatMap fun i =>
    [.hexagon (.top i),.hexagon (.bottom i),.hexagon (.beltUpper i),.hexagon (.beltLower i)]
def allEdges : List Edge :=
  (indices.flatMap fun i => [Edge.cross (.northSpoke i),.cross (.southSpoke i),
    .cross (.upperRing i),.cross (.lowerRing i),.cross (.crossAligned i),.cross (.crossShifted i)]) ++
  vertices.flatMap fun v => [Slot.s0,.s1,.s2,.s3,.s4].map fun j => Edge.around ⟨v,j⟩
def arcs : List Step := allEdges.flatMap fun e => [(e,false),(e,true)]
def outgoing (r : Polygon) := arcs.filter fun a => decide (src a = r)
def routes (r : Polygon) : List Walk :=
  (outgoing r).flatMap fun a => (outgoing (dst a)).flatMap fun b =>
    ((outgoing (dst b)).map fun c => (a,b,c)).filter (closed r)
def activeRoutes (s : Env) (r : Polygon) := (routes r).filter (enabled s)

theorem allArc (a : Step) : a ∈ arcs := by
  have complete : ∀ e : Edge, e ∈ allEdges := by decide
  rcases a with ⟨e,b⟩
  apply List.mem_flatMap.mpr
  exact ⟨e,complete e,by cases b <;> simp⟩

theorem outIff (a : Step) (r : Polygon) : a ∈ outgoing r ↔ src a = r := by
  simp [outgoing,allArc]

theorem complete (s : Env) (r : Polygon) (w : Walk) :
    w ∈ activeRoutes s r ↔ closed r w = true ∧ enabled s w = true := by
  rw [activeRoutes,List.mem_filter,routes]
  constructor
  · rintro ⟨h,live⟩
    obtain ⟨a,_,ha⟩ := List.mem_flatMap.mp h
    obtain ⟨b,_,hb⟩ := List.mem_flatMap.mp ha
    exact ⟨(List.mem_filter.mp hb).2,live⟩
  · rintro ⟨h,live⟩
    have eq := h
    simp only [closed,decide_eq_true_eq] at eq
    refine ⟨List.mem_flatMap.mpr ⟨w.1,(outIff _ _).mpr eq.1,?_⟩,live⟩
    apply List.mem_flatMap.mpr
    refine ⟨w.2.1,(outIff _ _).mpr eq.2.1.symm,List.mem_filter.mpr ⟨?_,h⟩⟩
    exact List.mem_map.mpr ⟨w.2.2,(outIff _ _).mpr eq.2.2.1.symm,rfl⟩

theorem enumeratedNote (s : Env) (r : Polygon) (w : Walk)
    (h : w ∈ activeRoutes s r) :
    derivedNote (stage s r) (origin s r) ⟨w,(complete s r w).mp h⟩ =
      interpret (readLoop s w) :=
  readingBridge s r ⟨w,(complete s r w).mp h⟩

def code : Polygon → Nat
  | .pentagon .north => 0
  | .pentagon .south => 1
  | .pentagon (.upper i) => 2+i.val
  | .pentagon (.lower i) => 7+i.val
  | .hexagon (.top i) => 12+i.val
  | .hexagon (.bottom i) => 17+i.val
  | .hexagon (.beltUpper i) => 22+i.val
  | .hexagon (.beltLower i) => 27+i.val

def edgeID (e : Edge) :=
  let x := code (faceAt e false)
  let y := code (faceAt e true)
  32*min x y + max x y

def relation : RelationCode → Nat
  | .held => 0
  | .obstructed => 1
  | .distinct => 2
  | .unresolved => 3
  | .differentWorlds => 4
  | .sameOperation => 5

def settings (mode target gauge : Nat) : Env :=
  let base : Env := {
    live := fun e => decide (mode ≠ 1 ∧ (mode ≠ 2 ∨ edgeID e ≠ target))
    tag := fun e => decide (mode = 3 ∧ edgeID e = target)
    shift := fun e => if mode = 4 ∧ edgeID e = target then
        (if code (faceAt e false) < code (faceAt e true) then 1 else -1) else 0 }
  rebase base (fun f => ((gauge * (code f * code f + 3*code f+1) : Nat) : ZMod 5))

def line (ns : List Nat) := String.intercalate " " (ns.map toString)

def summary (s : Env) (ws : List Walk) : Nat :=
  match ws with
  | [] => 0
  | w::rest =>
    if ws.any (fun a => (readLoop s a).1 != 0) then 1
    else if rest.any (fun a => (readLoop s a).2 != (readLoop s w).2) then 2 else 3

def regionCodes (ws : List Walk) : List Nat :=
  (ws.flatMap fun w => [code (src w.1),code (src w.2.1),code (src w.2.2)]).eraseDups


-- A common reader and zero loop defect over every supported route.
def consensus (s : Env) (ws : List Walk) (o : Bool × Bool) : Bool :=
  !ws.isEmpty && ws.all (fun w => decide ((readLoop s w).2 = o ∧ (readLoop s w).1 = 0))

theorem consensusIff (s : Env) (r : Polygon) (o : Bool × Bool) :
    consensus s (activeRoutes s r) o = true ↔
      Arises (fun w => closed r w = true ∧ enabled s w = true)
        (fun _ => ()) (fun w => (readLoop s w).2) (fun w => (readLoop s w).1) () o 0 := by
  rw [noPrivilegedReader]
  have live : (!(activeRoutes s r).isEmpty) = true ↔
      ∃ w, closed r w = true ∧ enabled s w = true := by
    simp only [← complete s r]
    cases activeRoutes s r with
    | nil => simp
    | cons w ws => exact iff_of_true rfl ⟨w,by simp⟩
  simp only [consensus,Bool.and_eq_true,live,List.all_eq_true,decide_eq_true_eq,complete s r]

theorem chartIff (s : Env) (r f : Polygon) :
    (stage s r).live f ↔ ∃ w ∈ activeRoutes s r, touches f w := by
  constructor
  · rintro ⟨t,h⟩
    exact ⟨t.val,(complete s r t.val).mpr t.property,h⟩
  · rintro ⟨w,m,h⟩
    exact ⟨⟨w,(complete s r w).mp m⟩,h⟩

def run : IO Unit := do
  let tests : List (Nat × Nat) := [(0,0),(1,0)] ++ [2,3,4].flatMap (fun m => allEdges.map (fun e => (m,edgeID e)))
  for r in roots do
    let paths := routes r
    for (m,k) in tests do
      for g in [0,1] do
        let s := settings m k g
        let ws := paths.filter (enabled s)
        let headRow := [code r,m,k,g]
        let agreed := [(false,false),(false,true),(true,false),(true,true)].any (consensus s ws)
        if agreed != (summary s ws == 3) then throw (IO.userError "summary mismatch")
        IO.println (line (headRow ++ [ws.length,summary s ws,(regionCodes ws).length]))
        for w in ws do
          let c := readLoop s w
          let n := interpret c
          IO.println (line (headRow ++ [code (src w.2.1),code (src w.2.2),
            c.1,c.2.1.toNat,c.2.2.toNat,relation n.relation,n.proposed.toNat]))
#print axioms consensusIff
#print axioms chartIff
#print axioms allArc
#print axioms outIff
#print axioms complete
#print axioms enumeratedNote
end Replay

