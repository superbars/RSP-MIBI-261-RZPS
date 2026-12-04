# Задание 9. результаты DAST

## 1. Black Box

| Тип ошибки | Запрос (путь) | Подробности |
|---|---|---|
| Absence of Anti-CSRF Tokens - Medium | GET и POST `/` | В форме входа нет CSRF-токена.  |
| Content Security Policy Header Not Set - Medium | GET `/`, `/robots.txt`, `/sitemap.xml`; POST `/` | Нет заголовка CSP |
| Missing Anti-clickjacking Header - Medium | GET `/` | Нет `X-Frame-Options` и CSP `frame-ancestors`, которые ограничивают отображение страницы в чужом iframe.  |
| Server Leaks Version Information - Low | GET `/`, `/robots.txt`, `/sitemap.xml`, `/static/style.css`; POST `/` | В заголовке Server видны `Werkzeug/3.1.9 Python/3.12.13`. |
| X-Content-Type-Options Header Missing - Low | GET `/`, `/static/style.css` | Не установлен `X-Content-Type-Options: nosniff`. |
| Authentication Request Identified - Informational | POST `/` | ZAP распознал поля username и password |

## 2. Grey Box

| Тип ошибки | Запрос (путь) | Подробности |
|---|---|---|
| Path Traversal - High  | POST `/insert?table=teachers` - email; POST `/update` и `/update?table=teachers` - new_value | Три алерта с тестовыми значениями `insert` и `update`. Эти поля обрабатываются как значения SQL, операции чтения файлов по ним в коде отсутствуют. |
| SQL Injection - High | GET `/tables` - column2; POST `/update-many?table=enrollments` - new_value | Имена столбцов проходят белый список, значения передаются параметрами. Неверные значения дают 500. |
| Absence of Anti-CSRF Tokens - Medium | GET `/`, `/home`, `/insert`, `/tables` и `/tables?table=teachers&column1=&value1=&column2=&value2=` | У cookie авторизации `course_session` есть SameSite=Lax |
| Content Security Policy Header Not Set - Medium | GET `/`, `/home`, `/insert`, `/tables` и вариант `/tables` с параметрами | Пять экземпляров отсутствующего CSP  |
| Missing Anti-clickjacking Header - Medium | GET `/`, `/home`, `/insert`, `/tables` и вариант `/tables` с параметрами |  Отсутствие защиты  |
| Application Error Disclosure - Low | GET `/tables?column1=id&column2=id&table=teachers&value1=ZAP&value2=ZAP` |  Повторная проверка воспроизвела 500, но в ответе нет трассировки, путей или SQL |
| Cookie without SameSite Attribute - Low | POST `/insert`, `/update`, `/update?table=teachers` |  Это другая cookie (которую Flask использует для flash-сообщений), не `course_session` с данными авторизации. |
| Information Disclosure - Debug Error Messages - Low | GET `/tables?column1=id&column2=id&table=teachers&value1=ZAP&value2=ZAP` | `Internal Server Error`. Повторяет предыдущую находку на том же ответе. |
| Server Leaks Version Information - Low | GET `/`, `/home`, `/static/style.css`, `/tables`; POST `/` | Server заголовок с версиями Werkzeug и Python. |
| X-Content-Type-Options Header Missing - Low | GET `/`, `/home`, `/static/style.css`, `/tables` и вариант `/tables` с параметрами | Пять экземпляров отсутствия nosniff. |
| Authentication Request Identified - Informational | POST `/` | Распознана форма входа с пользователем course_user |
| Session Management Response Identified - Informational | POST `/`, GET `/home`, POST `/insert`, `/update` и их варианты с параметрами | Распознаны cookie `course_session` и `session`. Служебная информация о сессиях, не утечка сама по себе. |
| User Controllable HTML Element Attribute (Potential XSS) - Informational | GET и POST `/insert`, `/tables`, `/update`, `/update-many`| выбор table и столбцов отражается в атрибутах HTML. Значения ограничены белыми списками, шаблоны Jinja используют экранирование.  |

## 3. Summary

| Тип ошибки / проблема | Запрос (путь) | Подробности | Приоритет исправления / результат проверки |
|---|---|---|---|
| Некорректная обработка фильтра => HTTP 500 | GET `/tables`, column=id и value=ZAP; недоступное имя столбца | `choose_column()` и `parse_value()` вызываются до try. ValueError выходит из обработчика, пользователь получает 500. Перенести проверку внутрь обработки исключений и возвращать понятную ошибку ввода. | P1 |
| Нет CSRF-токенов | Форма входа `/`, формы на внутренних страницах | Добавить проверку токенов в POST-формах. | P2  |
| Нет защиты от clickjacking | `/`, `/home`, `/insert`, `/tables` | Задать CSP `frame-ancestors 'none'` либо подходящий X-Frame-Options. | P2 |
| Нет Content Security Policy | Публичные и внутренние HTML-страницы | Ограничить разрешённые источники содержимого. При настройке CSP одновременно можно исправить clickjacking через frame-ancestors. | P2 |
| SameSite не задан для Flask cookie session | POST `/insert`, `/update` |  настроить SESSION_COOKIE_SAMESITE для cookie flash-сообщений. | P3 |
| Нет X-Content-Type-Options | HTML-страницы и `/static/style.css` | Добавить заголовок `X-Content-Type-Options: nosniff`. | P3 |
| Раскрытие версий через Server | Ответы приложения | Уменьшить подробность заголовка при настройке рабочего сервера / обратного прокси. Скрытие версии не заменяет обновление зависимостей. | P3 |
| Распознаны вход и сессионные cookie | POST `/`, `/home`, формы | Authentication Request Identified и Session Management Response Identified описывают работу приложения. | Информационно |
| SQL Injection | GET `/tables`, POST `/update-many` | Белые списки и Identifier защищают имена, плейсхолдер защищает значения. Повторяющиеся параметры и ошибки валидации меняют ответы, что мешает сравнению страниц. SQL-код из значений не выполняется в проверенных точках. | Ложное срабатывание |
| Path Traversal | POST `/insert`, `/update` | В отмеченных полях нет пути к операции чтения файлов. В JSON нет evidence извлечённого файла. | Ложное срабатывание |
| Application Error Disclosure / Debug Error Messages | GET `/tables` с неверным числовым значением | Общий ответ 500 без traceback и внутренних путей. Реальная ошибка ввода уже вынесена в первую строку; считать её ещё и утечкой отладочных сведений оснований нет. | Ложное срабатывание |
| Potential XSS в атрибутах HTML | Параметры table, column1, column2, filter_column, target_column | Отражаются значения разрешённых вариантов, используется экранирование Jinja. XSS-пейлоад с исполнением не представлен. | Ложное срабатывание |
