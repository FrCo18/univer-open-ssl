.PHONY: build shell run clean

build:
	docker compose build

shell:
	docker compose run --rm openssl-lab bash

run:
	docker compose run --rm openssl-lab bash bin/run-all.sh

clean:
	find . -type d -name '_out' -prune -exec rm -rf {} +
