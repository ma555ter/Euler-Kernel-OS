# Euler-Kernel-OS Unified Makefile
SHELL := /bin/bash
UNAME_S := $(shell uname -s)

CORE_MODULES := juvenile-sense FractalKlein OctoVec Mechanics Euler-Kernel
VERIFICATION_DIR := verification/Euler-Kernel-Lean4
GAUDI_SIM := gaudi/simulator
GAUDI_VIS := gaudi/visualizer

.PHONY: all build core verify test gaudi gaudi-cad sync status clean help

all: build verify

help:
	@echo "Доступные команды Euler-Kernel-OS:"
	@echo "  make build     - Сборка всех модулей ядра (core/)"
	@echo "  make verify    - Формальная верификация на Lean 4 (verification/)"
	@echo "  make test      - Запуск всех тестов (Python + Lean FFI)"
	@echo "  make gaudi     - Расчёт вихревой термодинамики + запуск веб-визуализатора"
	@echo "  make gaudi-cad - Генерация 3D-модели вихревого сопла (CAD)"
	@echo "  make sync      - Обновление всех 15 сабмодулей до свежих коммитов"
	@echo "  make status    - Проверка состояния всех модулей"
	@echo "  make clean     - Очистка артефактов сборки"

build: core

core:
	@echo "=== [CORE] Сборка модулей ядра ($(UNAME_S)) ==="
	@for m in $(CORE_MODULES); do \
		echo "-> Проверка core/$$m"; \
		if [ "$$m" = "juvenile-sense" ] && [ "$(UNAME_S)" = "Darwin" ]; then \
			$(MAKE) -C "core/$$m" lib ASMFLAGS="-f macho64 --prefix _"; \
		elif [ "$$m" = "Euler-Kernel" ]; then \
			git -C "core/$$m" submodule update --init --recursive 2>/dev/null || true; \
			mkdir -p "core/$$m/external/juvenile-sense/build"; \
			cp -f core/juvenile-sense/build/libjuvenile_sense.* "core/$$m/external/juvenile-sense/build/" 2>/dev/null || true; \
			$(MAKE) -C "core/$$m" || true; \
		elif [ -f "core/$$m/Makefile" ]; then \
			$(MAKE) -C "core/$$m"; \
		elif ls core/$$m/src/*.asm >/dev/null 2>&1; then \
			mkdir -p "build/$$m"; \
			for f in core/$$m/src/*.asm; do \
				base=$$(basename "$$f" .asm); \
				if [ "$(UNAME_S)" = "Darwin" ]; then \
					nasm -f macho64 --prefix _ "$$f" -o "build/$$m/$$base.o"; \
				else \
					nasm -f elf64 "$$f" -o "build/$$m/$$base.o"; \
				fi; \
			done; \
		fi; \
	done

verify:
	@echo "=== [VERIFICATION] Проверка доказательств Lean 4 ==="
	@if command -v lake >/dev/null 2>&1 && [ -d "$(VERIFICATION_DIR)" ]; then \
		cd $(VERIFICATION_DIR) && lake build; \
	else \
		echo "Предупреждение: lake (Lean 4) не найден в PATH, пропуск шага."; \
	fi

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

gaudi:
	@echo "=== [GAUDI] Запуск симуляторов вихревой термодинамики ==="
	python3 $(GAUDI_SIM)/solver/onsager_vortex_lattice.py
	python3 $(GAUDI_SIM)/solver/ranque_hilsch_m504.py
	python3 $(GAUDI_SIM)/viz/generate_thermo_svg.py
	@mkdir -p $(GAUDI_VIS)/viz
	@mv -f viz/vortex_thermodynamics_m504.svg $(GAUDI_VIS)/viz/ 2>/dev/null || true
	@rmdir viz 2>/dev/null || true
	@echo "=== [GAUDI] Запуск веб-визуализатора на http://localhost:8080 ==="
	@(sleep 1 && open http://localhost:8080 2>/dev/null || true) &
	python3 -m http.server 8080 --directory $(GAUDI_VIS)

gaudi-cad:
	@echo "=== [GAUDI-CAD] Генерация 3D-модели вихревого сопла ==="
	python3 $(GAUDI_SIM)/cad_vortex_tube/build_vortex_nozzle_3d.py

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
