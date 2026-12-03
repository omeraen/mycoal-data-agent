import argparse
import asyncio
import logging

from api.errors import ServiceError
from config import CatalogSettings, RefreshSettings, litellm_client, qdrant_http_client
from embeddings import Embeddings
from schema_refresh.catalog import bootstrap_catalog, refresh_catalog
from storage.qdrant import PublishedCatalog, QdrantCatalog

logger = logging.getLogger(__name__)


async def run(bootstrap: bool, *, if_missing: bool = False) -> PublishedCatalog:
    settings = CatalogSettings() if bootstrap or if_missing else RefreshSettings()
    async with litellm_client(settings) as client, qdrant_http_client(settings) as http:
        catalog = QdrantCatalog(
            http, Embeddings(client, settings.embedding_model), settings.qdrant_catalog_alias,
            search_limit=settings.schema_search_limit,
        )
        if isinstance(settings, RefreshSettings):
            return await refresh_catalog(settings, catalog, client)
        return await bootstrap_catalog(settings, catalog, if_missing=if_missing)


def main() -> int:
    parser = argparse.ArgumentParser(description="Publish the PostgreSQL schema catalog to Qdrant")
    modes = parser.add_mutually_exclusive_group()
    modes.add_argument(
        "--bootstrap", action="store_true",
        help="Build the initial catalog from the local DDL without connecting to PostgreSQL",
    )
    modes.add_argument(
        "--bootstrap-if-missing", action="store_true",
        help="Build the catalog if none is published for the configured embedding model",
    )
    args = parser.parse_args()

    logging.basicConfig(level=logging.INFO, format="%(levelname)s %(name)s: %(message)s")
    logging.getLogger("httpx").setLevel(logging.WARNING)
    logging.getLogger("httpx2").setLevel(logging.WARNING)
    try:
        collection = asyncio.run(run(args.bootstrap, if_missing=args.bootstrap_if_missing))
    except ServiceError as exc:
        logger.error("Catalog publication failed (%s)", exc.description)
        return 1
    logger.info("Catalog %s uses %s (%d dimensions)", collection.name, collection.model, collection.dimension)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
