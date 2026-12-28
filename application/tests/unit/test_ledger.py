"""Ledger API contract tests."""
def test_ledger_is_read_only_and_empty_for_new_account(client):
    account = client.post(
        "/api/v1/accounts", json={"owner_reference": "ledger_reader"}
    ).json()["id"]
    response = client.get(f"/api/v1/ledger/accounts/{account}")
    assert response.status_code == 200
    assert response.json() == []
    assert client.post(f"/api/v1/ledger/accounts/{account}", json={}).status_code == 405
