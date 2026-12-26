import Replay4
open KanshoK4 KanshoK3 Replay4 Kuu.F112.Physical
namespace K8Replay
set_option autoImplicit false
def k8Flip (i : Step) : Step := (i.1,!i.2)
def k8Read (dir : Bool) (a : Walk) :=
  if dir then three a else [k8Flip a.2.2,k8Flip a.2.1,k8Flip a.1]

variable (env : KanshoK3.Env)
def k8Branches (p : Polygon) : List Bool → List (List Step)
  | [] => [[]]
  | b::bs => (Replay.activeRoutes env p).flatMap fun a =>
      (k8Branches p bs).map fun l => k8Read b a ++ l


def run : IO Unit := do
  for r in Replay.roots do
    for t in List.range 4 do
      let s := batch r t
      let paths := Replay.activeRoutes s r
      IO.println (Replay.line [Replay.code r,t,0,paths.length])
      for l in k8Branches s r [true,false,true] do
        let m := mark s l
        IO.println (Replay.line ([Replay.code r,t,m.1,m.2.1.toNat,m.2.2.toNat] ++
          l.map (fun a => Replay.code (src a)) ++ l.map (fun a => (s.tag a.1).toNat)))
      for w in paths do
        IO.println (Replay.line ([Replay.code r,t,1] ++
          (three w).map (fun a => Replay.code (src a)) ++
          (k8Read false w).map (fun a => Replay.code (src a))))
end K8Replay
def main : IO Unit := K8Replay.run
