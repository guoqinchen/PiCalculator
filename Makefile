# PiCalculator.jl Makefile

.PHONY: all test benchmark demo examples interactive help install clean

JULIA := julia
PROJECT := --project=.

all: help

help:
	@echo "PiCalculator.jl - Available targets:"
	@echo ""
	@echo "  make install    - Install dependencies"
	@echo "  make test       - Run test suite"
	@echo "  make benchmark  - Run performance benchmarks"
	@echo "  make demo       - Run demonstration"
	@echo "  make examples   - Run usage examples"
	@echo "  make interactive - Start interactive mode"
	@echo "  make clean      - Clean generated files"
	@echo ""

install:
	$(JULIA) $(PROJECT) -e "using Pkg; Pkg.instantiate()"

test:
	$(JULIA) $(PROJECT) -e "using Pkg; Pkg.test()"

benchmark:
	$(JULIA) $(PROJECT) benchmark/benchmark.jl

demo:
	$(JULIA) $(PROJECT) -e "using PiCalculator; demo()"

examples:
	$(JULIA) $(PROJECT) examples/example_usage.jl

interactive:
	$(JULIA) $(PROJECT) -e "using PiCalculator; interactive_menu()"

clean:
	find . -name "*.log" -delete
	find . -name "*.txt" -path "./benchmark/*" -delete
	find . -name "*.cov" -delete
	find . -name "*.mem" -delete
	@echo "Cleaned generated files"
