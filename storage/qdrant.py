import logging
from collections.abc import Sequence
from dataclasses import dataclass
from typing import Any
from urllib.parse import quote
from uuid import NAMESPACE_URL, uuid4, uuid5

import httpx

from api.errors import ServiceError
from embeddings import Embeddings

logger = logging.getLogger(__name__)


@dataclass(frozen=True)
class PublishedCatalog:
    name: str
    model: str
    dimension: int


class QdrantCatalog:
    def __init__(
        self,
        http: httpx.AsyncClient,
        embeddings: Embeddings,
        alias: str,
        *,
        search_limit: int,
    ) -> None:
        self._http = http
        self._embeddings = embeddings
        self._alias = alias
        self._search_limit = search_limit

    async def _request(self, method: str, path: str, **kwargs: Any) -> Any:
        try:
            response = await self._http.request(method, path, **kwargs)
            response.raise_for_status()
            envelope = response.json()
            if envelope["status"] != "ok":
                raise ValueError("Qdrant did not confirm the request")
            return envelope["result"]
        except (httpx.HTTPError, ValueError, KeyError, TypeError) as exc:
            raise ServiceError(503, "storage_unavailable") from exc

    async def _alias_target(self) -> str | None:
        result = await self._request("GET", "/aliases")
        try:
            for entry in result["aliases"]:
                if entry["alias_name"] == self._alias:
                    name = entry["collection_name"]
                    if not isinstance(name, str) or not name:
                        raise ValueError("Invalid Qdrant collection name")
                    return name
            return None
        except (ValueError, KeyError, TypeError) as exc:
            raise ServiceError(503, "storage_unavailable") from exc

    async def _collection(self, name: str) -> PublishedCatalog:
        result = await self._request("GET", f"/collections/{quote(name, safe='')}")
        try:
            config = result["config"]
            vectors = config["params"]["vectors"]
            dimension = vectors["size"]
            model = config["metadata"]["embedding_model"]
            if (
                result["status"] == "red"
                or type(dimension) is not int
                or dimension <= 0
                or vectors["distance"] != "Cosine"
                or not isinstance(model, str)
                or not model.strip()
            ):
                raise ValueError("Invalid Qdrant catalog configuration")
            return PublishedCatalog(name, model, dimension)
        except (KeyError, TypeError, ValueError) as exc:
            raise ServiceError(503, "storage_unavailable") from exc

    async def find_published(self) -> PublishedCatalog | None:
        name = await self._alias_target()
        return await self._collection(name) if name is not None else None

    async def find_collection(self, name: str) -> PublishedCatalog | None:
        try:
            return await self._collection(name)
        except ServiceError as exc:
            error = exc.__cause__
            if isinstance(error, httpx.HTTPStatusError) and error.response.status_code == 404:
                return None
            raise

    async def resolve(self) -> PublishedCatalog:
        catalog = await self.find_published()
        if catalog is None:
            raise ServiceError(503, "storage_unavailable")
        return catalog

    async def search_schema(self, query: str) -> list[dict[str, str]]:
        catalog = await self.resolve()
        [vector] = await self._embeddings.embed([query], model=catalog.model)
        if len(vector) != catalog.dimension:
            raise ServiceError(503, "model_unavailable")

        result = await self._request(
            "POST",
            f"/collections/{quote(catalog.name, safe='')}/points/query",
            json={
                "query": vector,
                "with_payload": ["table", "description"],
                "limit": self._search_limit,
            },
        )
        try:
            matches = []
            for point in result["points"]:
                payload = point["payload"]
                table, description = payload["table"], payload["description"]
                if not isinstance(table, str) or not isinstance(description, str):
                    raise TypeError("Invalid Qdrant catalog payload")
                matches.append({"table": table, "description": description})
            return matches
        except (ValueError, KeyError, TypeError) as exc:
            raise ServiceError(503, "storage_unavailable") from exc

    async def build_collection(
        self, descriptions: Sequence[dict[str, str]]
    ) -> PublishedCatalog:
        if len({item["table"] for item in descriptions}) != len(descriptions):
            raise ValueError("Duplicate table names in catalog")

        model = self._embeddings.model
        name = f"{self._alias}-{uuid4().hex}"
        path = f"/collections/{quote(name, safe='')}"
        collection_created = False
        batch_size = 16
        initial_texts = [item["description"] for item in descriptions[:batch_size]]
        vectors = await self._embeddings.embed(
            initial_texts or ["PostgreSQL schema catalog"], model=model
        )
        dimension = len(vectors[0])
        try:
            created = await self._request(
                "PUT",
                path,
                json={
                    "vectors": {"size": dimension, "distance": "Cosine"},
                    "metadata": {"embedding_model": model},
                },
            )
            if created is not True:
                raise ServiceError(503, "storage_unavailable")
            collection_created = True

            for offset in range(0, len(descriptions), batch_size):
                batch = descriptions[offset : offset + batch_size]
                if offset:
                    vectors = await self._embeddings.embed(
                        [item["description"] for item in batch], model=model
                    )
                if len(vectors[0]) != dimension:
                    raise ServiceError(503, "model_unavailable")

                upsert = await self._request(
                    "PUT",
                    f"{path}/points",
                    params={"wait": "true"},
                    json={
                        "points": [
                            {
                                "id": str(uuid5(NAMESPACE_URL, item["table"])),
                                "vector": vector,
                                "payload": item,
                            }
                            for item, vector in zip(batch, vectors, strict=True)
                        ]
                    },
                )
                if not isinstance(upsert, dict) or upsert.get("status") != "completed":
                    raise ServiceError(503, "storage_unavailable")

            count = await self._request(
                "POST", f"{path}/points/count", json={"exact": True}
            )
            if not isinstance(count, dict) or count.get("count") != len(descriptions):
                raise ServiceError(503, "storage_unavailable")

            collection = await self._collection(name)
            if collection.model != model or collection.dimension != dimension:
                raise ServiceError(503, "storage_unavailable")
            return collection
        except Exception:
            if collection_created:
                try:
                    await self._request("DELETE", path)
                except ServiceError:
                    logger.warning("Could not remove unpublished collection %s", name)
            raise

    async def switch_alias(self, name: str | None) -> str | None:
        previous = await self._alias_target()
        if previous == name:
            return previous

        actions = []
        if previous is not None:
            actions.append({"delete_alias": {"alias_name": self._alias}})
        if name is not None:
            actions.append(
                {"create_alias": {"alias_name": self._alias, "collection_name": name}}
            )
        try:
            updated = await self._request(
                "POST", "/collections/aliases", json={"actions": actions}
            )
            if updated is not True:
                raise ServiceError(503, "storage_unavailable")
        except ServiceError as exc:
            # The alias request may have applied even if its response was lost.
            try:
                current = await self._alias_target()
            except ServiceError:
                raise exc from None
            if current != name:
                raise
        return previous
