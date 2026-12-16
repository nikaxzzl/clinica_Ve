VECTOR OF HEALTH / CLINIC MIND — инструкция по запуску

Состав:
- vector_health_fixed/app.py — Flask-приложение;
- vector_health_fixed/templates — HTML-страницы;
- vector_health_fixed/static — CSS и JavaScript;
- database/vector_health_full_1.sql — предоставленный SQL-дамп PostgreSQL;
- requirements.txt — зависимости Python.

1. УСТАНОВИТЕ ПРОГРАММЫ
- Python 3.10 или новее;
- PostgreSQL 15 или новее (дамп создан PostgreSQL 17);
- psql (обычно устанавливается вместе с PostgreSQL).

2. СОЗДАЙТЕ БАЗУ И ИМПОРТИРУЙТЕ ДАННЫЕ
Откройте терминал в корневой папке проекта. Создайте пустую БД:
    createdb -U postgres -h 127.0.0.1 -p 5433 Vector_of_Health

Если PostgreSQL у вас работает на порту 5432, замените 5433 на 5432.
Затем импортируйте предоставленный дамп:
    psql -U postgres -h 127.0.0.1 -p 5433 -d Vector_of_Health -v ON_ERROR_STOP=1 -f database/vector_health_full_1.sql

Если база уже существует и в ней есть нужные данные, НЕ импортируйте дамп поверх неё.
Сначала сделайте резервную копию. Дамп содержит CREATE TABLE и данные.

3. НАСТРОЙТЕ ПРИЛОЖЕНИЕ
Скопируйте:
    vector_health_fixed/.env.example
в:
    vector_health_fixed/.env
И заполните реальный пароль PostgreSQL и секрет Flask. При необходимости
измените DB_PORT. Не публикуйте файл .env.

4. УСТАНОВИТЕ ЗАВИСИМОСТИ
    python -m venv .venv

Windows:
    .venv\Scripts\activate

macOS/Linux:
    source .venv/bin/activate

    pip install -r requirements.txt

5. ЗАПУСТИТЕ
Перейдите в папку vector_health_fixed:
    cd vector_health_fixed
    python app.py

Откройте в браузере:
    http://127.0.0.1:5002/login

Проверка соединения с БД:
    http://127.0.0.1:5002/health

ВАЖНО
- При запуске приложение проверяет/добавляет совместимые элементы схемы и индексы.
  Оно не удаляет таблицы и не очищает данные.
- Роли и пароли в этом проекте демонстрационные. Это учебная версия, а не
  защищённая система для реальных медицинских данных.
- SMS/e-mail фактически не отправляются: приложение записывает уведомления
  в очередь базы данных.
- Перед первым запуском сделайте резервную копию базы.
