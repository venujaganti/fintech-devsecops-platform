"""Payment transfer and idempotency tests."""
def create_account(client, owner):
    response = client.post("/api/v1/accounts", json={"owner_reference": owner})
    assert response.status_code == 201
    return response.json()["id"]


def test_transfer_posts_balanced_ledger_and_is_idempotent(client):
    source = create_account(client, "payer_001")
    destination = create_account(client, "payee_001")

    # Seed funds through the isolated test database; production has no public
    # balance-adjustment endpoint. This uses a test-only SQLAlchemy session.
    from app.database.base import Base
    from app.database.session import get_db
    from app.models.account import Account
    db_gen = app_dependency = client.app.dependency_overrides[get_db]()
    db = next(db_gen)
    account = db.get(Account, source)
    from decimal import Decimal
    account.balance = Decimal("100.00")
    db.commit()
    db.close()

    payload = {
        "source_account_id": source,
        "destination_account_id": destination,
        "amount": "25.00",
        "currency": "INR",
    }
    headers = {"Idempotency-Key": "transfer-key-0001"}
    first = client.post("/api/v1/payments/transfers", json=payload, headers=headers)
    second = client.post("/api/v1/payments/transfers", json=payload, headers=headers)
    assert first.status_code == 201
    assert second.status_code == 201
    assert first.json()["id"] == second.json()["id"]

    source_entries = client.get(f"/api/v1/ledger/accounts/{source}").json()
    destination_entries = client.get(f"/api/v1/ledger/accounts/{destination}").json()
    assert len(source_entries) == 1
    assert source_entries[0]["entry_type"] == "debit"
    assert len(destination_entries) == 1
    assert destination_entries[0]["entry_type"] == "credit"


def test_same_key_with_different_request_is_rejected(client):
    source = create_account(client, "payer_002")
    destination = create_account(client, "payee_002")
    from app.database.session import get_db
    from app.models.account import Account
    from decimal import Decimal
    db = next(client.app.dependency_overrides[get_db]())
    db.get(Account, source).balance = Decimal("50.00")
    db.commit()
    db.close()

    headers = {"Idempotency-Key": "transfer-key-0002"}
    first_payload = {"source_account_id": source, "destination_account_id": destination, "amount": "10.00", "currency": "INR"}
    changed_payload = {**first_payload, "amount": "11.00"}
    assert client.post("/api/v1/payments/transfers", json=first_payload, headers=headers).status_code == 201
    assert client.post("/api/v1/payments/transfers", json=changed_payload, headers=headers).status_code == 409
