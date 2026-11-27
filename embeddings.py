from collections.abc import Sequence
from math import isfinite

from openai import APIError, AsyncOpenAI

from api.errors import ServiceError


class Embeddings:
    def __init__(self, client: AsyncOpenAI, model: str) -> None:
        self._client = client
        self.model = model

    async def embed(
        self, texts: Sequence[str], *, model: str | None = None
    ) -> list[list[float]]:
        if not texts:
            return []
        try:
            response = await self._client.embeddings.create(
                model=self.model if model is None else model,
                input=list(texts),
                encoding_format="float",
            )
            items = sorted(response.data, key=lambda item: item.index)
            if [item.index for item in items] != list(range(len(texts))):
                raise ValueError("Unexpected embedding indexes")

            vectors = [item.embedding for item in items]
            dimension = len(vectors[0])
            if dimension == 0 or any(
                len(vector) != dimension or not all(isfinite(value) for value in vector)
                for vector in vectors
            ):
                raise ValueError("Invalid embedding vectors")
            return vectors
        except (APIError, AttributeError, TypeError, ValueError) as exc:
            raise ServiceError(503, "model_unavailable") from exc
