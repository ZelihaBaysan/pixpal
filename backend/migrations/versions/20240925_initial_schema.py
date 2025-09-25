"""initial schema

Revision ID: 20240925_initial
Revises: None
Create Date: 2025-09-25 00:00:00

"""
from __future__ import annotations

from alembic import op
import sqlalchemy as sa


revision = "20240925_initial"
down_revision = None
branch_labels = None
depends_on = None


def upgrade() -> None:
    op.create_table(
        "users",
        sa.Column("id", sa.Integer(), primary_key=True, autoincrement=True),
        sa.Column("email", sa.String(length=255), nullable=False, unique=True),
        sa.Column("password_hash", sa.String(length=255), nullable=False),
        sa.Column("created_at", sa.DateTime(timezone=True), nullable=False, server_default=sa.func.now()),
    )

    op.create_table(
        "characters",
        sa.Column("id", sa.Integer(), primary_key=True, autoincrement=True),
        sa.Column("user_id", sa.Integer(), sa.ForeignKey("users.id", ondelete="CASCADE"), nullable=False),
        sa.Column("name", sa.String(length=100), nullable=False),
        sa.Column("appearance", sa.JSON(), nullable=False, server_default=sa.text("'{}'")),
        sa.Column("personality", sa.JSON(), nullable=False, server_default=sa.text("'{}'")),
        sa.Column("stats", sa.JSON(), nullable=False, server_default=sa.text("'{}'")),
        sa.Column("money", sa.Integer(), nullable=False, server_default="0"),
        sa.Column("mood_valence", sa.Float(), nullable=False, server_default="0"),
        sa.Column("mood_arousal", sa.Float(), nullable=False, server_default="0.5"),
        sa.Column("portrait_main_url", sa.String(length=512), nullable=True),
        sa.Column("expressions", sa.JSON(), nullable=False, server_default=sa.text("'{}'")),
        sa.Column("pixel_sprite_id", sa.String(length=255), nullable=True),
        sa.Column("pixel_sprite_url", sa.String(length=512), nullable=True),
        sa.Column("created_at", sa.DateTime(timezone=True), nullable=False, server_default=sa.func.now()),
        sa.Column("updated_at", sa.DateTime(timezone=True), nullable=False, server_default=sa.func.now()),
    )
    op.create_index("ix_characters_user_id", "characters", ["user_id"])

    op.create_table(
        "chat_sessions",
        sa.Column("id", sa.Integer(), primary_key=True, autoincrement=True),
        sa.Column("character_id", sa.Integer(), sa.ForeignKey("characters.id", ondelete="CASCADE"), nullable=False),
        sa.Column("user_id", sa.Integer(), sa.ForeignKey("users.id", ondelete="CASCADE"), nullable=False),
        sa.Column("started_at", sa.DateTime(timezone=True), nullable=False, server_default=sa.func.now()),
        sa.Column("ended_at", sa.DateTime(timezone=True), nullable=True),
        sa.Column("mood_valence_start", sa.Float(), nullable=False, server_default="0"),
        sa.Column("mood_arousal_start", sa.Float(), nullable=False, server_default="0.5"),
        sa.Column("mood_valence_end", sa.Float(), nullable=True),
        sa.Column("mood_arousal_end", sa.Float(), nullable=True),
    )
    op.create_index("ix_chat_sessions_character_id", "chat_sessions", ["character_id"])
    op.create_index("ix_chat_sessions_user_id", "chat_sessions", ["user_id"])

    op.create_table(
        "chat_messages",
        sa.Column("id", sa.Integer(), primary_key=True, autoincrement=True),
        sa.Column("session_id", sa.Integer(), sa.ForeignKey("chat_sessions.id", ondelete="CASCADE"), nullable=False),
        sa.Column("sender", sa.String(length=16), nullable=False),
        sa.Column("text", sa.Text(), nullable=False),
        sa.Column("mood_valence_delta", sa.Float(), nullable=True),
        sa.Column("mood_arousal_delta", sa.Float(), nullable=True),
        sa.Column("expression_key", sa.String(length=32), nullable=True),
        sa.Column("created_at", sa.DateTime(timezone=True), nullable=False, server_default=sa.func.now()),
    )
    op.create_index("ix_chat_messages_session_id", "chat_messages", ["session_id"])

    op.create_table(
        "activity_logs",
        sa.Column("id", sa.Integer(), primary_key=True, autoincrement=True),
        sa.Column("character_id", sa.Integer(), sa.ForeignKey("characters.id", ondelete="CASCADE"), nullable=False),
        sa.Column("user_id", sa.Integer(), sa.ForeignKey("users.id", ondelete="CASCADE"), nullable=False),
        sa.Column("activity", sa.String(length=64), nullable=False),
        sa.Column("mood_valence_delta", sa.Float(), nullable=False, server_default="0"),
        sa.Column("mood_arousal_delta", sa.Float(), nullable=False, server_default="0"),
        sa.Column("hunger_delta", sa.Integer(), nullable=False, server_default="0"),
        sa.Column("sleep_delta", sa.Integer(), nullable=False, server_default="0"),
        sa.Column("cleanliness_delta", sa.Integer(), nullable=False, server_default="0"),
        sa.Column("money_delta", sa.Integer(), nullable=False, server_default="0"),
        sa.Column("created_at", sa.DateTime(timezone=True), nullable=False, server_default=sa.func.now()),
    )
    op.create_index("ix_activity_logs_character_id", "activity_logs", ["character_id"])
    op.create_index("ix_activity_logs_user_id", "activity_logs", ["user_id"])

    op.create_table(
        "purchases",
        sa.Column("id", sa.Integer(), primary_key=True, autoincrement=True),
        sa.Column("user_id", sa.Integer(), sa.ForeignKey("users.id", ondelete="CASCADE"), nullable=False),
        sa.Column("item_id", sa.String(length=100), nullable=False),
        sa.Column("receipt", sa.String(length=255), nullable=False, unique=True),
        sa.Column("status", sa.String(length=50), nullable=False),
        sa.Column("created_at", sa.DateTime(timezone=True), nullable=False, server_default=sa.func.now()),
    )
    op.create_index("ix_purchases_user_id", "purchases", ["user_id"])

    op.create_table(
        "ai_jobs",
        sa.Column("id", sa.Integer(), primary_key=True, autoincrement=True),
        sa.Column("user_id", sa.Integer(), sa.ForeignKey("users.id", ondelete="CASCADE"), nullable=False),
        sa.Column("character_id", sa.Integer(), sa.ForeignKey("characters.id", ondelete="CASCADE"), nullable=True),
        sa.Column("job_type", sa.String(length=50), nullable=False),
        sa.Column("status", sa.String(length=50), nullable=False, server_default="pending"),
        sa.Column("payload", sa.JSON(), nullable=True),
        sa.Column("result", sa.JSON(), nullable=True),
        sa.Column("error", sa.Text(), nullable=True),
        sa.Column("created_at", sa.DateTime(timezone=True), nullable=False, server_default=sa.func.now()),
        sa.Column("updated_at", sa.DateTime(timezone=True), nullable=False, server_default=sa.func.now()),
    )
    op.create_index("ix_ai_jobs_user_id", "ai_jobs", ["user_id"])
    op.create_index("ix_ai_jobs_character_id", "ai_jobs", ["character_id"])


def downgrade() -> None:
    op.drop_index("ix_ai_jobs_character_id", table_name="ai_jobs")
    op.drop_index("ix_ai_jobs_user_id", table_name="ai_jobs")
    op.drop_table("ai_jobs")

    op.drop_index("ix_purchases_user_id", table_name="purchases")
    op.drop_table("purchases")

    op.drop_index("ix_activity_logs_user_id", table_name="activity_logs")
    op.drop_index("ix_activity_logs_character_id", table_name="activity_logs")
    op.drop_table("activity_logs")

    op.drop_index("ix_chat_messages_session_id", table_name="chat_messages")
    op.drop_table("chat_messages")

    op.drop_index("ix_chat_sessions_user_id", table_name="chat_sessions")
    op.drop_index("ix_chat_sessions_character_id", table_name="chat_sessions")
    op.drop_table("chat_sessions")

    op.drop_index("ix_characters_user_id", table_name="characters")
    op.drop_table("characters")

    op.drop_table("users")


