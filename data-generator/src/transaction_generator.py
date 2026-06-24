import random
import uuid
from datetime import datetime, timezone
from faker import Faker

fake = Faker()

COUNTRIES = ["IN", "US", "UK", "SG", "AE", "RU", "IR", "NG"]
MERCHANT_CATEGORIES = [
    "GROCERY",
    "FUEL",
    "RESTAURANT",
    "ONLINE",
    "TRAVEL",
    "CRYPTO",
    "GAMBLING",
    "HIGH_VALUE_ELECTRONICS",
]

CURRENCIES = ["INR", "USD", "GBP", "SGD", "AED"]


def generate_transaction() -> dict:
    """Generate one synthetic banking transaction."""

    is_suspicious = random.random() < 0.18

    amount = round(random.uniform(100, 10000), 2)
    country = random.choice(COUNTRIES)
    merchant_category = random.choice(MERCHANT_CATEGORIES)

    if is_suspicious:
        amount = round(random.uniform(50000, 250000), 2)
        country = random.choice(["RU", "IR", "NG"])
        merchant_category = random.choice(
            ["CRYPTO", "GAMBLING", "HIGH_VALUE_ELECTRONICS"]
        )

    transaction = {
        "transaction_id": f"TXN-{uuid.uuid4()}",
        "customer_id": f"CUST-{random.randint(1000, 9999)}",
        "account_id": f"ACC-{random.randint(10000, 99999)}",
        "card_id": f"CARD-{random.randint(100000, 999999)}",
        "merchant_id": f"M-{random.randint(1000, 9999)}",
        "merchant_category": merchant_category,
        "amount": amount,
        "currency": random.choice(CURRENCIES),
        "country": country,
        "device_id": f"DEV-{random.randint(1000, 9999)}",
        "channel": random.choice(["POS", "ECOM", "ATM", "MOBILE"]),
        "event_time": datetime.now(timezone.utc).isoformat(),
        "is_suspicious_pattern": is_suspicious,
        "risk_hint": "HIGH_RISK_PATTERN" if is_suspicious else "NORMAL_PATTERN",
    }

    return transaction
