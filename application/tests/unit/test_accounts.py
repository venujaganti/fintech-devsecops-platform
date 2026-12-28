"""Account endpoint tests."""
def test_create_and_list_accounts(client):
    created = client.post("/api/v1/accounts", json={"owner_reference": "customer_001"})
    assert created.status_code == 201
    body = created.json()
    assert body["owner_reference"] == "customer_001"
    assert body["currency"] == "INR"
    assert float(body["balance"]) == 0

    listed = client.get("/api/v1/accounts")
    assert listed.status_code == 200
    assert len(listed.json()) == 1
