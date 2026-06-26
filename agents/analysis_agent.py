from agent_state import AgentState


class AnalysisAgent:
    name = "Analysis Agent"

    HIGH_RISK_COUNTRIES = {"IR", "RU", "NG", "KP"}
    HIGH_RISK_MERCHANT_CATEGORIES = {"CRYPTO", "GAMBLING", "HIGH_VALUE_ELECTRONICS"}

    def to_float(self, value):
        if value is None:
            return 0.0
        return float(value)

    def run(self, state: AgentState) -> AgentState:
        transaction = state.transaction

        fraud_probability = self.to_float(transaction.get("fraud_probability"))
        amount = self.to_float(transaction.get("amount"))
        country = transaction.get("country")
        merchant_category = transaction.get("merchant_category")
        channel = transaction.get("channel")
        predicted_risk_band = transaction.get("predicted_risk_band")

        risk_signals = []

        if fraud_probability >= 0.85:
            risk_signals.append("VERY_HIGH_FRAUD_PROBABILITY")

        if predicted_risk_band == "CRITICAL":
            risk_signals.append("CRITICAL_RISK_BAND")

        if amount >= 100000:
            risk_signals.append("HIGH_VALUE_TRANSACTION")

        if country in self.HIGH_RISK_COUNTRIES:
            risk_signals.append("HIGH_RISK_COUNTRY")

        if merchant_category in self.HIGH_RISK_MERCHANT_CATEGORIES:
            risk_signals.append("HIGH_RISK_MERCHANT_CATEGORY")

        if channel in {"ECOM", "ONLINE", "CARD_NOT_PRESENT"}:
            risk_signals.append("CARD_NOT_PRESENT_OR_DIGITAL_CHANNEL")

        analysis = {
            "fraud_probability": fraud_probability,
            "amount": amount,
            "country": country,
            "merchant_category": merchant_category,
            "channel": channel,
            "predicted_risk_band": predicted_risk_band,
            "risk_signals": risk_signals,
            "risk_signal_count": len(risk_signals),
            "analysis_summary": (
                f"Transaction has {len(risk_signals)} major risk signals. "
                f"Model probability is {fraud_probability}, risk band is {predicted_risk_band}, "
                f"merchant category is {merchant_category}, country is {country}."
            ),
        }

        state.risk_analysis = analysis
        state.add_trace(
            self.name,
            "COMPLETED",
            {
                "risk_signal_count": len(risk_signals),
                "risk_signals": risk_signals,
            },
        )

        return state