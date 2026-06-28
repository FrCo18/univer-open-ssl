.PHONY: build shell run clean reset permissions

build:
	docker compose build

shell:
	docker compose run --rm openssl-lab bash

run:
	docker compose run --rm openssl-lab bash run_all.sh

clean:
	find . -type d -name output -prune -exec rm -rf {} +
	rm -rf shared/keys/* shared/cert/* task_05_transfer_and_verify/sender_a task_05_transfer_and_verify/receiver_b task_05_transfer_and_verify/transfer_package

reset: clean
	docker compose down --remove-orphans

permissions:
	chmod +x run_all.sh scripts/*.sh task_*/run.sh
