# PIS_Lab8 — PubGuide

Лабораторна робота № 8 з проєктування інформаційних систем. Модель C4 описує перевірку й супровід публікації наукових результатів. У сценарії UC-09 автор дізнається, чи погоджено обране видання, чинну версію рукопису та відповідну версію бюджету.

## Запуск Structurizr Local

Docker запускає редактор архітектури. Вебінтерфейс PubGuide, API, MariaDB і файлове сховище належать до проєктної моделі.

**У Windows** розпакуйте весь архів, запустіть Docker Desktop у режимі Linux containers і відкрийте [start.cmd](start.cmd). Після перевірки DSL скрипт запустить Structurizr і відкриє сторінку у браузері. Для зупинки відкрийте [stop.cmd](stop.cmd).

**У терміналі** перейдіть до папки з файлом [compose.yaml](compose.yaml). Потрібен Docker із Compose v2. На Linux для збереження змін від імені поточного користувача спочатку виконайте `export LOCAL_UID=$(id -u) LOCAL_GID=$(id -g)`.

```sh
docker compose config -q
docker compose run --rm --no-deps structurizr validate -workspace /usr/local/structurizr/workspace.dsl
docker compose up -d
```

Під час першого запуску Docker завантажить образ. Відкрийте [робочий простір](http://127.0.0.1:8080/) і виберіть **Diagrams**. Для зупинки виконайте `docker compose down`. Якщо порт 8080 зайнятий, задайте змінну середовища `STRUCTURIZR_PORT`, наприклад 8088. Для діагностики виконайте `docker compose logs --tail=60 structurizr`.

## Діаграми звіту

| Рисунок | Подання у Structurizr | SVG | PNG |
| --- | --- | --- | --- |
| 8.1 | [Context](http://127.0.0.1:8080/workspace/1/diagrams#Context) | [Системний контекст](diagrams/8.1.svg) | [8.1](diagrams/8.1.png) |
| 8.2 | [Containers](http://127.0.0.1:8080/workspace/1/diagrams#Containers) | [Контейнери](diagrams/8.2.svg) | [8.2](diagrams/8.2.png) |
| 8.3 | [Components](http://127.0.0.1:8080/workspace/1/diagrams#Components) | [Компоненти API](diagrams/8.3.svg) | [8.3](diagrams/8.3.png) |
| 8.4 | [UC09](http://127.0.0.1:8080/workspace/1/diagrams#UC09) | [Визначення готовності подання](diagrams/8.4.svg) | [8.4](diagrams/8.4.png) |
| 8.5 | [ProductionView](http://127.0.0.1:8080/workspace/1/diagrams#ProductionView) | [Розгортання](diagrams/8.5.svg) | [8.5](diagrams/8.5.png) |

[workspace.dsl](workspace.dsl) визначає елементи, зв’язки, подання й стилі. [workspace.json](workspace.json) містить збережені координати. Зберігайте ці файли разом. Для звіту підписи й інтервали уточнено в SVG, тому перенесення рядків у редакторі може відрізнятися.

## Документація

- [Вихідні дані, матриця компонентів і класів, перевірка моделі](docs/model.md)
- [Рішення ADR-01–ADR-04 і трасування QR та CON](docs/ADR.md)
- [Уточнена діаграма класів ЛР № 7](docs/classes.svg) та [її вихідний код PlantUML](docs/classes.puml)

## Перевірка

У Compose закріплено образ Structurizr v2026.10.26 за SHA-256. Перевірено конфігурацію командою `docker compose config -q`. Команда `validate` з програми Structurizr цього образу завершилася з кодом 0 для DSL і JSON. Під час окремого запуску Structurizr Local через Java 21 сервер повернув усі п’ять подань із координатами та зв’язками з файлу JSON. У середовищі перевірки Docker Engine не мав доступу до локального сокета, тому контейнерний запуск потребує Docker на комп’ютері користувача.
