.PHONY: build test lint install clean

build:
	go build -o bin/optima-pms-pp-cli ./cmd/optima-pms-pp-cli

test:
	go test ./...

lint:
	golangci-lint run

install:
	go install ./cmd/optima-pms-pp-cli

clean:
	rm -rf bin/

build-mcp:
	go build -o bin/optima-pms-pp-mcp ./cmd/optima-pms-pp-mcp

install-mcp:
	go install ./cmd/optima-pms-pp-mcp

build-all: build build-mcp
