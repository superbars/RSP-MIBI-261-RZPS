# Задание 8 Анализ исходного кода SASTом

## Структура

- `reports/raw` - JSON-отчеты;
- `config/semgrep-custom.yml` — собственное правило поиска вулнов с SQL;
- `REPORT.md` — отчёт 

## Установка сканеров

```bash
uv tool install semgrep
uv tool install bandit
```

## Запуск

```bash
semgrep scan --config p/python --config p/security-audit --json \
    --output reports/raw/task3-semgrep.json \
    sources/task3

semgrep scan --config p/python --config p/security-audit  --json \
    --output reports/raw/task3-semgrep.json \
    sources/task3
```

```bash
bandit -r sources/task3 -f json -o reports/raw/task3-bandit.json
bandit -r sources/task7 -f json -o reports/raw/task7-bandit.json
```

```bash
semgrep scan --test --config config/semgrep-custom.yml tests/semgrep-custom.py
```

## Отчеты тут

```bash
jq '.results' reports/raw/task3-semgrep.json
jq '.results' reports/raw/task3-bandit.json
jq '.results' reports/raw/task7-semgrep.json
jq '.results' reports/raw/task7-bandit.json
```