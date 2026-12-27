import Replay4
open KanshoK4 KanshoK3 Replay4 Kuu.F112.Physical
namespace K7Replay
set_option autoImplicit false
def k7Repeat (l : List KanshoK3.Step) : Nat → List KanshoK3.Step
  | 0 => []
  | j+1 => l ++ k7Repeat l j


def run : IO Unit := do
  for r in Replay.roots do
    for t in List.range 16 do
      let s := batch r t
      let paths := Replay.activeRoutes s r
      IO.println (Replay.line [Replay.code r,t,0,paths.length])
      for w in paths do
        for n in [1,3,9] do
          let l := k7Repeat (three w) n
          let m := mark s l
          IO.println (Replay.line ([Replay.code r,t,n,m.1,m.2.1.toNat,m.2.2.toNat] ++
            l.map (fun a => Replay.code (src a)) ++ l.map (fun a => (s.tag a.1).toNat)))
end K7Replay
def main : IO Unit := K7Replay.run
