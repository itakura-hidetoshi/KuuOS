/- MMK 16.4: synthetic two-point signal model only. -/
namespace Madhyamaka.Ch16V04

structure Point where
  distress : Bool
  factorsTracked : Bool
  personTracked : Bool

def Falls (a b : Bool) : Prop := a = true ∧ b = false

def Stops (a b : Point) : Prop := Falls a.distress b.distress

def FactorsLost (a b : Point) : Prop := Falls a.factorsTracked b.factorsTracked

def PersonLost (a b : Point) : Prop := Falls a.personTracked b.personTracked

def start : Point := ⟨true, true, true⟩
def quiet : Point := ⟨false, true, true⟩

theorem signal_stops : Stops start quiet := ⟨rfl, rfl⟩

theorem stops_without_losses :
    Stops start quiet ∧ ¬ FactorsLost start quiet ∧ ¬ PersonLost start quiet :=
  ⟨signal_stops, fun h => Bool.noConfusion h.2, fun h => Bool.noConfusion h.2⟩

theorem no_losses_without_stop :
    ¬ FactorsLost start start ∧ ¬ PersonLost start start ∧ ¬ Stops start start :=
  ⟨fun h => Bool.noConfusion h.2, fun h => Bool.noConfusion h.2,
   fun h => Bool.noConfusion h.2⟩

theorem excludes_stop_with_bridge {a b : Point}
    (bridge : Stops a b → FactorsLost a b ∨ PersonLost a b)
    (hf : ¬ FactorsLost a b) (hp : ¬ PersonLost a b) : ¬ Stops a b :=
  fun hs => (bridge hs).elim hf hp

def prefixView (a b _next : Point) : Point × Point := (a, b)

theorem same_prefix_allows_rebound :
    prefixView start quiet start = prefixView start quiet quiet ∧
    (quiet.distress = false ∧ start.distress = true) ∧
    (quiet.distress = false ∧ quiet.distress = false) :=
  ⟨rfl, ⟨rfl, rfl⟩, ⟨rfl, rfl⟩⟩

#print axioms same_prefix_allows_rebound
#print axioms signal_stops
#print axioms stops_without_losses
#print axioms no_losses_without_stop
#print axioms excludes_stop_with_bridge

end Madhyamaka.Ch16V04
