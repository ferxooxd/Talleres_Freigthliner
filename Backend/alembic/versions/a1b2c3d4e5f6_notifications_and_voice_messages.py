"""Add notifications table and voice message columns

Revision ID: a1b2c3d4e5f6
Revises: 5a0bfee53257
Create Date: 2026-12-01 00:00:00.000000

"""
from typing import Sequence, Union

from alembic import op
import sqlalchemy as sa
from sqlalchemy import inspect


# revision identifiers, used by Alembic.
revision: str = 'a1b2c3d4e5f6'
down_revision: Union[str, Sequence[str], None] = '5a0bfee53257'
branch_labels: Union[str, Sequence[str], None] = None
depends_on: Union[str, Sequence[str], None] = None


def _inspector():
    return inspect(op.get_bind())


def upgrade() -> None:
    """Upgrade schema."""
    bind = op.get_bind()
    inspector = inspect(bind)

    if 'notificaciones' not in inspector.get_table_names():
        op.create_table(
            'notificaciones',
            sa.Column('id', sa.Integer(), nullable=False),
            sa.Column('user_id', sa.Integer(), nullable=False),
            sa.Column('type', sa.String(length=50), nullable=False),
            sa.Column('title', sa.String(length=200), nullable=False),
            sa.Column('body', sa.Text(), nullable=False),
            sa.Column('data', sa.JSON(), nullable=True),
            sa.Column('is_read', sa.Boolean(), nullable=False),
            sa.Column('created_at', sa.DateTime(timezone=True), server_default=sa.text('CURRENT_TIMESTAMP'), nullable=False),
            sa.ForeignKeyConstraint(['user_id'], ['usuarios.id_usuario'], ondelete='CASCADE'),
            sa.PrimaryKeyConstraint('id')
        )
        op.create_index(op.f('ix_notificaciones_id'), 'notificaciones', ['id'], unique=False)
        op.create_index(op.f('ix_notificaciones_user_id'), 'notificaciones', ['user_id'], unique=False)

    message_columns = {col['name'] for col in inspector.get_columns('messages')}
    if 'message_type' not in message_columns:
        op.add_column('messages', sa.Column('message_type', sa.String(length=20), nullable=False, server_default='text'))
    if 'audio_url' not in message_columns:
        op.add_column('messages', sa.Column('audio_url', sa.String(length=500), nullable=True))


def downgrade() -> None:
    """Downgrade schema."""
    op.drop_column('messages', 'audio_url')
    op.drop_column('messages', 'message_type')
    op.drop_index(op.f('ix_notificaciones_user_id'), table_name='notificaciones')
    op.drop_index(op.f('ix_notificaciones_id'), table_name='notificaciones')
    op.drop_table('notificaciones')
