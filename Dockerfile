FROM rg.fr-par.scw.cloud/djnd/parladata-slovenija:latest
COPY --from=ghcr.io/astral-sh/uv:latest /uv /uvx /usr/local/bin/
RUN apt-get update && apt-get install -y --no-install-recommends \
    g++ \
    pkg-config \
    libpoppler-cpp-dev \
    locales \
    locales-all \
    && rm -rf /var/lib/apt/lists/*

RUN /usr/local/bin/python -m pip install --upgrade pip

RUN mkdir /parser
WORKDIR /parser

ENV UV_COMPILE_BYTECODE=1 \
	UV_LINK_MODE=copy \
	UV_PYTHON_DOWNLOADS=0

# Install dependencies first (cached separately from app code changes).
# `--inexact` is required because the base image already has the
# parladata-slovenija dependencies installed into UV_PROJECT_ENVIRONMENT
# (/opt/venv). By default `uv sync` is exact and removes any package not
# listed in *this* project's uv.lock, which would wipe those out.
COPY pyproject.toml uv.lock ./
RUN --mount=type=cache,target=/root/.cache/uv \
	uv sync --locked --no-dev --no-install-project --inexact

COPY . .

RUN --mount=type=cache,target=/root/.cache/uv \
	uv sync --locked --no-dev --inexact

CMD bash run_nightly_parser_flow.sh
