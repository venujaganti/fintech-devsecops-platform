"""Basic input and HTTP hardening contract tests."""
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


def test_security_headers_and_request_id_are_present(client):
    response = client.get("/api/v1/health/live", headers={"X-Request-ID": "test-request-123"})
    assert response.status_code == 200
    assert response.headers["X-Request-ID"] == "test-request-123"
    assert response.headers["X-Content-Type-Options"] == "nosniff"
    assert response.headers["X-Frame-Options"] == "DENY"
    assert response.headers["Cache-Control"] == "no-store"
