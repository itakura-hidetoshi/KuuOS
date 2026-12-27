import Replay4
open KanshoK4 KanshoK3 Replay4 Kuu.F112.Physical
namespace K6Replay
set_option autoImplicit false

def choose (a b : List Bool) : Nat :=
  ((List.range (max a.length b.length + 1)).find? (fun i => a.take i != b.take i)).getD 0

def run : IO Unit := do
  for r in Replay.roots do
    let paths := Replay.routes r
    for t in List.range 16 do
      let s := batch r t
      let mut acc : List (Reading × List Bool) := []
      for w in paths do
        for n in [1,2,3] do
          let l := (List.replicate n (three w)).flatten
          if up s l then
            acc := (mark s l,l.map (fun a => s.tag a.1)) :: acc
      let mut total := 0
      let mut changed := 0
      let mut hist := (List.replicate 10 (0 : Nat))
      for (a,x) in acc do
        for (b,y) in acc do
          if a == b then
            total := total+1
            let i := choose x y
            if i != 0 then changed := changed+1
            hist := hist.modify i (· + 1)
      IO.println (Replay.line ([Replay.code r,t,acc.length,total,changed] ++ hist))
end K6Replay
def main : IO Unit := K6Replay.run
