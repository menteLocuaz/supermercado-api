.PHONY: run build test tidy

run:
	go run ./cmd/api

build:
	go build -o bin/api ./cmd/api

test:
	go test -v ./...

tidy:
	go mod tidy
