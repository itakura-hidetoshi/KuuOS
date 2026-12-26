import Replay4
open KanshoK4 KanshoK3 Replay4 Kuu.F112.Physical
namespace K9Replay
set_option autoImplicit false
def k8Flip (i : Step) : Step := (i.1,!i.2)
def k8Read (dir : Bool) (a : Walk) :=
  if dir then three a else [k8Flip a.2.2,k8Flip a.2.1,k8Flip a.1]

def k9Decode : List Bool → List Step → List Bool
  | b0::bs, _::j::_::rest => (b0 == j.2) :: k9Decode bs rest
  | _, _ => []


def run : IO Unit := do
  for r in Replay.roots do
    for t in List.range 4 do
      let paths := Replay.activeRoutes (batch r t) r
      IO.println (Replay.line [Replay.code r,t,paths.length])
      for a in paths do
        for b in paths do
          for u in [false,true] do
            for v in [false,true] do
              let z := k8Read u a ++ k8Read v b
              let good := k9Decode [a.2.1.2,b.2.1.2] z
              let bad := k9Decode [!a.2.1.2,b.2.1.2] z
              IO.println (Replay.line ([Replay.code r,t,u.toNat,v.toNat] ++
                (three a ++ three b ++ z).map (fun i => Replay.code (src i)) ++
                good.map Bool.toNat ++ bad.map Bool.toNat))
end K9Replay
def main : IO Unit := K9Replay.run
