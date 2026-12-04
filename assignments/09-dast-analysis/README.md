# Задание 9 OWASP ZAP
## Запуск 

```bash
cp .env.example .env
docker compose up -d --build
docker compose ps
```

Адрес: http://127.0.0.1:8090/

Учебный пользователь PostgreSQL для входа в приложение:

- логин: `course_user`;
- пароль: `lab09-course-demo`.

## Остановка и пересборка

```bash
docker compose stop
docker compose up -d
docker compose up -d --build
docker compose logs --tail=50 web
```

```bash
docker compose down
```

```bash
docker compose down --volumes
docker compose up -d --build
```
