"""Basic input and security contract tests."""
def test_idempotency_header_is_required(client):
    response = client.post(
        "/api/v1/payments/transfers",
        json={
            "source_account_id": "00000000-0000-0000-0000-000000000001",
            "destination_account_id": "00000000-0000-0000-0000-000000000002",
            "amount": "1.00",
            "currency": "INR",
        },
    )
    assert response.status_code == 400


def test_amount_must_be_positive(client):
    response = client.post(
        "/api/v1/payments/transfers",
        headers={"Idempotency-Key": "transfer-key-0003"},
        json={
            "source_account_id": "00000000-0000-0000-0000-000000000001",
            "destination_account_id": "00000000-0000-0000-0000-000000000002",
            "amount": "-1.00",
            "currency": "INR",
        },
    )
    assert response.status_code == 422
