"""Unit tests for src/shared/config.py."""

from __future__ import annotations

import pytest


class TestConfig:
    def test_default_environment_is_dev(self, monkeypatch):
        """Default environment when ENVIRONMENT not set is 'dev'."""
        from src.shared.config import get_config

        monkeypatch.delenv("ENVIRONMENT", raising=False)
        get_config.cache_clear()
        cfg = get_config()
        assert cfg.environment == "dev"
        get_config.cache_clear()

    def test_environment_from_env_var(self, monkeypatch):
        """ENVIRONMENT env var sets config.environment."""
        from src.shared.config import get_config

        monkeypatch.setenv("ENVIRONMENT", "stg")
        monkeypatch.setenv("CATALOG_NAME", "stg")
        get_config.cache_clear()
        cfg = get_config()
        assert cfg.environment == "stg"
        assert cfg.catalog_name == "stg"
        get_config.cache_clear()

    def test_raw_path_format(self, mock_config):
        """raw_path returns correct S3 path."""
        assert mock_config.raw_path("source_a") == "s3://jira-dbx-claude-raw-dev/source_a/"

    def test_checkpoint_path_format(self, mock_config):
        """checkpoint_path returns correct S3 path."""
        assert mock_config.checkpoint_path("source_a") == "s3://jira-dbx-claude-checkpoints-dev/source_a/"

    def test_full_table_name(self, mock_config):
        """full_table_name returns catalog.schema.table."""
        assert mock_config.full_table_name("bronze", "raw_source_a") == "dev.bronze.raw_source_a"

    def test_config_is_frozen(self, mock_config):
        """Config is immutable (frozen dataclass)."""
        with pytest.raises(Exception):
            mock_config.environment = "prod"  # type: ignore


class TestSchemaRegistry:
    def test_get_known_schema(self):
        """get_schema returns StructType for known table."""
        from src.shared.schema_registry import get_schema

        schema = get_schema("raw_source_b")
        assert schema is not None
        field_names = [f.name for f in schema.fields]
        assert "id" in field_names

    def test_get_unknown_schema_raises(self):
        """get_schema raises KeyError for unknown table."""
        from src.shared.schema_registry import get_schema

        with pytest.raises(KeyError, match="No schema registered"):
            get_schema("nonexistent_table_xyz")
