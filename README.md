# AI-Based CAN Bus Intrusion Detection for Autonomous Vehicle Networks

A reproducible machine-learning project for detecting malicious Controller Area Network (CAN) traffic using **feature engineering**, **XGBoost**, a **TensorFlow 1D-CNN**, and a probability-level **hybrid ensemble**.

> **Repository status**
>
> This repository is a clean, GitHub-ready reconstruction of the implementation described in the project CV: Python, TensorFlow CNN, XGBoost, feature engineering, real-time inference and hybrid classification. The original university thesis PDF, original raw dataset and original experiment logs were not available when this repository was assembled. Therefore, the code is complete and runnable, but any historical metric—such as the CV-reported **96.2% detection accuracy**—must be presented as a reported result, not as a result reproduced by this repository, until the original data and split are added.

## What this project demonstrates

- Parsing common CAN CSV formats and normalising hexadecimal CAN identifiers
- Payload and temporal feature engineering
- Stratified train/validation/test splitting
- XGBoost multiclass attack classification
- TensorFlow 1D-CNN classification
- Validation-weighted hybrid probability fusion
- Accuracy, balanced accuracy, macro/weighted F1, per-class report and confusion matrix
- Saved preprocessing and model artifacts
- Stateful near-real-time CAN-frame inference
- FastAPI service with single and batch prediction endpoints
- Docker packaging, tests and GitHub Actions CI
- Synthetic CAN traffic generator for a fully runnable demonstration

## Architecture

```mermaid
flowchart LR
    A[CAN frames / CSV] --> B[Schema validation]
    B --> C[CAN ID + payload normalisation]
    C --> D[Temporal and payload feature engineering]
    D --> E[Train / validation / test split]
    E --> F[StandardScaler]
    F --> G[XGBoost]
    F --> H[1D CNN]
    G --> I[Probability fusion]
    H --> I
    I --> J[Attack class + confidence]
    J --> K[FastAPI / real-time stream]
```

## Attack classes in the demonstration dataset

The included synthetic generator creates five classes:

- `normal`
- `dos`
- `fuzzy`
- `gear_spoof`
- `rpm_spoof`

The pipeline is not tied to these labels. It learns the labels present in the configured CSV.

## Repository layout

```text
.
├── artifacts/demo/             # Ready-to-use XGBoost demo model
├── configs/                    # Quick and full hybrid experiment configs
├── data/sample/                # Synthetic, non-sensitive demonstration data
├── docs/                       # Architecture, report, model/data cards and interview notes
├── notebooks/                  # End-to-end notebook
├── reports/                    # Reproducible metrics and figures
├── scripts/                    # Convenience entry points
├── src/can_ids/                # Production-style Python package
├── tests/                      # Unit and API tests
├── .github/workflows/ci.yml    # Continuous integration
├── Dockerfile
├── docker-compose.yml
├── Makefile
├── pyproject.toml
└── requirements*.txt
```

## Quick start: use the included demo model

Recommended: Python 3.11.

```bash
python -m venv .venv
source .venv/bin/activate             # Windows: .venv\\Scripts\\activate
python -m pip install --upgrade pip
pip install -r requirements-lite.txt
pip install -e .
uvicorn can_ids.api:app --host 0.0.0.0 --port 8000
```

Verify:

```bash
curl http://localhost:8000/health
```

Open interactive API documentation:

```text
http://localhost:8000/docs
```

Example request:

```bash
curl -X POST http://localhost:8000/predict \
  -H "Content-Type: application/json" \
  -d '{
    "timestamp": 0.001,
    "can_id": "0x000",
    "dlc": 8,
    "data": [0,0,0,0,0,0,0,0]
  }'
```

## Train a quick XGBoost experiment

```bash
python -m can_ids.cli generate-data --output data/sample/can_sample.csv --rows 6000
python -m can_ids.cli train --config configs/quick.yaml
```

Outputs are written to `artifacts/quick/` and `reports/quick/`.

## Train the full CNN + XGBoost hybrid

TensorFlow is intentionally optional because installation is heavier.

```bash
pip install -e ".[full]"
python -m can_ids.cli train --config configs/hybrid.yaml
```

The hybrid trainer:

1. Fits preprocessing only on the training split.
2. Trains XGBoost and CNN independently.
3. Measures validation macro-F1 for both models.
4. Converts those scores into ensemble weights.
5. Evaluates the frozen ensemble once on the test split.

## Use a real CAN dataset

Place the dataset under `data/raw/` and ensure it can be mapped to:

```text
timestamp, can_id, dlc, byte_0, byte_1, ..., byte_7, label
```

Hexadecimal IDs such as `0x316` and `316` are supported. Missing payload bytes are padded with zero. Configure the path and column aliases in YAML. See [`docs/DATA_CARD.md`](docs/DATA_CARD.md).

## Run tests

```bash
pip install -e ".[dev]"
pytest -q
```

## Docker

```bash
docker compose up --build
```

The service is available at `http://localhost:8000`.

## Interview summary

> I designed a hybrid intrusion-detection pipeline for automotive CAN traffic. The pipeline validates and normalises CAN frames, derives payload and timing features, and compares an XGBoost classifier with a one-dimensional CNN. I combine their class probabilities using weights selected on validation macro-F1, then evaluate the frozen ensemble on a held-out test set. The same preprocessing and model artifacts are loaded by a stateful FastAPI inference service for near-real-time classification. I used stratified splits, per-class metrics and confusion matrices because accuracy alone can hide missed attacks or excessive false positives.

More detail is in [`docs/INTERVIEW_NOTES.md`](docs/INTERVIEW_NOTES.md).

## Academic integrity and confidentiality

Before uploading this repository as your university work:

1. Add your original thesis PDF only if your university permits public sharing.
2. Replace the synthetic dataset with a lawful public dataset link or with instructions for obtaining the original dataset.
3. Do not upload confidential, licensed or personally identifying data.
4. Replace reconstructed text with your actual methodology and exact experimental settings.
5. Re-run experiments and commit the generated metrics before claiming any numerical result.

## License

Code is provided under the MIT License. Dataset licensing is separate and must be checked before redistribution.
