.PHONY: install dev test lint run

install:
	python -m pip install -r requirements-dev.txt

dev:
	uvicorn app.main:app --reload --port 8000

test:
	pytest

lint:
	ruff check .
	ruff format --check .

run:
	python -m app.bootstrap
	uvicorn app.main:app --host 0.0.0.0 --port 8080
