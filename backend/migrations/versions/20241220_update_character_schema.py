"""update character schema for text descriptions

Revision ID: 20241220_update_character_schema
Revises: 20240925_initial_schema
Create Date: 2024-12-20 10:00:00.000000

"""
from alembic import op
import sqlalchemy as sa
from sqlalchemy.dialects import postgresql

# revision identifiers, used by Alembic.
revision = '20241220_update_character_schema'
down_revision = '20240925_initial_schema'
branch_labels = None
depends_on = None


def upgrade() -> None:
    # Add new text columns
    op.add_column('characters', sa.Column('personality_description', sa.Text(), nullable=False, server_default=''))
    op.add_column('characters', sa.Column('appearance_description', sa.Text(), nullable=False, server_default=''))
    
    # Remove old JSON columns
    op.drop_column('characters', 'appearance')
    op.drop_column('characters', 'personality')


def downgrade() -> None:
    # Add back old JSON columns
    op.add_column('characters', sa.Column('appearance', postgresql.JSON(astext_type=sa.Text()), autoincrement=False, nullable=True))
    op.add_column('characters', sa.Column('personality', postgresql.JSON(astext_type=sa.Text()), autoincrement=False, nullable=True))
    
    # Remove new text columns
    op.drop_column('characters', 'appearance_description')
    op.drop_column('characters', 'personality_description')
