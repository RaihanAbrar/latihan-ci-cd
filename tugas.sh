#!/usr/bin/env bash
# Jalankan DARI DALAM folder latihan-ci-cd (hasil ekstrak zip).
# Prasyarat: git, python 3.11+, GitHub CLI (gh) -> https://cli.github.com , lalu `gh auth login`
# Pemakaian:  bash tugas.sh <fase>
#   fase: setup | uji-hook | repo | proteksi | pr-rusak | pr-perbaiki | pr-akhir
set -euo pipefail
REPO="https://github.com/RaihanAbrar/latihan-ci-cd.git"

case "${1:-}" in

setup)  # Persiapan + Latihan 1 (bagian setup)
  python3 -m venv venv
  # shellcheck disable=SC1091
  source venv/Scripts/activate
  pip install -r requirements.txt
  [ -d .git ] || git init -b main
  pre-commit install
  pre-commit run --all-files
  echo ">> Lanjut: bash tugas.sh uji-hook"
  ;;

uji-hook)  # Latihan 1.3 & 1.4 -> BUKTI no.1 (screenshot kedua commit)
  cp main.py /tmp/main_bagus.py
  cat > main.py <<'EOF'
import os
import sys
def tambah( a,b ):
    x=1
    return a+b
EOF
  git add main.py
  echo "=== SCREENSHOT #1: commit GAGAL ==="
  git commit -m "test hook" || true
  echo
  echo "Hook memodifikasi file. Dikembalikan ke versi rapi lalu commit ulang..."
  cp /tmp/main_bagus.py main.py
  git add main.py
  echo "=== SCREENSHOT #2: commit BERHASIL ==="
  git commit -m "feat: add basic function"
  echo ">> Lanjut: bash tugas.sh repo"
  ;;

repo)  # Latihan 2.1 & 2.2 (buat repo public + push)
  git add -A
  git commit -m "ci: add pipeline" || true
  gh repo create "$REPO" --public --source=. --remote=origin --push
  echo ">> Buka tab Actions di GitHub, tunggu hijau."
  echo ">> Simpan token Codecov (opsional):  gh secret set CODECOV_TOKEN"
  echo ">> Lanjut: bash tugas.sh proteksi"
  ;;

proteksi)  # Latihan 2.5 -> BUKTI no.4 (screenshot Settings -> Branches)
  OWNER=$(gh api user -q .login)
  gh api -X PUT "repos/$OWNER/$REPO/branches/main/protection" --input - <<'EOF'
{
  "required_status_checks": { "strict": true, "contexts": ["quality"] },
  "enforce_admins": true,
  "required_pull_request_reviews": { "required_approving_review_count": 0 },
  "restrictions": null
}
EOF
  echo "=== SCREENSHOT #3: https://github.com/$OWNER/$REPO/settings/branches ==="
  echo "Uji: git push origin main  (HARUS ditolak)"
  echo ">> Lanjut: bash tugas.sh pr-rusak"
  ;;

pr-rusak)  # Latihan 2.4 -> BUKTI no.5 (bagian gagal)
  git checkout main
  git checkout -b fitur-rusak
  cat > main.py <<'EOF'
def tambah(a, b):
    return a+b


def kurang(a, b):
    return a - b
EOF
  git add main.py
  git commit -m "feat: add function (broken format)"
  git push -u origin fitur-rusak
  gh pr create --base main --head fitur-rusak \
    --title "feat: add function (broken format)" \
    --body "PR sengaja gagal format Black untuk menguji quality gate."
  echo "=== SCREENSHOT #4: PR merah, tombol merge disabled ==="
  echo ">> Lanjut: bash tugas.sh pr-perbaiki"
  ;;

pr-perbaiki)  # Latihan 2.5 akhir -> BUKTI no.5 (bagian diperbaiki)
  git checkout fitur-rusak
  source venv/bin/activate 2>/dev/null || true
  black main.py
  git add main.py
  git commit -m "fix: format code with black"
  git push
  echo "Tunggu pipeline hijau, lalu merge:"
  gh pr view --web || true
  echo "  (atau)  gh pr merge --squash"
  echo ">> Lanjut: bash tugas.sh pr-akhir"
  ;;

pr-akhir)  # Tugas akhir: PR README + coverage gate 80%
  git checkout main
  git pull origin main
  git checkout -b tugas-akhir
  git add -A
  git commit -m "docs: add README and finalize pipeline" || echo "(tidak ada perubahan)"
  git push -u origin tugas-akhir
  gh pr create --base main --head tugas-akhir \
    --title "docs: README dan coverage gate 80%" \
    --body "Tugas akhir: lint, format, test, coverage >= 80%."
  echo "Setelah hijau:  gh pr merge --squash"
  ;;

*)
  grep '^#' "$0" | head -8
  ;;
esac
