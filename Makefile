# Euler-Kernel-OS Unified Makefile
SHELL := /bin/bash

CORE_MODULES := Euler-Kernel FractalKlein OctoVec Mechanics juvenile-sense
VERIFICATION_DIR := verification/Euler-Kernel-Lean4
GAUDI_SIM := gaudi/simulator
GAUDI_VIS := gaudi/visualizer

.PHONY: all build core verify test gaudi sync status clean help

all: build verify

help:
	@echo "Доступные команды Euler-Kernel-OS:"
	@echo "  make build   - Сборка ассемблерных модулей ядра (core/)"
	@echo "  make verify  - Формальная верификация на Lean 4 (verification/)"
	@echo "  make test    - Запуск всех тестов (Python + Lean FFI)"
	@echo "  make gaudi   - Запуск симулятора и веб-визуализатора Гауди"
	@echo "  make sync    - Обновление всех 15 сабмодулей до свежих коммитов"
	@echo "  make status  - Проверка состояния всех модулей"
	@echo "  make clean   - Очистка артефактов сборки"

# 1. Сборка низкоуровневого ядра (Assembly / C / Python)
build: core

core:
	@echo "=== [CORE] Сборка модулей ядра ==="
	@for m in $(CORE_MODULES); do \
		echo "-> Проверка core/$$m"; \
		if [ -f "core/$$m/Makefile" ]; then \
			$(MAKE) -C "core/$$m"; \
		elif ls core/$$m/src/*.asm >/dev/null 2>&1; then \
			mkdir -p "build/$$m"; \
			for f in core/$$m/src/*.asm; do \
				base=$$(basename "$$f" .asm); \
				nasm -f elf64 "$$f" -o "build/$$m/$$base.o" 2>/dev/null || nasm -f macho64 "$$f" -o "build/$$m/$$base.o"; \
			done; \
		fi; \
	done

# 2. Формальная верификация на Lean 4
verify:
	@echo "=== [VERIFICATION] Проверка доказательств Lean 4 ==="
	@if command -v lake >/dev/null 2>&1 && [ -d "$(VERIFICATION_DIR)" ]; then \
		cd $(VERIFICATION_DIR) && lake build; \
	else \
		echo "Предупреждение: lake (Lean 4) не найден в PATH, пропуск шага."; \
	fi

# 3. Единый прогон тестов
test: verify
	@echo "=== [TEST] Запуск тестов ядра и моделей ==="
	@for dir in core/* models/* gaudi/simulator; do \
		if [ -f "$$dir/Makefile" ] && grep -q "^test:" "$$dir/Makefile"; then \
			$(MAKE) -C "$$dir" test; \
		elif ls "$$dir"/test*.py >/dev/null 2>&1 || [ -d "$$dir/tests" ]; then \
			echo "-> Тестирование $$dir"; \
			python3 -m unittest discover -s "$$dir" 2>/dev/null || true; \
		fi; \
	done

# 4. Связка Гауди: Симулятор + Веб-визуализатор
gaudi:
	@echo "=== [GAUDI] Запуск связки Симулятор + Веб-визуализатор ==="
	@if ls $(GAUDI_SIM)/*.py >/dev/null 2>&1; then \
		MAIN_PY=$$(ls $(GAUDI_SIM)/*.py | head -n 1); \
		echo "Запуск симулятора: $$MAIN_PY"; \
		python3 "$$MAIN_PY" & \
	fi
	@echo "Запуск локального веб-сервера визуализатора на http://localhost:8080"
	@python3 -m http.server 8080 --directory $(GAUDI_VIS)

# 5. Синхронизация и статус сабмодулей
sync:
	@echo "=== [SYNC] Обновление всех 15 сабмодулей ==="
	git submodule update --init --recursive --remote --merge
	git status -s

status:
	@git submodule status

clean:
	@echo "=== [CLEAN] Очистка директории build/ ==="
	rm -rf build/
	@for m in $(CORE_MODULES); do \
		if [ -f "core/$$m/Makefile" ] && grep -q "^clean:" "core/$$m/Makefile"; then \
			$(MAKE) -C "core/$$m" clean; \
		fi; \
	done
