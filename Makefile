all: up

up:
	mkdir -p /home/idahhan/data/mariadb
	mkdir -p /home/idahhan/data/wordpress
	docker compose -f srcs/docker-compose.yml up -d --build

down:
	docker compose -f srcs/docker-compose.yml down

fclean:
	docker compose -f srcs/docker-compose.yml down
	docker system prune -af
	sudo rm -rf /home/idahhan/data

re: fclean all