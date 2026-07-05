.PHONY: install install-full test lint generate train-quick train-hybrid api docker clean

install:
	python -m pip install -r requirements-lite.txt
	python -m pip install -e .

install-full:
	python -m pip install -e ".[full,dev]"

test:
	pytest -q

lint:
	ruff check src tests scripts

generate:
	python -m can_ids.cli generate-data --output data/sample/can_sample.csv --rows 6000

train-quick:
	python -m can_ids.cli train --config configs/quick.yaml

train-hybrid:
	python -m can_ids.cli train --config configs/hybrid.yaml

api:
	uvicorn can_ids.api:app --host 0.0.0.0 --port 8000 --reload

docker:
	docker compose up --build

clean:
	rm -rf artifacts/quick artifacts/hybrid reports/quick reports/hybrid .pytest_cache .ruff_cache
