from dataclasses import dataclass, field, asdict
from datetime import datetime, timezone
from typing import Any, Dict, List


@dataclass
class AgentState:
    transaction: Dict[str, Any]
    retrieval_results: List[Dict[str, Any]] = field(default_factory=list)
    risk_analysis: Dict[str, Any] = field(default_factory=dict)
    governance_review: Dict[str, Any] = field(default_factory=dict)
    final_decision: Dict[str, Any] = field(default_factory=dict)
    agent_trace: List[Dict[str, Any]] = field(default_factory=list)

    def add_trace(self, agent_name: str, status: str, details: Dict[str, Any]):
        self.agent_trace.append(
            {
                "agent_name": agent_name,
                "status": status,
                "details": details,
                "timestamp": datetime.now(timezone.utc).isoformat(),
            }
        )

    def to_dict(self) -> Dict[str, Any]:
        return asdict(self)