"""Bounded native shadow learning. Explicitly separate probe and execution authority."""
from dataclasses import dataclass, field

from .blind import Observer, inspect_pair


@dataclass
class Session:
    model: Observer = field(default_factory=Observer)
    seen: set = field(default_factory=set)
    blocks: list = field(default_factory=list)
    probes: int = 0
    confirmed: int = 0

    def ingest(self, key, pairs, observe, probe):
        """Read one world. The supplied read-only probe may return None.
        Keys must identify distinct episodes. Never retry the same key on error.
        """
        if key in self.seen:
            raise ValueError("episode already spent")
        self.seen.add(key)
        batch = []
        for i, pair in enumerate(pairs):
            tag = f"{key}-{i}"
            status, _, state = self.model.cycle(tag, pair, observe)
            if status == "DISTINCT" or pair is None:
                batch.append(pair)
                continue
            requests = state["observation_requests"]
            if len(requests) != 1:
                raise ValueError("single request required")
            request = requests[0]
            if (request["claim_id"] != "separator" or request["trigger_status"] != "unknown"
                    or request["requested_relation"] != "disambiguating_evidence"
                    or request["request_grants_execution"] is not False):
                raise ValueError("unexpected request scope")
            self.probes += 1
            refreshed = probe(i, request)
            if refreshed is None or refreshed[0] == refreshed[1]:
                batch.append(None)
                continue
            if inspect_pair(self.model.bank, refreshed)[0] != "HOLD":
                raise ValueError("changed observation, not a stable blind witness")
            self.confirmed += 1
            batch.append(refreshed)
        self.blocks.append(batch)

    def revise(self):
        if len(self.blocks) < 2:
            return {"decision": "HOLD"}
        self.model, record = self.model.guarded(self.blocks)
        self.blocks.clear()
        return record
