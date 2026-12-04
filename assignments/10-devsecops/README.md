# Задание 10 — DevSecOps

| Событие | Проверки |
|---|---|
| Push в любую feature-ветку | Bandit (SAST) |
| Push / merge в develop | Bandit + ZAP (DAST) |
| Push / merge в main | Bandit + ZAP |

Merge создаёт push в целевую ветку, поэтому отдельный триггер pull_request не нужен. Ручной запуск также доступен через workflow_dispatch. Фильтра по изменённым файлам нет: проверяются все push.

Bandit анализирует исходники приложения. ZAP Full Scan поднимает приложение и PostgreSQL из Dockerfile задания 7, обходит страницы и запускает активные проверки. 

Контейнеры доступны только в отдельной сети 

## Локальный запуск

```bash
uv tool install bandit==1.9.4
bash assignments/10-devsecops/scripts/sast.sh
bash assignments/10-devsecops/scripts/dast.sh
```

Результаты появятся в reports. Отчёты хранятся в артефактах GitHub.
