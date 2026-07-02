NAME = inception

all:
	docker compose -f srcs/docker-compose.yml up --build

up:
	docker compose -f srcs/docker-compose.yml up -d

down:
	docker compose -f srcs/docker-compose.yml down

build:
	docker compose -f srcs/docker-compose.yml build

clean:
	docker compose -f srcs/docker-compose.yml down -v

fclean: clean
	docker system prune -af

re: fclean all
