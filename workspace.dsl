workspace "PubGuide" "Перевірка та супровід публікації наукових результатів" {
  !impliedRelationships false
  model {
    author = person "Автор" "Координує підготовку й подання"
    co = person "Співавтор" "Працює з версіями та зауваженнями"
    lead = person "Науковий керівник" "Погоджує матеріали за участі в роботі"
    lib = person "Бібліотекар-консультант" "Перевіряє відомості про видання"
    fin = person "Відповідальний за фінансування" "Розглядає бюджет публікації"
    orcid = softwareSystem "ORCID" "Надає профіль дослідника" "External"
    cross = softwareSystem "Crossref" "Надає метадані видання" "External"
    doaj = softwareSystem "DOAJ" "Веде каталог відкритих журналів" "External"
    mail = softwareSystem "Поштовий сервіс" "Надає вибрані листи" "External"
    uni = softwareSystem "Університетський репозиторій" "Приймає матеріали" "External"

    sys = softwareSystem "PubGuide" "Супроводжує рукопис від підготовки до публікації" {
      web = container "Вебінтерфейс" "Форми п’яти ролей" "HTML, CSS, JS" "Browser"
      db = container "pubguide_lab4" "Записи й погодження" "MariaDB, InnoDB" "Database"
      files = container "Файлове сховище" "Версії та вкладення" "NFSv4" "Storage"
      api = container "API PubGuide" "Керує підготовкою та обліком подань" "Python, FastAPI" {
        group "Представлення" {
          gate = component "Доступ і маршрути" "Перевіряє права" "FastAPI"
        }
        group "Застосунок і домен" {
          work = component "Рукописи" "Веде версії та бюджети" "Python"
          journals = component "Видання" "Зіставляє картки й фіксує перевірки" "Python"
          agree = component "Погодження" "Фіксує рішення учасників" "Python"
          ready = component "Готовність" "Оцінює три групи рішень" "Python"
          history = component "Історія подань" "Веде спроби та зауваження" "Python"
        }
        group "Інфраструктура" {
          sci = component "Адаптер реєстрів" "Уніфікує відповіді" "HTTPX"
          repo = component "Репозиторії БД" "Виконують запити й транзакції" "SQLAlchemy"
          store = component "Доступ до файлів" "Звіряє вміст версій" "Python, hashlib"
          exchange = component "Адаптер обміну" "Обробляє листи та передавання" "HTTPX"
        }
      }
    }

    author -> sys "Готує рукопис і перевіряє готовність"
    co -> sys "Додає версії та погоджує їх"
    lead -> sys "Погоджує видання й рукопис"
    lib -> sys "Реєструє результат перевірки"
    fin -> sys "Погоджує версію бюджету"
    sys -> orcid "Читає дані дослідника"
    sys -> cross "Запитує відомості про видання"
    sys -> doaj "Шукає журнал у каталозі"
    sys -> mail "Отримує вибране листування"
    sys -> uni "Передає дозволену версію"

    author -> web "Оцінює готовність" "HTTPS"
    co -> web "Додає версію" "HTTPS"
    lead -> web "Погоджує матеріали" "HTTPS"
    lib -> web "Фіксує перевірку" "HTTPS"
    fin -> web "Погоджує бюджет" "HTTPS"
    web -> author "Показує оцінку" "UI"
    web -> api "Передає дані й файли" "HTTPS"
    api -> web "Повертає результат" "JSON/HTTPS"
    api -> db "Читає та записує дані" "SQL/TCP"
    api -> files "Читає й пише файли" "NFSv4/TCP"
    api -> orcid "Читає профіль" "GET/HTTPS"
    api -> cross "Читає метадані" "GET/HTTPS"
    api -> doaj "Шукає журнал" "GET/HTTPS"
    api -> mail "Читає вибрані листи" "GET/HTTPS"
    api -> uni "Передає матеріал" "POST/HTTPS"

    web -> gate "Надсилає запит" "HTTPS"
    gate -> work "Передає версію"
    gate -> journals "Передає запит про видання"
    gate -> agree "Передає рішення"
    gate -> ready "Запитує оцінку"
    gate -> history "Передає дані спроби"
    gate -> repo "Перевіряє участь"
    work -> sci "Уточнює профіль"
    work -> repo "Записує версії"
    work -> store "Додає файл"
    journals -> sci "Звіряє дані"
    journals -> repo "Оновлює картку"
    agree -> repo "Записує рішення"
    ready -> repo "Читає рішення й записує оцінку"
    history -> repo "Веде історію"
    history -> store "Читає версію"
    history -> exchange "Імпортує лист або передає файл"
    repo -> db "Виконує запити" "SQL/TCP"
    store -> files "Зберігає версії" "NFSv4/TCP"
    sci -> orcid "Читає профіль" "GET/HTTPS"
    sci -> cross "Читає метадані" "GET/HTTPS"
    sci -> doaj "Шукає журнал" "GET/HTTPS"
    exchange -> mail "Отримує лист" "GET/HTTPS"
    exchange -> uni "Передає файл" "POST/HTTPS"

    prod = deploymentEnvironment "Production" {
      deploymentNode "Пристрій користувача" "Робоче місце" "ПК або смартфон" {
        deploymentNode "Браузер" "Виконує форми" "Chrome, Firefox, Safari" {
          containerInstance web
        }
      }
      deploymentNode "Мережа університету" "Серверна частина" "TCP/IP" {
        deploymentNode "Сервер застосунку" "Обробляє запити" "Linux, Uvicorn" {
          containerInstance api
        }
        deploymentNode "Сервер даних" "Зберігає дані" "Linux" {
          deploymentNode "СКБД" "Виконує транзакції" "MariaDB, InnoDB" {
            containerInstance db
          }
          deploymentNode "Файлова служба" "Надає каталог" "NFSv4" {
            containerInstance files
          }
        }
      }
    }
  }

  views {
    systemContext sys "Context" "Системний контекст PubGuide" {
      include *
    }
    container sys "Containers" "Контейнери PubGuide" {
      include *
    }
    component api "Components" "Компоненти API PubGuide" {
      include *
    }
    dynamic sys "UC09" "UC-09. Визначити готовність подання" {
      1: author -> web "Вибирає подання"
      2: web -> api "Запитує оцінку"
      3: api -> db "Читає видання й версії"
      4: api -> db "Отримує рішення для UC-10"
      5: api -> db "Записує три ознаки й час"
      6: api -> web "Повертає збережену оцінку"
      7: web -> author "Показує результат"
    }
    deployment sys prod "ProductionView" "Розгортання PubGuide у Production" {
      include *
    }
    styles {
      element "Element" {
        color #ffffff
        stroke #555555
        metadata true
      }
      element "Person" {
        shape Person
        background #08427b
      }
      element "Software System" {
        background #2167a5
      }
      element "External" {
        background #626c77
      }
      element "Container" {
        background #2167a5
      }
      element "Browser" {
        shape WebBrowser
      }
      element "Database" {
        shape Cylinder
      }
      element "Storage" {
        shape Folder
      }
      element "Component" {
        background #c2def5
        color #000000
      }
      element "Deployment Node" {
        color #000000
      }
      relationship "Relationship" {
        style solid
      }
    }
  }
}
