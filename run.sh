#!/bin/bash

# PiCalculator.jl - Run Script
# Usage: ./run.sh [command]

set -e

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$PROJECT_DIR"

echo "PiCalculator.jl - Julia π Calculation Package"
echo "=============================================="
echo ""

# Check if Julia is available
if ! command -v julia &> /dev/null; then
    echo "Error: Julia is not installed or not in PATH"
    echo "Please install Julia from https://julialang.org/downloads/"
    exit 1
fi

echo "Julia version: $(julia --version)"
echo ""

# Parse command
case "${1:-demo}" in
    demo)
        echo "Running demo..."
        julia --project=. -e "using PiCalculator; demo()"
        ;;
    test)
        echo "Running tests..."
        julia --project=. -e "using Pkg; Pkg.test()"
        ;;
    benchmark)
        echo "Running benchmark..."
        julia --project=. benchmark/benchmark.jl
        ;;
    examples)
        echo "Running examples..."
        julia --project=. examples/example_usage.jl
        ;;
    interactive)
        echo "Starting interactive mode..."
        julia --project=. -e "using PiCalculator; interactive_menu()"
        ;;
    help)
        echo "Available commands:"
        echo "  demo        - Run demonstration (default)"
        echo "  test        - Run test suite"
        echo "  benchmark   - Run performance benchmarks"
        echo "  examples    - Run usage examples"
        echo "  interactive - Start interactive menu"
        echo "  help        - Show this help message"
        echo ""
        echo "Examples:"
        echo "  ./run.sh demo"
        echo "  ./run.sh test"
        echo "  ./run.sh benchmark"
        ;;
    *)
        echo "Unknown command: $1"
        echo "Run './run.sh help' for usage information"
        exit 1
        ;;
esac
