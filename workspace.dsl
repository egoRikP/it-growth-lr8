workspace "IT_Growth" "Модель C4 системи персоналізованого професійного розвитку ІТ-початківців" {

    !impliedRelationships false

    model {

        // Особи E1–E5
        learner = person "ІТ-початківець" "Користувач, який прагне розвинути професійні компетентності та підготуватися до роботи в ІТ (E1)."
        mentor = person "Ментор" "Фахівець із підтвердженою експертизою, який забезпечує професійний супровід ІТ-початківців (E2)."
        partner = person "Представник компанії-партнера" "Уповноважений представник компанії, зацікавленої в розвитку та залученні ІТ-фахівців (E3)."
        admin = person "Адміністратор" "Відповідає за керування платформою, достовірність довідників і дотримання правил доступу (E4)."
        author = person "Автор контенту" "Відповідає за якість та актуальність освітнього і діагностичного контенту платформи (E5)."

        // Зовнішні системи
        notifySvc = softwareSystem "Сервіс сповіщень" "Зовнішня система доставки повідомлень користувачам (E6)." "External"
        monitorSvc = softwareSystem "Сервіс моніторингу" "Зовнішня система контролю доступності, працездатності платформи та реєстрації періодів простою." "External"

        itGrowth = softwareSystem "IT_Growth" "Платформа персоналізованого професійного розвитку ІТ-початківців: вибір професійної цілі, адаптивна діагностика, індивідуальний план розвитку, навчання, менторство та партнерські можливості." {

            web = container "Веб-застосунок" "Єдиний клієнтський інтерфейс для п’яти ролей платформи: профілі, діагностика, плани розвитку, навчання, менторство та партнерські можливості." "TypeScript, React (SPA)" "Browser"

            api = container "Серверний API" "Центральний серверний застосунок: бізнес-правила, контроль доступу, координація сценаріїв, транзакцій та зовнішніх інтеграцій." "Python, FastAPI" {

                group "Шар представлення" {
                    restControllers = component "REST Controllers" "HTTP-інтерфейс серверного застосунку, валідація формату запитів і формування відповідей; надає /api/health." "FastAPI routers, Pydantic"
                }

                group "Шар застосунку" {
                    accessControl = component "Access Control" "Єдина точка перевірки автентифікації та авторизації захищених операцій; враховує актуальний стан облікового запису (CON-01, QR-04)." "Python, JWT"
                    profileSvc = component "Profile Service" "Керує ідентичністю учасників, обліковими записами, згодами та адміністративними рішеннями (UC-01–05)." "Python-модуль"
                    assessmentSvc = component "Goal & Assessment Service" "Визначає професійну ціль, оцінює компетентності адаптивними тестами та автоматично ініціює формування плану після діагностики (UC-06–09, UC-16)." "Python-модуль"
                    roadmapSvc = component "Learning & Roadmap Service" "Забезпечує перегляд індивідуального плану та стану його формування, навчальних матеріалів, практичних завдань і прогресу (UC-11–15)." "Python-модуль"
                    mentorshipCtl = component "Mentorship Controller" "Координує життєвий цикл менторської взаємодії та дотримання її бізнес-правил (UC-17–21, UC-24–25)." "Python-модуль"
                    contextSvc = component "Mentor Context Service" "Формує незмінний MentorContext із доступної ментору інформації; не розкриває недозволені дані (UC-22–23)." "Python-модуль"
                    partnerSvc = component "Partner Service" "Реалізує правила взаємодії з компаніями-партнерами, зокрема доступ до профілів лише за чинною згодою (UC-26–28)." "Python-модуль"
                    catalogSvc = component "Catalog & Content Service" "Підтримує актуальність предметних довідників та освітнього контенту без зміни програмного коду (UC-29–32, QR-07)." "Python-модуль"
                    notificationService = component "Notification Service" "Координує транзакційну реєстрацію асинхронних сповіщень (UC-09, UC-21) і синхронне передавання O13 після запису відгуку (UC-24)." "Python-модуль"
                }

                group "Шар інфраструктури" {
                    repos = component "MySQL Repositories" "Абстрагує доступ до сховища; реалізує IMentorRepository, IMentorRequestRepository, IMentorContextReader та інші порти. Забезпечує спільну транзакцію для предметних змін і реєстрації фонових завдань (Repository)." "SQLAlchemy 2"
                    notifyAdapter = component "Notification Adapter" "Ізолює прикладну логіку від зовнішнього API сповіщень, реалізує INotificationGateway (Adapter, QR-08). Адаптер повторно використовує Notification Worker." "Python, httpx"
                }
            }

            worker = container "Roadmap Worker" "Фонове визначення прогалин навичок і формування плану за завданнями, автоматично зареєстрованими після діагностики (UC-10–11)." "Python, фоновий процес"

            notificationWorker = container "Notification Worker" "Фоновий процес асинхронного передавання сповіщень за подіями оцінювання та розгляду менторських запитів, з повторними спробами (UC-09, UC-21)." "Python, httpx"

            db = container "База даних it_growth" "Реляційне сховище предметних даних та історії розвитку: 22 предметні й дві технічні таблиці (roadmap_jobs, notification_jobs)." "MySQL 8" "Database"
        }

        // Рівень 1 - системний контекст
        learner -> itGrowth "Керує профілем і згодами, обирає ціль, проходить діагностику, виконує план і звертається до менторів"
        mentor -> itGrowth "Веде профіль експертизи, розглядає запити та надає професійні відгуки"
        partner -> itGrowth "Публікує стажування й практичні кейси, переглядає профілі за згодою"
        admin -> itGrowth "Керує ролями, верифікує менторів і представників компаній-партнерів, веде каталоги"
        author -> itGrowth "Створює та редагує матеріали, діагностичні тести й практичні завдання"
        itGrowth -> notifySvc "Передає дані для надсилання сповіщень (O13)"
        notifySvc -> learner "Доставляє сповіщення про оцінювання та менторську взаємодію"
        monitorSvc -> itGrowth "Періодично перевіряє доступність платформи"

        // Рівень 2 - контейнери
        learner -> web "Вводить дані профілю, обирає ціль, відповідає на тести, подає роботи й переглядає прогрес та відгуки" "HTTPS"
        mentor -> web "Редагує експертизу, переглядає дозволений контекст, подає рішення та відгуки" "HTTPS"
        partner -> web "Заповнює форми пропозицій і переглядає дозволені профілі кандидатів" "HTTPS"
        admin -> web "Опрацьовує заявки на верифікацію, налаштовує ролі та довідники" "HTTPS"
        author -> web "Заповнює форми матеріалів, тестів і практичних завдань" "HTTPS"
        web -> api "Надсилає REST-запити та отримує результати операцій" "JSON/HTTPS"
        api -> db "Читає предметні дані; атомарно зберігає зміни й реєструє відповідні фонові завдання" "SQL/TCP"
        api -> notifySvc "Після збереження відгуку передає O13 та очікує підтвердження приймання в межах 1 с (UC-24)" "JSON/HTTPS"
        worker -> db "Отримує завдання з roadmap_jobs та дані оцінювання, атомарно записує прогалини, план і кроки" "SQL/TCP"
        notificationWorker -> db "Отримує завдання з notification_jobs, фіксує підтвердження, помилки та повторні спроби" "SQL/TCP"
        notificationWorker -> notifySvc "Передає O13 за умовних подій UC-09 і UC-21, незалежно від відповіді API користувачу" "JSON/HTTPS"
        monitorSvc -> api "Запитує стан працездатності через GET /api/health" "HTTPS"

        // Рівень 3 - компоненти Серверного API
        web -> restControllers "Передає параметри HTTP-запитів і отримує структуровані відповіді" "JSON/HTTPS"
        monitorSvc -> restControllers "Викликає публічну кінцеву точку GET /api/health" "HTTPS"
        restControllers -> accessControl "Передає токен захищеного запиту для перевірки прав"
        restControllers -> profileSvc "Передає облікові дані та запити зміни профілю, згод, ролей і статусів"
        restControllers -> assessmentSvc "Передає вибір цілі, запити рекомендацій і відповіді на діагностичні питання"
        restControllers -> roadmapSvc "Передає запити стану плану, навчання та прогресу"
        restControllers -> mentorshipCtl "Передає критерії підбору, дані експертизи, запити, рішення та тексти відгуків"
        restControllers -> partnerSvc "Передає дані пропозицій, запити їх перегляду та пошуку дозволених профілів"
        restControllers -> catalogSvc "Передає зміни професій, навичок, навчального контенту й тестів"
        mentorshipCtl -> contextSvc "Запитує MentorContext за ідентифікатором прийнятого запиту та поточного ментора"
        assessmentSvc -> notificationService "Передає умовну подію O13 до фіксації транзакції (UC-09)"
        mentorshipCtl -> notificationService "Передає O13 до фіксації транзакції (UC-21) або після збереження відгуку (UC-24)"
        notificationService -> repos "Реєструє notification_jobs у поточній транзакції (UC-09, UC-21)"
        notificationService -> notifyAdapter "Передає O13 після запису відгуку; бюджет E6 до 1 с (UC-24)"
        accessControl -> repos "Отримує актуальні ролі, статуси та дані для перевірки прав"
        profileSvc -> repos "Читає облікові дані, записує профілі, згоди, ролі та статуси"
        assessmentSvc -> repos "Читає каталоги й питання; атомарно зберігає результати діагностики та roadmap_jobs"
        roadmapSvc -> repos "Читає плани, стан завдань і матеріали, зберігає роботи та прогрес"
        mentorshipCtl -> repos "Читає менторів і запити, атомарно записує рішення та відгуки, отримує O13"
        contextSvc -> repos "Отримує дозволені проєкції цілі, плану, рівнів, прогалин і роботи"
        partnerSvc -> repos "Читає чинні згоди та дозволені профілі, отримує й записує пропозиції"
        catalogSvc -> repos "Читає та оновлює професії, навички, контент і питання тестів"
        repos -> db "Виконує SQL-запити та транзакції читання й запису" "SQL/TCP"
        notifyAdapter -> notifySvc "Передає O13 та обробляє підтвердження або тайм-аут до 1 с (UC-24)" "JSON/HTTPS"

        // Після успішної діагностики результат і roadmap_jobs фіксуються в одній транзакції.
        // Умовні події UC-09/21: предметні зміни та notification_jobs фіксуються атомарно.
        // UC-24: виклик E6 після збереження відгуку; сумарний бюджет виклику до 1 с.

        // Розгортання
        prod = deploymentEnvironment "Production" {

            deploymentNode "Пристрій користувача" "Клієнтське середовище доступу до платформи." "ПК або смартфон" {
                deploymentNode "Веб-браузер" "Середовище виконання клієнтського React SPA." "Chrome, Firefox, Safari, Edge" {
                    webInst = containerInstance web
                }
            }

            deploymentNode "VM IT_Growth" "Спільний обчислювальний вузол серверної частини; єдина точка відмови (QR-03 потребує перевірки)." "Ubuntu Server 24.04 LTS" {
                deploymentNode "Docker Engine" "Ізолює серверні процеси та керує їх життєвим циклом." "Docker Compose, restart: always" {
                    proxy = infrastructureNode "Зворотний проксі" "Єдина мережева точка входу до серверної інфраструктури; завершує TLS та роздає статичні файли SPA." "Nginx"
                    apiInst = containerInstance api
                    workerInst = containerInstance worker
                    notificationWorkerInst = containerInstance notificationWorker
                    deploymentNode "СКБД" "Середовище виконання MySQL із постійним зберіганням даних." "MySQL 8, постійний том" {
                        dbInst = containerInstance db
                    }
                }
                backup = infrastructureNode "Резервне копіювання" "Автоматизоване створення дампів MySQL та їх передавання у віддалене сховище для відновлення після збоїв." "cron, mysqldump, S3-клієнт"
            }

            deploymentNode "Хмара сервісу сповіщень" "Інфраструктура незалежного постачальника доставки повідомлень." "SaaS, REST API" {
                notifyInst = softwareSystemInstance notifySvc
            }

            deploymentNode "Хмара сервісу моніторингу" "Інфраструктура зовнішнього спостереження за доступністю платформи." "SaaS, HTTP-перевірки" {
                monitorInst = softwareSystemInstance monitorSvc
            }

            deploymentNode "Віддалена інфраструктура резервування" "Окреме від VM середовище зберігання резервних копій." "Об'єктне сховище" {
                backupStorage = infrastructureNode "Сховище резервних копій" "Захищене зберігання зашифрованих дампів БД для відновлення у разі втрати основного вузла." "S3-сумісне сховище"
            }
        }

        webInst -> proxy "Завантажує ресурси SPA та надсилає запити до /api" "HTTPS, 443"
        monitorInst -> proxy "Виконує зовнішню перевірку GET /api/health" "HTTPS, 443"
        proxy -> apiInst "Перенаправляє запити /api у внутрішній мережі Docker" "HTTP, 8000"
        backup -> dbInst "Щодня зчитує дані MySQL для створення узгодженого дампа" "SQL/TCP"
        backup -> backupStorage "Передає зашифровані резервні копії поза VM" "S3 API/HTTPS"
    }

    views {

        systemContext itGrowth "C1_Context" "Діаграма системного контексту IT_Growth" {
            include *
            autoLayout tb 360 170
        }

        container itGrowth "C2_Containers" "Діаграма контейнерів IT_Growth" {
            include *
            exclude relationship==notifySvc->learner
            autoLayout tb 420 180
        }

        component api "C3_Components_API" "Діаграма компонентів контейнера Серверний API" {
            include *
            autoLayout tb 420 180
        }

        dynamic itGrowth "UC24_Dynamic" "UC-24 «Надати професійний відгук»: успішний сценарій із дозволеним результатом завдання" {
            mentor -> web "Відкриває прийнятий менторський запит для надання відгуку"
            web -> api "Запитує дозволений контекст вибраного запиту"
            api -> db "Читає актуальний профіль ментора та стан запиту для перевірки прав"
            api -> db "Після перевірки ролі, верифікації, належності та accepted читає ціль, план, рівні й прогалини"
            api -> db "Після перевірки належності роботи цілі та mentor_access_allowed читає дозволений результат"
            mentor -> web "Переглядає дозволений контекст, готує та підтверджує текст відгуку"
            web -> api "Передає текст професійного відгуку для збереження"
            api -> db "Повторно читає профіль ментора та запит для перевірки прав і стану"
            api -> db "Після перевірки прав і тексту атомарно зберігає відгук із повторною перевіркою доступу та стану"
            api -> db "Отримує дані O13 для збереженого відгуку"
            api -> notifySvc "Передає O13 після збереження відгуку та очікує підтвердження приймання до 1 с"
            autoLayout lr 420 220
        }

        deployment * prod "Production_Deployment" "Діаграма розгортання IT_Growth, Production" {
            include *
            exclude relationship==webInst->apiInst
            exclude relationship==monitorInst->apiInst
            autoLayout lr 360 200
        }

        styles {
            // Common dimensions and typography for consistent diagrams.
            element "Element" {
                color #ffffff
                width 450
                height 280
                fontSize 24
            }
            element "Person" {
                shape Person
                background #08427b
                width 420
                height 360
            }
            element "Software System" {
                background #1168bd
            }
            element "External" {
                background #8b8b8b
            }
            element "Container" {
                background #438dd5
            }
            element "Browser" {
                shape WebBrowser
            }
            element "Database" {
                shape Cylinder
            }
            element "Component" {
                background #85bbf0
                color #000000
                width 460
                height 280
                fontSize 23
            }
            element "Deployment Node" {
                background #ffffff
                color #000000
            }
            element "Infrastructure Node" {
                background #ffffff
                color #000000
            }
            relationship "Relationship" {
                color #526174
                thickness 3
                fontSize 21
                width 360
                routing Direct
            }
        }
    }
}
