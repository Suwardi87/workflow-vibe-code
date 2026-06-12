# Python Template

Stack-specific notes for Python + FastAPI/Django.

## Dev Commands
```bash
python -m venv venv && source venv/bin/activate  # Setup venv
pip install -r requirements.txt                  # Install deps
pip install -e ".[dev]"                           # Install with dev extras
python -m pytest                                 # Run tests
python -m pytest --watch                         # Watch mode (needs pytest-watch)
python -m pytest -x                              # Stop on first failure
python -m pytest tests/test_file.py              # Single test file
python -m pytest tests/test_file.py::test_name   # Single test
ruff check .                                     # Lint
ruff format .                                    # Format
mypy .                                           # Type check
```

## Verification Order
1. `ruff check .`
2. `ruff format --check .`
3. `mypy .` (if configured)
4. `python -m pytest`

## Conventions
- FastAPI: routes in `app/routers/`, schemas in `app/schemas/`, models in `app/models/`
- Django: apps in project, views in `views.py`, models in `models.py`
- Pydantic for validation
- `requirements.txt` or `pyproject.toml` for deps
- `tests/` directory mirrors `app/` structure

## Gotchas
- Always activate venv before running commands
- `ruff` replaces flake8 + isort + black
- FastAPI auto-docs — keep route descriptions clear
