"""
    algorithms.jl

Implementation of various π calculation algorithms.

This module provides implementations of:
- Monte Carlo method
- Leibniz series
- Machin formula
- Nilakantha series
"""

"""
    calculate_pi(algo::MonteCarlo, n_samples::Int; config::AlgorithmConfig=AlgorithmConfig()) -> Tuple{Float64, Dict}

Calculate π using the Monte Carlo method.

The method works by:
1. Generating n random points in the unit square [0,1]×[0,1]
2. Counting how many fall inside the unit circle (x² + y² ≤ 1)
3. The ratio (points inside / total points) × 4 approximates π

# Arguments
- `algo::MonteCarlo`: Monte Carlo algorithm instance
- `n_samples::Int`: Number of random samples to generate
- `config::AlgorithmConfig`: Configuration options

# Returns
- `pi_estimate::Float64`: Estimated value of π
- `metadata::Dict`: Dictionary containing calculation details

# Examples
```julia
pi_val, meta = calculate_pi(MonteCarlo(), 1_000_000)
println("Estimated π = ", pi_val)
println("Error = ", meta["error"])
```

# Notes
- Accuracy improves as O(1/√n)
- Setting config.random_seed ensures reproducibility
"""
function calculate_pi(algo::MonteCarlo, n_samples::Int; config::AlgorithmConfig=AlgorithmConfig())
    # Validate input
    n_samples > 0 || throw(ArgumentError("n_samples must be positive"))
    
    # Set random seed if specified
    if !isnothing(config.random_seed)
        Random.seed!(config.random_seed)
    end
    
    # Initialize counter for points inside circle
    inside_circle = 0
    
    # Process in chunks for better performance and progress reporting
    n_chunks = ceil(Int, n_samples / config.chunk_size)
    
    start_time = time()
    
    for chunk in 1:n_chunks
        chunk_start = (chunk - 1) * config.chunk_size + 1
        chunk_end = min(chunk * config.chunk_size, n_samples)
        chunk_size = chunk_end - chunk_start + 1
        
        # Generate random points and count those inside circle
        for _ in 1:chunk_size
            x, y = rand(), rand()
            if x^2 + y^2 <= 1.0
                inside_circle += 1
            end
        end
        
        # Progress reporting
        if config.verbose && chunk % max(1, div(n_chunks, 10)) == 0
            progress = 100.0 * chunk / n_chunks
            @info "Monte Carlo progress: $(round(progress, digits=1))%"
        end
    end
    
    end_time = time()
    
    # Calculate π estimate
    pi_estimate = 4.0 * inside_circle / n_samples
    
    # Calculate statistical error estimate
    p = inside_circle / n_samples  # Probability estimate
    std_error = 4.0 * sqrt(p * (1 - p) / n_samples)
    
    # Prepare metadata
    metadata = Dict(
        "algorithm" => "Monte Carlo",
        "n_samples" => n_samples,
        "inside_circle" => inside_circle,
        "pi_estimate" => pi_estimate,
        "error" => abs(pi_estimate - π),
        "std_error_estimate" => std_error,
        "computation_time" => end_time - start_time,
        "random_seed" => config.random_seed,
        "samples_per_second" => n_samples / (end_time - start_time)
    )
    
    return pi_estimate, metadata
end

"""
    calculate_pi(algo::Leibniz, n_terms::Int; config::AlgorithmConfig=AlgorithmConfig()) -> Tuple{Float64, Dict}

Calculate π using the Leibniz series.

The series is: π/4 = 1 - 1/3 + 1/5 - 1/7 + 1/9 - ...
Or equivalently: π = 4 × Σ ((-1)^n / (2n+1)) for n = 0, 1, 2, ...

# Arguments
- `algo::Leibniz`: Leibniz algorithm instance
- `n_terms::Int`: Number of terms to sum
- `config::AlgorithmConfig`: Configuration options

# Returns
- `pi_estimate::Float64`: Estimated value of π
- `metadata::Dict`: Dictionary containing calculation details

# Examples
```julia
pi_val, meta = calculate_pi(Leibniz(), 100000)
println("Estimated π = ", pi_val)
```

# Notes
- Converges slowly: error ~ 1/n
- Alternating series with decreasing terms
"""
function calculate_pi(algo::Leibniz, n_terms::Int; config::AlgorithmConfig=AlgorithmConfig())
    n_terms > 0 || throw(ArgumentError("n_terms must be positive"))
    
    start_time = time()
    
    # Use Kahan summation for better numerical accuracy
    sum_val = 0.0
    compensation = 0.0
    
    n_chunks = ceil(Int, n_terms / config.chunk_size)
    
    for chunk in 1:n_chunks
        chunk_start = (chunk - 1) * config.chunk_size
        chunk_end = min(chunk * config.chunk_size, n_terms) - 1
        
        for n in chunk_start:chunk_end
            term = (-1.0)^n / (2n + 1)
            
            # Kahan summation
            y = term - compensation
            t = sum_val + y
            compensation = (t - sum_val) - y
            sum_val = t
        end
        
        if config.verbose && chunk % max(1, div(n_chunks, 10)) == 0
            progress = 100.0 * chunk / n_chunks
            @info "Leibniz progress: $(round(progress, digits=1))%"
        end
    end
    
    pi_estimate = 4.0 * sum_val
    end_time = time()
    
    # Estimate error (alternating series error bound)
    error_estimate = 4.0 / (2 * n_terms + 1)
    
    metadata = Dict(
        "algorithm" => "Leibniz Series",
        "n_terms" => n_terms,
        "pi_estimate" => pi_estimate,
        "error" => abs(pi_estimate - π),
        "error_estimate" => error_estimate,
        "computation_time" => end_time - start_time,
        "terms_per_second" => n_terms / (end_time - start_time)
    )
    
    return pi_estimate, metadata
end

"""
    calculate_pi(algo::Machin, n_iterations::Int; config::AlgorithmConfig=AlgorithmConfig()) -> Tuple{BigFloat, Dict}

Calculate π using the Machin formula.

The formula is: π/4 = 4×arctan(1/5) - arctan(1/239)

arctan(x) is computed using the Taylor series:
arctan(x) = x - x³/3 + x⁵/5 - x⁷/7 + ...

# Arguments
- `algo::Machin`: Machin algorithm instance
- `n_iterations::Int`: Number of iterations for arctan computation
- `config::AlgorithmConfig`: Configuration options

# Returns
- `pi_estimate::BigFloat`: High-precision estimate of π
- `metadata::Dict`: Dictionary containing calculation details

# Examples
```julia
pi_val, meta = calculate_pi(Machin(), 100)
println("Estimated π = ", pi_val)
```

# Notes
- Very fast convergence: each iteration adds ~1.4 decimal digits
- Uses BigFloat for high precision
- Best for high-precision calculations
"""
function calculate_pi(algo::Machin, n_iterations::Int; config::AlgorithmConfig=AlgorithmConfig())
    n_iterations > 0 || throw(ArgumentError("n_iterations must be positive"))
    
    # Set precision for BigFloat
    old_precision = precision(BigFloat)
    setprecision(BigFloat, config.precision)
    
    try
        start_time = time()
        
        # Calculate arctan(1/5) and arctan(1/239) using Taylor series
        arctan_1_5 = _arctan_series(BigFloat(1) / BigFloat(5), n_iterations)
        arctan_1_239 = _arctan_series(BigFloat(1) / BigFloat(239), n_iterations)
        
        # Machin formula: π/4 = 4*arctan(1/5) - arctan(1/239)
        pi_estimate = 4 * (4 * arctan_1_5 - arctan_1_239)
        
        end_time = time()
        
        # Convert to Float64 for error calculation
        pi_float = Float64(pi_estimate)
        
        # Error estimate based on next term
        error_estimate = Float64(16 * (BigFloat(1) / BigFloat(5))^(2*n_iterations+1) / (2*n_iterations+1))
        
        metadata = Dict(
            "algorithm" => "Machin Formula",
            "n_iterations" => n_iterations,
            "precision_bits" => config.precision,
            "pi_estimate" => pi_estimate,
            "pi_estimate_float" => pi_float,
            "error" => abs(pi_float - π),
            "error_estimate" => error_estimate,
            "computation_time" => end_time - start_time,
            "iterations_per_second" => n_iterations / (end_time - start_time)
        )
        
        return pi_estimate, metadata
    finally
        # Restore original precision
        setprecision(BigFloat, old_precision)
    end
end

"""
    _arctan_series(x::BigFloat, n_terms::Int) -> BigFloat

Compute arctan(x) using Taylor series expansion.

arctan(x) = x - x³/3 + x⁵/5 - x⁷/7 + ...

This is an internal helper function for the Machin formula.
"""
function _arctan_series(x::BigFloat, n_terms::Int)
    result = BigFloat(0)
    x_squared = x * x
    x_power = x  # x^(2n+1) for n=0
    
    for n in 0:n_terms-1
        term = x_power / (2n + 1)
        
        if iseven(n)
            result += term
        else
            result -= term
        end
        
        x_power *= x_squared
    end
    
    return result
end

"""
    calculate_pi(algo::Nilakantha, n_terms::Int; config::AlgorithmConfig=AlgorithmConfig()) -> Tuple{Float64, Dict}

Calculate π using the Nilakantha series.

The series is: π = 3 + 4/(2×3×4) - 4/(4×5×6) + 4/(6×7×8) - ...
Or: π = 3 + Σ ((-1)^(n+1) × 4) / (2n × (2n+1) × (2n+2)) for n = 1, 2, 3, ...

# Arguments
- `algo::Nilakantha`: Nilakantha algorithm instance
- `n_terms::Int`: Number of terms to sum
- `config::AlgorithmConfig`: Configuration options

# Returns
- `pi_estimate::Float64`: Estimated value of π
- `metadata::Dict`: Dictionary containing calculation details

# Examples
```julia
pi_val, meta = calculate_pi(Nilakantha(), 10000)
println("Estimated π = ", pi_val)
```

# Notes
- Converges faster than Leibniz: error ~ 1/n³
- Starts with 3, so even few terms give reasonable estimate
"""
function calculate_pi(algo::Nilakantha, n_terms::Int; config::AlgorithmConfig=AlgorithmConfig())
    n_terms > 0 || throw(ArgumentError("n_terms must be positive"))
    
    start_time = time()
    
    # Start with 3
    sum_val = 3.0
    
    n_chunks = ceil(Int, n_terms / config.chunk_size)
    
    for chunk in 1:n_chunks
        chunk_start = (chunk - 1) * config.chunk_size + 1
        chunk_end = min(chunk * config.chunk_size, n_terms)
        
        for n in chunk_start:chunk_end
            sign = iseven(n) ? -1.0 : 1.0
            denominator = (2n) * (2n + 1) * (2n + 2)
            term = sign * 4.0 / denominator
            sum_val += term
        end
        
        if config.verbose && chunk % max(1, div(n_chunks, 10)) == 0
            progress = 100.0 * chunk / n_chunks
            @info "Nilakantha progress: $(round(progress, digits=1))%"
        end
    end
    
    end_time = time()
    
    # Error estimate (next term magnitude)
    next_n = n_terms + 1
    error_estimate = 4.0 / ((2next_n) * (2next_n + 1) * (2next_n + 2))
    
    metadata = Dict(
        "algorithm" => "Nilakantha Series",
        "n_terms" => n_terms,
        "pi_estimate" => sum_val,
        "error" => abs(sum_val - π),
        "error_estimate" => error_estimate,
        "computation_time" => end_time - start_time,
        "terms_per_second" => n_terms / (end_time - start_time)
    )
    
    return sum_val, metadata
end

"""
    calculate_pi(algo::AlgorithmType, n::Int; config::AlgorithmConfig=AlgorithmConfig())

Generic interface for calculating π with any algorithm.

This function provides a unified interface to all π calculation algorithms.

# Arguments
- `algo::AlgorithmType`: Algorithm instance (MonteCarlo, Leibniz, Machin, or Nilakantha)
- `n::Int`: Number of samples/terms/iterations
- `config::AlgorithmConfig`: Configuration options

# Returns
- Estimated value of π and metadata dictionary

# Examples
```julia
# Using different algorithms
pi_mc, meta_mc = calculate_pi(MonteCarlo(), 1_000_000)
pi_leib, meta_leib = calculate_pi(Leibniz(), 100000)
pi_machin, meta_machin = calculate_pi(Machin(), 100)
pi_nilak, meta_nilak = calculate_pi(Nilakantha(), 10000)
```
"""
function calculate_pi end
