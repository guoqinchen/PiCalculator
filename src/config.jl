"""
    config.jl

Configuration module for PiCalculator.
Provides settings and parameters for different algorithms.
"""

"""
    AlgorithmConfig

Configuration structure for π calculation algorithms.

# Fields
- `precision::Int`: Number of decimal places for BigFloat precision (default: 256)
- `max_iterations::Int`: Maximum number of iterations/terms/samples (default: 1_000_000)
- `convergence_threshold::Float64`: Convergence threshold for iterative methods (default: 1e-15)
- `random_seed::Union{Int, Nothing}`: Random seed for reproducible Monte Carlo (default: nothing)
- `verbose::Bool`: Whether to print progress information (default: true)
- `chunk_size::Int`: Chunk size for batch processing (default: 10000)

# Examples
```julia
# Default configuration
config = AlgorithmConfig()

# High precision configuration
config = AlgorithmConfig(precision=1024, max_iterations=10_000_000)

# Reproducible Monte Carlo
config = AlgorithmConfig(random_seed=42, verbose=true)
```
"""
struct AlgorithmConfig
    precision::Int
    max_iterations::Int
    convergence_threshold::Float64
    random_seed::Union{Int, Nothing}
    verbose::Bool
    chunk_size::Int
    
    function AlgorithmConfig(;
        precision::Int = 256,
        max_iterations::Int = 1_000_000,
        convergence_threshold::Float64 = 1e-15,
        random_seed::Union{Int, Nothing} = nothing,
        verbose::Bool = true,
        chunk_size::Int = 10000
    )
        # Validate parameters
        precision > 0 || throw(ArgumentError("precision must be positive"))
        max_iterations > 0 || throw(ArgumentError("max_iterations must be positive"))
        convergence_threshold > 0 || throw(ArgumentError("convergence_threshold must be positive"))
        chunk_size > 0 || throw(ArgumentError("chunk_size must be positive"))
        
        new(precision, max_iterations, convergence_threshold, random_seed, verbose, chunk_size)
    end
end

"""
    Base.show(io::IO, config::AlgorithmConfig)

Pretty printing for AlgorithmConfig.
"""
function Base.show(io::IO, config::AlgorithmConfig)
    println(io, "AlgorithmConfig(")
    println(io, "  precision = $(config.precision)")
    println(io, "  max_iterations = $(config.max_iterations)")
    println(io, "  convergence_threshold = $(config.convergence_threshold)")
    println(io, "  random_seed = $(config.random_seed)")
    println(io, "  verbose = $(config.verbose)")
    println(io, "  chunk_size = $(config.chunk_size)")
    print(io, ")")
end

"""
    AlgorithmType

Abstract type for all π calculation algorithms.
"""
abstract type AlgorithmType end

"""
    MonteCarlo <: AlgorithmType

Monte Carlo method for π calculation.

Uses random sampling to estimate π by generating random points in a unit square
and counting the fraction that falls within the unit circle.

# Examples
```julia
# Create Monte Carlo algorithm instance
algo = MonteCarlo()

# Calculate π with 1 million samples
result = calculate_pi(algo, 1_000_000)
```
"""
struct MonteCarlo <: AlgorithmType end

"""
    Leibniz <: AlgorithmType

Leibniz series method for π calculation.

Uses the alternating series: π/4 = 1 - 1/3 + 1/5 - 1/7 + ...
Converges slowly but is simple and well-understood.

# Examples
```julia
# Create Leibniz algorithm instance
algo = Leibniz()

# Calculate π with 10000 terms
result = calculate_pi(algo, 10000)
```
"""
struct Leibniz <: AlgorithmType end

"""
    Machin <: AlgorithmType

Machin-like formula for π calculation.

Uses the formula: π/4 = 4*arctan(1/5) - arctan(1/239)
Converges much faster than Leibniz series.

# Examples
```julia
# Create Machin algorithm instance
algo = Machin()

# Calculate π with 1000 iterations (high precision)
result = calculate_pi(algo, 1000)
```
"""
struct Machin <: AlgorithmType end

"""
    Nilakantha <: AlgorithmType

Nilakantha series method for π calculation.

Uses the series: π = 3 + 4/(2*3*4) - 4/(4*5*6) + 4/(6*7*8) - ...
Converges faster than Leibniz but slower than Machin.

# Examples
```julia
# Create Nilakantha algorithm instance
algo = Nilakantha()

# Calculate π with 10000 terms
result = calculate_pi(algo, 10000)
```
"""
struct Nilakantha <: AlgorithmType end

"""
    get_algorithm_name(algo::AlgorithmType) -> String

Returns the name of the algorithm.

# Examples
```julia
get_algorithm_name(MonteCarlo())  # Returns "MonteCarlo"
get_algorithm_name(Leibniz())     # Returns "Leibniz"
```
"""
get_algorithm_name(algo::MonteCarlo) = "Monte Carlo Method"
get_algorithm_name(algo::Leibniz) = "Leibniz Series"
get_algorithm_name(algo::Machin) = "Machin Formula"
get_algorithm_name(algo::Nilakantha) = "Nilakantha Series"

"""
    get_algorithm_description(algo::AlgorithmType) -> String

Returns a description of the algorithm.
"""
get_algorithm_description(algo::MonteCarlo) = """
Monte Carlo Method: Uses random sampling to estimate π.
- Generates random points in a unit square
- Counts fraction within unit circle
- Accuracy improves with more samples
- Probabilistic approach with statistical error
"""

get_algorithm_description(algo::Leibniz) = """
Leibniz Series: Uses the alternating series π/4 = Σ(-1)^n/(2n+1)
- Simple and elegant mathematical formula
- Converges slowly (O(1/n))
- Good for educational purposes
- Deterministic result
"""

get_algorithm_description(algo::Machin) = """
Machin Formula: Uses π/4 = 4*arctan(1/5) - arctan(1/239)
- Fast convergence rate
- Historically used for high-precision calculations
- Each term adds about 1.4 decimal digits
- Best for high precision requirements
"""

get_algorithm_description(algo::Nilakantha) = """
Nilakantha Series: Uses π = 3 + Σ(-1)^(n+1)*4/((2n)*(2n+1)*(2n+2))
- Faster convergence than Leibniz
- Simple iterative formula
- Good balance of speed and simplicity
"""

"""
    get_algorithm_info(algo::AlgorithmType) -> Dict{String, Any}

Returns comprehensive information about an algorithm.

# Returns
Dictionary containing:
- "name": Algorithm name
- "description": Algorithm description
- "convergence_rate": Convergence rate description
- "recommended_iterations": Recommended number of iterations
"""
function get_algorithm_info(algo::AlgorithmType)
    info = Dict{String, Any}()
    info["name"] = get_algorithm_name(algo)
    info["description"] = get_algorithm_description(algo)
    
    if algo isa MonteCarlo
        info["convergence_rate"] = "O(1/√n) - Statistical"
        info["recommended_iterations"] = 1_000_000
    elseif algo isa Leibniz
        info["convergence_rate"] = "O(1/n) - Slow"
        info["recommended_iterations"] = 1_000_000
    elseif algo isa Machin
        info["convergence_rate"] = "O((1/25)^n) - Very Fast"
        info["recommended_iterations"] = 100
    elseif algo isa Nilakantha
        info["convergence_rate"] = "O(1/n³) - Moderate"
        info["recommended_iterations"] = 10000
    end
    
    return info
end

"""
    list_algorithms() -> Vector{AlgorithmType}

Returns a list of all available algorithm types.

# Examples
```julia
algorithms = list_algorithms()
for algo in algorithms
    println(get_algorithm_name(algo))
end
```
"""
function list_algorithms()::Vector{AlgorithmType}
    return [MonteCarlo(), Leibniz(), Machin(), Nilakantha()]
end
