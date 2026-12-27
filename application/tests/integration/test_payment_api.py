"""End-to-end API contract checks using the isolated test database."""
def test_health_and_payment_routes_are_registered(client):
    assert client.get("/api/v1/health/live").json() == {"status": "alive"}
    paths = {route.path for route in client.app.routes}
    assert "/api/v1/accounts" in paths
    assert "/api/v1/payments/transfers" in paths
    assert "/api/v1/ledger/accounts/{account_id}" in paths
