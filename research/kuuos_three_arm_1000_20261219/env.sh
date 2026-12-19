export PYTHONDONTWRITEBYTECODE=1
export PYTHONPATH="$PWD/up:$(find "$PWD/up/research/minimal_core" -type d|sort|paste -sd ':')"
