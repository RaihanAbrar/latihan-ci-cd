# Latihan CI/CD - Pipeline Code Quality

Proyek Python sederhana dengan pipeline CI di GitHub Actions: lint, format check, test, dan coverage gate minimal 80%.

## Menjalankan Secara Lokal

```bash
python -m venv venv
source venv/bin/activate        # Windows (WSL): source venv/bin/activate
pip install -r requirements.txt
pre-commit install              # aktifkan pre-commit hook

ruff check .                    # lint
black --check .                 # cek format
pytest --cov=main --cov-report=term-missing --cov-fail-under=80   # test + coverage
```

## Ringkasan Pipeline CI

Workflow: `.github/workflows/ci.yml` (job `quality`), berjalan pada `push` dan `pull_request` ke `main`.

1. Checkout kode
2. Setup Python 3.11 (dengan cache pip)
3. Install dependency
4. Lint dengan Ruff
5. Format check dengan Black
6. Test dengan pytest + coverage (gagal jika < 80%)
7. Upload laporan coverage ke Codecov

## Threshold Coverage

Minimal **80%** (`--cov-fail-under=80`). Jika di bawahnya, pipeline gagal dan merge ke `main` diblokir oleh branch protection.

## Branch Protection

Branch `main` dilindungi: wajib Pull Request, wajib status check `quality` hijau, dan branch harus up to date sebelum merge.
