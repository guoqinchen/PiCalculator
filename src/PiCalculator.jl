"""
    PiCalculator

A Julia package for calculating π using various algorithms.

This package provides multiple algorithms for computing π:
- Monte Carlo method
- Leibniz series
- Machin-like formula

Each algorithm offers different trade-offs between accuracy and performance.

# Usage
```julia
using PiCalculator

# Calculate π using Monte Carlo with 1 million samples
result = calculate_pi(MonteCarlo(), 1_000_000)

# Calculate π using Leibniz series with 10000 terms
result = calculate_pi(Leibniz(), 10000)

# Calculate π using Machin formula with high precision
result = calculate_pi(Machin(), 1000)
```

# Exports
- `calculate_pi`: Main function to compute π
- `MonteCarlo`, `Leibniz`, `Machin`: Algorithm types
- `validate_result`: Function to validate π calculation accuracy
- `AlgorithmConfig`: Configuration for algorithm parameters
- `CalculationLogger`: Logging functionality for calculations
"""
module PiCalculator

using Dates
using Logging
using Printf

# Include submodules
include("config.jl")
include("logger.jl")
include("algorithms.jl")
include("validator.jl")
include("main.jl")

# Export public API
export calculate_pi,
       MonteCarlo, Leibniz, Machin, Nilakantha,
       AlgorithmConfig, CalculationLogger,
       validate_result, get_algorithm_info,
       list_algorithms, run_benchmark

end # module
