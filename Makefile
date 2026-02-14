.PHONY: help up down logs rebuild clean

help:
	@echo "BDNS Deploy - Comandos disponibles:"
	@echo ""
	@echo "  make up              - Levantar servicios con Docker"
	@echo "  make down            - Detener servicios Docker"
	@echo "  make logs            - Ver logs de Docker"
	@echo "  make rebuild         - Reconstruir e iniciar servicios"
	@echo "  make dev             - Levantar en modo development"
	@echo "  make prod            - Levantar en modo production"
	@echo "  make ps              - Ver estado de los contenedores"
	@echo "  make clean           - Limpiar volumenes y contenedores"
	@echo ""

up:
	docker compose up -d

down:
	docker compose down

logs:
	docker compose logs -f

rebuild:
	docker compose up --build -d

dev:
	./scripts/run.sh development

prod:
	./scripts/run.sh production

ps:
	docker compose ps

clean:
	docker compose down -v --remove-orphans
