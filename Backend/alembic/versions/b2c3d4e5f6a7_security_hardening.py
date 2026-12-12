"""Add security hardening columns to usuarios

Revision ID: b2c3d4e5f6a7
Revises: a1b2c3d4e5f6
Create Date: 2026-12-12 00:00:00.000000

"""
from typing import Sequence, Union

from alembic import op
import sqlalchemy as sa
from sqlalchemy import inspect


# revision identifiers, used by Alembic.
revision: str = 'b2c3d4e5f6a7'
down_revision: Union[str, Sequence[str], None] = 'a1b2c3d4e5f6'
branch_labels: Union[str, Sequence[str], None] = None
depends_on: Union[str, Sequence[str], None] = None


def _inspector():
    return inspect(op.get_bind())


def upgrade() -> None:
    """Upgrade schema."""
    inspector = _inspector()
    columns = {col['name'] for col in inspector.get_columns('usuarios')}

    if 'session_version' not in columns:
        op.add_column(
            'usuarios',
            sa.Column('session_version', sa.Integer(), nullable=False, server_default='0')
        )
    if 'password_reset_code' not in columns:
        op.add_column(
            'usuarios',
            sa.Column('password_reset_code', sa.String(length=10), nullable=True)
        )
    if 'reset_code_expires_at' not in columns:
        op.add_column(
            'usuarios',
            sa.Column('reset_code_expires_at', sa.DateTime(timezone=True), nullable=True)
        )
    if 'reset_code_attempts' not in columns:
        op.add_column(
            'usuarios',
            sa.Column('reset_code_attempts', sa.Integer(), nullable=False, server_default='0')
        )


def downgrade() -> None:
    """Downgrade schema."""
    op.drop_column('usuarios', 'reset_code_attempts')
    op.drop_column('usuarios', 'reset_code_expires_at')
    op.drop_column('usuarios', 'password_reset_code')
    op.drop_column('usuarios', 'session_version')
