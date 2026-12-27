"""Create initial account, payment, and ledger tables."""
from alembic import op
import sqlalchemy as sa
from sqlalchemy.dialects import postgresql

revision = "20261227_0001"
down_revision = None
branch_labels = None
depends_on = None


def uuid_type():
    # PostgreSQL UUID in deployed environments; SQLAlchemy's generic Uuid
    # remains portable for local SQLite-based tests.
    return sa.Uuid(as_uuid=True)


def upgrade() -> None:
    op.create_table(
        "accounts",
        sa.Column("id", uuid_type(), primary_key=True, nullable=False),
        sa.Column("owner_reference", sa.String(64), nullable=False),
        sa.Column("currency", sa.String(3), nullable=False),
        sa.Column("balance", sa.Numeric(18, 2), nullable=False),
        sa.Column("status", sa.String(16), nullable=False),
        sa.Column("created_at", sa.DateTime(timezone=True), server_default=sa.func.now(), nullable=False),
    )
    op.create_index("ix_accounts_owner_reference", "accounts", ["owner_reference"])
    op.create_table(
        "payments",
        sa.Column("id", uuid_type(), primary_key=True, nullable=False),
        sa.Column("idempotency_key", sa.String(128), nullable=False),
        sa.Column("source_account_id", uuid_type(), sa.ForeignKey("accounts.id"), nullable=False),
        sa.Column("destination_account_id", uuid_type(), sa.ForeignKey("accounts.id"), nullable=False),
        sa.Column("amount", sa.Numeric(18, 2), nullable=False),
        sa.Column("currency", sa.String(3), nullable=False),
        sa.Column("status", sa.String(16), nullable=False),
        sa.Column("created_at", sa.DateTime(timezone=True), server_default=sa.func.now(), nullable=False),
    )
    op.create_index("ix_payments_idempotency_key", "payments", ["idempotency_key"], unique=True)
    op.create_table(
        "ledger_entries",
        sa.Column("id", uuid_type(), primary_key=True, nullable=False),
        sa.Column("payment_id", uuid_type(), sa.ForeignKey("payments.id"), nullable=False),
        sa.Column("account_id", uuid_type(), sa.ForeignKey("accounts.id"), nullable=False),
        sa.Column("entry_type", sa.String(8), nullable=False),
        sa.Column("amount", sa.Numeric(18, 2), nullable=False),
        sa.Column("currency", sa.String(3), nullable=False),
        sa.Column("created_at", sa.DateTime(timezone=True), server_default=sa.func.now(), nullable=False),
        sa.CheckConstraint("entry_type IN ('debit', 'credit')", name="ck_ledger_entry_type"),
        sa.CheckConstraint("amount > 0", name="ck_ledger_amount_positive"),
    )
    op.create_index("ix_ledger_entries_payment_id", "ledger_entries", ["payment_id"])
    op.create_index("ix_ledger_entries_account_id", "ledger_entries", ["account_id"])


def downgrade() -> None:
    op.drop_index("ix_ledger_entries_account_id", table_name="ledger_entries")
    op.drop_index("ix_ledger_entries_payment_id", table_name="ledger_entries")
    op.drop_table("ledger_entries")
    op.drop_index("ix_payments_idempotency_key", table_name="payments")
    op.drop_table("payments")
    op.drop_index("ix_accounts_owner_reference", table_name="accounts")
    op.drop_table("accounts")
