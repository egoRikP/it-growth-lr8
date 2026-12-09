# IT_Growth

**Архітектурна модель платформи персоналізованого професійного розвитку ІТ-початківців**

![C4](https://img.shields.io/badge/Architecture-C4-1168BD)
![Structurizr](https://img.shields.io/badge/Model-Structurizr%20DSL-438DD5)
![Status](https://img.shields.io/badge/Status-Architecture%20design-64748B)

Лабораторна робота № 8 з дисципліни «Проєктування інформаційних систем»  
Національний університет «Львівська політехніка» · Ігор Палига · ОІ-31

[Архітектурна модель DSL](workspace.dsl) · [Усі діаграми](diagrams/) · [Архітектурні рішення](docs/adr/) · [Трасування вимог](docs/traceability.md)

## Про систему

IT_Growth допомагає ІТ-початківцю визначити професійну ціль, виявити прогалини у знаннях, отримати індивідуальний план розвитку та відстежувати навчальний прогрес. Система також передбачає професійний супровід менторів і взаємодію з компаніями-партнерами.

**Шлях користувача:** професійна ціль → адаптивна діагностика → визначення прогалин → індивідуальний roadmap → навчання й практика → професійний відгук.

## Архітектура

Клієнт-серверна архітектура на основі **модульного моноліту** з окремими фоновими процесами та реляційною базою даних.

| Особи | Зовнішні системи | Контейнери | Компоненти API | Діаграми | ADR |
| :---: | :---: | :---: | :---: | :---: | :---: |
| 5 | 2 | 5 | 12 | 6 | 5 |

### Системний контекст — C1

[![Системний контекст IT_Growth](diagrams/C1_Context.png)](diagrams/C1_Context.png)

### Контейнери — C2

[![Контейнери IT_Growth](diagrams/C2_Containers.png)](diagrams/C2_Containers.png)

<details>
<summary><b>C3 — компоненти серверного API</b></summary>

[![Компоненти API](diagrams/C3_Components_API.png)](diagrams/C3_Components_API.png)

</details>

<details>
<summary><b>C4 — рівень коду: менторство</b></summary>

Фрагмент проєктної UML-діаграми класів. Уточнення архітектурних відповідальностей наведено в ADR-03 та звіті.

[![Рівень коду](diagrams/C4_Code_Mentorship.png)](diagrams/C4_Code_Mentorship.png)

</details>

<details>
<summary><b>Dynamic — UC-24: надати професійний відгук</b></summary>

[![Динамічна діаграма](diagrams/UC24_Dynamic.png)](diagrams/UC24_Dynamic.png)

</details>

<details>
<summary><b>Deployment — Production</b></summary>

[![Діаграма розгортання](diagrams/Production_Deployment.png)](diagrams/Production_Deployment.png)

</details>

## Технологічний стек

| Рівень | Технології |
| --- | --- |
| Клієнтський застосунок | React, TypeScript |
| Серверний API | Python, FastAPI, Pydantic |
| Доступ до даних | SQLAlchemy 2, MySQL 8 |
| Фонові процеси | Python, httpx |
| Розгортання | Nginx, Docker Compose, Ubuntu Server |
| Моделювання | Structurizr DSL, UML |

## Ключові архітектурні рішення

| ADR | Рішення |
| --- | --- |
| [ADR-01](docs/adr/ADR-01-architecture-style.md) | Модульний моноліт замість передчасного переходу до мікросервісів. |
| [ADR-02](docs/adr/ADR-02-roadmap-processing.md) | Фонове формування індивідуального плану без блокування API. |
| [ADR-03](docs/adr/ADR-03-notifications.md) | Transactional Outbox для асинхронних сповіщень; окремий сценарій після збереження відгуку. |
| [ADR-04](docs/adr/ADR-04-technology-and-persistence.md) | Централізований контроль доступу, Repository та Adapter. |
| [ADR-05](docs/adr/ADR-05-deployment-and-recovery.md) | Розгортання на одній VM, моніторинг і резервне копіювання. |

## Структура репозиторію

```text
it-growth-lr8/
├── workspace.dsl       # Архітектурна модель Structurizr
├── diagrams/           # Шість діаграм фінального звіту
├── docs/
│   ├── adr/            # П’ять архітектурних рішень
│   ├── traceability.md # Трасування QR та CON
│   └── validation.md   # Результати перевірки моделі
└── README.md
```

## Як переглянути модель

1. Відкрити [workspace.dsl](workspace.dsl) та скопіювати його вміст.
2. Перейти до [Structurizr DSL Playground](https://playground.structurizr.com/).
3. Вставити DSL у редактор та переглянути доступні подання: C1, C2, C3, Dynamic і Deployment.

Рівень C4 (Code) представлено окремим [UML-фрагментом](diagrams/C4_Code_Mentorship.png).

Для локальної синтаксичної перевірки за наявності встановленого Structurizr CLI:

```bash
structurizr-cli validate -workspace workspace.dsl
```

## Стан проєкту

Репозиторій містить архітектурну документацію та моделі, а не реалізацію готової платформи. Виконано зіставлення DSL з діаграмами; повторний запуск парсера та фактичні вимірювання показників якості не проводилися.

Докладніше: [перевірка моделі](docs/validation.md) · [трасування вимог](docs/traceability.md).

---

**IT_Growth** · Архітектурне моделювання програмної системи · 2026
