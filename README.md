# Euler-Kernel-OS (`O!iS`)

[![DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.25094134.svg)](https://doi.org/10.5281/zenodo.25094134)

> *«Вселенная не играет в кости. Не её масштаб.»*  
> *Посвящается памяти моего деда, — механика с абсолютным слухом, который был моим педантичным романтиком, архивом смысла.*

[![Euler-Kernel-OS CI](https://github.com/ma555ter/Euler-Kernel-OS/actions/workflows/ci.yml/badge.svg)](https://github.com/ma555ter/Euler-Kernel-OS/actions/workflows/ci.yml) [![Deploy Pages](https://github.com/ma555ter/Euler-Kernel-OS/actions/workflows/pages.yml/badge.svg)](https://github.com/ma555ter/Euler-Kernel-OS/actions/workflows/pages.yml)

🌐 **Интерактивный веб-портал (Gaudi, Universe, Gravitation):** [https://ma555ter.github.io/Euler-Kernel-OS/](https://ma555ter.github.io/Euler-Kernel-OS/)



> **The Goryunov–Hawking Universe (Euler-kernel v2.2)**  
> Модульная операционная среда, объединяющая неассоциативную алгебру октонионов, топологию бутылки Клейна, формальную верификацию на Lean 4 и физические симуляции.

---

## Математический и вычислительный фундамент

* **Фазовый осциллятор `Z_24 x Z_21`:** синхронизация процессов с фундаментальным периодом $\mathrm{LCM}(24, 21) = 168$ тактов и автоматом состояний $\mathbb{Z}_4$.
* **8-мерная алгебра октонионов $\mathbb{O}$:** векторные вычисления на чистом ассемблере `x86-64 AVX2` по семи ориентированным прямым плоскости Фано.
* **Фрактальная БД на бутылке Клейна ($5 \times 5 \times 5$):** неориентируемая 3D-решётка с перекрутом Мёбиуса, 125-ричной адресацией (`k mod 125`) и динамической распаковкой кластеров.
* **Формальная верификация:** строгие машинные доказательства инвариантов памяти и отсутствия коллизий на языке **Lean 4**.

---

## Архитектура экосистемы (15 модулей)

### 1. `core/` — Низкоуровневое ядро и фрактальная БД

| Модуль | Стек | Назначение |
| :--- | :--- | :--- |
| [`Euler-Kernel`](https://github.com/ma555ter/Euler-Kernel) | Python / ASM | Главный оркестратор, 168-байтная ячейка и фазовый автомат |
| [`FractalKlein`](https://github.com/ma555ter/FractalKlein) | x86-64 ASM | Фрактальное key-value хранилище на 3D-решётке Клейна $5\times5\times5$ |
| [`OctoVec`](https://github.com/ma555ter/OctoVec) | AVX2 ASM | Векторный поисковый движок на октонионах плоскости Фано |
| [`Mechanics`](https://github.com/ma555ter/Mechanics) | Assembly | Низкоуровневые механические и гидродинамические примитивы |
| [`juvenile-sense`](https://github.com/ma555ter/juvenile-sense) | AVX2 ASM | Высокоскоростная пакетная обработка (период 504) и логирование |

### 2. `verification/` — Формальные доказательства

| Модуль | Стек | Назначение |
| :--- | :--- | :--- |
| [`Euler-Kernel-Lean4`](https://github.com/ma555ter/Euler-Kernel-Lean4) | Lean 4 / FFI | Математические доказательства безопасности памяти и FFI-аудит |

### 3. `gaudi/` — Связка «Симулятор + Веб-визуализатор»

| Модуль | Стек | Назначение |
| :--- | :--- | :--- |
| [`gaudi/simulator`](https://github.com/ma555ter/Gaudi-Vortex-Thermodynamics) | Python | Солверы решётки вихрей Онзагера, трубки Ранка — Хилша и CAD-сопла |
| [`gaudi/visualizer`](https://github.com/ma555ter/Da-Vinchi-Gaudi) | HTML / SVG | Интерактивный веб-визуализатор геометрии Да Винчи — Гауди |

### 4. `models/` — Полевые, квантовые и информационные модели

| Модуль | Стек | Назначение |
| :--- | :--- | :--- |
| [`Quantum-Field`](https://github.com/ma555ter/Quantum-Field) | Python | Моделирование квантовых полей в дискретной топологии |
| [`Info-Field`](https://github.com/ma555ter/Info-Field) | Python | Динамика информационных полей (*Staccato !¡ Legato*) |
| [`Homo-Sapiens`](https://github.com/ma555ter/Homo-Sapiens) | Python | Модели когнитивной и фазовой симметрии (*in !i yan*) |
| [`Information`](https://github.com/ma555ter/Information) | Python | Модели памяти и информационной скорости (*Memory !i Rapidity*) |
| [`mc2-hv`](https://github.com/ma555ter/mc2-hv) | Python | Связь фундаментальных констант энергии и кванта действия |

### 5. `apps/` — Интерактивные веб-порталы

| Модуль | Стек | Назначение |
| :--- | :--- | :--- |
| [`Goryunov-Hawking-Universe`](https://github.com/ma555ter/Goryunov-Hawking-Universe) | HTML / JS | Музыка сфер и меандр Планка |
| [`Information-i-Gravitation`](https://github.com/ma555ter/Information-i-Gravitation) | HTML / JS | Визуализация связи информации и гравитации |

---

## Быстрый старт

### Клонирование всей экосистемы
```bash
git clone --recurse-submodules https://github.com/ma555ter/Euler-Kernel-OS.git
 

cd Euler-Kernel-OS
```

### Основные команды управления (`Makefile`)
* **`make build`** — скомпилировать ассемблерные модули ядра (`core/`) в нативные библиотеки.
* **`make verify`** — запустить проверку формальных теорем (`lake build` в `verification/`).
* **`make test`** — прогнать верификацию и юнит-тесты по всем модулям.
* **`make gaudi`** — рассчитать вихревую термодинамику, сгенерировать SVG и открыть веб-визуализатор на `
* **`make gaudi-cad`** — сгенерировать 3D-модель вихревого сопла.
* **`make sync`** — подтянуть свежие коммиты сразу во все 15 репозиториев.

---

## Автор и публикации
- **Сергей Логинов (Sergey Loginov)** — [ORCID: 0009-0004-1837-2053](https://orcid.org/0009-0004-1837-2053) | [Euler-Kernel.com](https://euler-kernel.com)
* Лицензии модулей: **MIT** / **Apache-2.0** (см. `LICENSE` внутри соответствующих подмодулей).
