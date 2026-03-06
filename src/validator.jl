"""
    validator.jl

Result validation module for PiCalculator.

Provides functionality to validate the accuracy of π calculations
against known values and expected convergence properties.
"""

"""
    ValidationResult

Structure to hold validation results.

# Fields
- `is_valid::Bool`: Whether the result passed validation
- `absolute_error::Float64`: Absolute difference from reference π
- `relative_error::Float64`: Relative error compared to reference
- `decimal_places_correct::Int`: Number of correct decimal places
- `within_expected_error::Bool`: Whether error is within expected bounds
- `message::String`: Human-readable validation message
- `details::Dict`: Additional validation details

# Examples
```julia
result = validate_result(3.14159, "Monte Carlo", 1000000)
println("Valid: ", result.is_valid)
println("Error: ", result.absolute_error)
```
"""
struct ValidationResult
    is_valid::Bool
    absolute_error::Float64
    relative_error::Float64
    decimal_places_correct::Int
    within_expected_error::Bool
    message::String
    details::Dict{String, Any}
end

"""
    Base.show(io::IO, result::ValidationResult)

Pretty printing for ValidationResult.
"""
function Base.show(io::IO, result::ValidationResult)
    status = result.is_valid ? "✓ VALID" : "✗ INVALID"
    println(io, "ValidationResult($status)")
    println(io, "  Absolute Error: $(@sprintf("%.2e", result.absolute_error))")
    println(io, "  Relative Error: $(@sprintf("%.2e", result.relative_error))")
    println(io, "  Correct Decimal Places: $(result.decimal_places_correct)")
    println(io, "  Within Expected Error: $(result.within_expected_error)")
    println(io, "  Message: $(result.message)")
end

"""
    validate_result(pi_estimate::Real, algorithm::String, n::Int; 
                   tolerance_factor::Float64=10.0) -> ValidationResult

Validate a π calculation result.

Compares the estimated value against the known value of π and checks
if the error is within expected bounds for the given algorithm and parameters.

# Arguments
- `pi_estimate::Real`: The estimated value of π
- `algorithm::String`: Name of the algorithm used
- `n::Int`: Number of samples/terms/iterations used
- `tolerance_factor::Float64`: Multiplier for expected error bounds (default: 10.0)

# Returns
`ValidationResult` containing validation details.

# Examples
```julia
# Validate a Monte Carlo result
result = validate_result(3.141592, "Monte Carlo", 1000000)

# Validate with custom tolerance
result = validate_result(3.14159, "Leibniz", 10000, tolerance_factor=5.0)
```
"""
function validate_result(pi_estimate::Real, algorithm::String, n::Int; 
                        tolerance_factor::Float64=10.0)
    
    # Calculate errors
    absolute_error = abs(Float64(pi_estimate) - π)
    relative_error = absolute_error / π
    
    # Count correct decimal places
    decimal_places_correct = _count_correct_decimal_places(Float64(pi_estimate))
    
    # Calculate expected error for the algorithm
    expected_error = _expected_error(algorithm, n)
    
    # Check if within expected bounds
    within_expected = absolute_error <= tolerance_factor * expected_error
    
    # Determine if valid
    is_valid = within_expected && !isnan(absolute_error) && !isinf(absolute_error)
    
    # Generate message
    message = if is_valid
        "Result is within expected error bounds for $algorithm with n=$n"
    else
        "Result deviates from expected error bounds for $algorithm with n=$n"
    end
    
    details = Dict{String, Any}(
        "algorithm" => algorithm,
        "n" => n,
        "pi_estimate" => pi_estimate,
        "reference_pi" => π,
        "expected_error" => expected_error,
        "tolerance_factor" => tolerance_factor,
        "max_acceptable_error" => tolerance_factor * expected_error
    )
    
    return ValidationResult(
        is_valid,
        absolute_error,
        relative_error,
        decimal_places_correct,
        within_expected,
        message,
        details
    )
end

"""
    validate_result(metadata::Dict; tolerance_factor::Float64=10.0) -> ValidationResult

Validate a π calculation from metadata dictionary.

# Arguments
- `metadata::Dict`: Metadata dictionary from calculate_pi function
- `tolerance_factor::Float64`: Multiplier for expected error bounds

# Returns
`ValidationResult` containing validation details.

# Examples
```julia
pi_val, meta = calculate_pi(MonteCarlo(), 1000000)
validation = validate_result(meta)
```
"""
function validate_result(metadata::Dict; tolerance_factor::Float64=10.0)
    pi_estimate = metadata["pi_estimate"]
    algorithm = metadata["algorithm"]
    
    # Extract n from metadata
    n = if haskey(metadata, "n_samples")
        metadata["n_samples"]
    elseif haskey(metadata, "n_terms")
        metadata["n_terms"]
    elseif haskey(metadata, "n_iterations")
        metadata["n_iterations"]
    else
        0
    end
    
    return validate_result(pi_estimate, algorithm, n; tolerance_factor=tolerance_factor)
end

"""
    _count_correct_decimal_places(pi_estimate::Float64) -> Int

Count the number of correct decimal places in the estimate.

# Examples
```julia
_count_correct_decimal_places(3.14)        # Returns 2
_count_correct_decimal_places(3.14159)     # Returns 5
_count_correct_decimal_places(3.14159265)  # Returns 8
```
"""
function _count_correct_decimal_places(pi_estimate::Float64)
    reference_str = string(BigFloat(π))
    estimate_str = @sprintf("%.15f", pi_estimate)
    
    count = 0
    for i in 1:min(length(reference_str), length(estimate_str))
        if reference_str[i] == estimate_str[i]
            # Only count digits after decimal point
            if reference_str[i] == '.'
                continue
            elseif count > 0 || i > 2  # Skip "3." prefix
                count += 1
            end
        else
            break
        end
    end
    
    return count
end

"""
    _expected_error(algorithm::String, n::Int) -> Float64

Calculate the expected error for a given algorithm and parameter n.

# Arguments
- `algorithm::String`: Name of the algorithm
- `n::Int`: Number of samples/terms/iterations

# Returns
Expected error bound as Float64.

# Notes
- Monte Carlo: Error ~ 1/√n
- Leibniz: Error ~ 1/n
- Machin: Error ~ (1/25)^n
- Nilakantha: Error ~ 1/n³
"""
function _expected_error(algorithm::String, n::Int)
    n <= 0 && return Inf
    
    if occursin("Monte Carlo", algorithm)
        # Statistical error: ~ 1/√n
        return 1.0 / sqrt(n)
    elseif occursin("Leibniz", algorithm)
        # Alternating series error bound: next term
        return 4.0 / (2n + 1)
    elseif occursin("Machin", algorithm)
        # Geometric convergence: (1/25)^n * constant
        return (1/25.0)^n * 16.0
    elseif occursin("Nilakantha", algorithm)
        # Error ~ 1/n³
        return 4.0 / (2n * (2n + 1) * (2n + 2))
    else
        # Unknown algorithm, conservative estimate
        return 1.0 / n
    end
end

"""
    compare_algorithms(results::Vector{Dict}) -> DataFrame

Compare results from multiple algorithms.

# Arguments
- `results::Vector{Dict}`: Vector of metadata dictionaries from different calculations

# Returns
DataFrame with comparison of all results (requires DataFrames package).

# Examples
```julia
results = [
    calculate_pi(MonteCarlo(), 1000000)[2],
    calculate_pi(Leibniz(), 100000)[2],
    calculate_pi(Machin(), 50)[2]
]
comparison = compare_algorithms(results)
```
"""
function compare_algorithms(results::Vector{Dict})
    println("Algorithm Comparison")
    println("=" ^ 80)
    println()
    
    # Header
    @printf("%-20s %15s %15s %15s %15s\n", 
            "Algorithm", "Estimate", "Error", "Time (s)", "Rate")
    println("-" ^ 80)
    
    # Sort by error
    sorted_results = sort(results, by=r -> r["error"])
    
    for result in sorted_results
        algo = result["algorithm"]
        estimate = result["pi_estimate"]
        
        # Handle BigFloat
        if estimate isa BigFloat
            estimate = Float64(estimate)
        end
        
        error_val = result["error"]
        time_val = result["computation_time"]
        
        # Calculate rate
        rate = if haskey(result, "samples_per_second")
            "$(round(result["samples_per_second"]/1000, digits=1))k samp/s"
        elseif haskey(result, "terms_per_second")
            "$(round(result["terms_per_second"]/1000, digits=1))k term/s"
        elseif haskey(result, "iterations_per_second")
            "$(round(result["iterations_per_second"], digits=1)) iter/s"
        else
            "N/A"
        end
        
        @printf("%-20s %15.10f %15.2e %15.4f %15s\n",
                algo, estimate, error_val, time_val, rate)
    end
    
    println("-" ^ 80)
    println("Reference π = ", π)
    println()
    
    # Find best algorithm
    best = sorted_results[1]
    println("Most accurate: $(best["algorithm"]) with error = $(@sprintf("%.2e", best["error"]))")
    
    # Find fastest
    fastest = sort(results, by=r -> r["computation_time"])[1]
    println("Fastest: $(fastest["algorithm"]) with time = $(@sprintf("%.4f", fastest["computation_time"]))s")
end

"""
    convergence_test(algo::AlgorithmType, n_values::Vector{Int}; 
                    config::AlgorithmConfig=AlgorithmConfig()) -> Vector{Dict}

Test convergence of an algorithm with different parameter values.

# Arguments
- `algo::AlgorithmType`: Algorithm to test
- `n_values::Vector{Int}`: Vector of n values to test
- `config::AlgorithmConfig`: Configuration options

# Returns
Vector of metadata dictionaries for each test.

# Examples
```julia
# Test Monte Carlo convergence
n_values = [1000, 10000, 100000, 1000000]
results = convergence_test(MonteCarlo(), n_values)

# Test Machin convergence
results = convergence_test(Machin(), [10, 20, 30, 40, 50])
```
"""
function convergence_test(algo::AlgorithmType, n_values::Vector{Int}; 
                         config::AlgorithmConfig=AlgorithmConfig())
    
    results = Dict[]
    
    println("Convergence Test: $(get_algorithm_name(algo))")
    println("=" ^ 60)
    println()
    
    for n in n_values
        println("Testing with n = $n...")
        pi_val, meta = calculate_pi(algo, n; config=config)
        push!(results, meta)
        
        validation = validate_result(meta)
        println("  Result: $(@sprintf("%.10f", Float64(pi_val)))")
        println("  Error:  $(@sprintf("%.2e", meta["error"]))")
        println("  Valid:  $(validation.is_valid)")
        println()
    end
    
    # Show convergence analysis
    println("Convergence Analysis:")
    println("-" ^ 60)
    
    errors = [r["error"] for r in results]
    times = [r["computation_time"] for r in results]
    
    for i in 2:length(results)
        error_ratio = errors[i-1] / errors[i]
        time_ratio = times[i] / times[i-1]
        n_ratio = n_values[i] / n_values[i-1]
        
        println("n = $(n_values[i-1]) → $(n_values[i]) (×$n_ratio):")
        println("  Error reduction: $(@sprintf("%.2f", error_ratio))×")
        println("  Time increase:   $(@sprintf("%.2f", time_ratio))×")
    end
    
    return results
end

"""
    statistical_test(n_runs::Int, algo::AlgorithmType, n::Int; 
                    config::AlgorithmConfig=AlgorithmConfig()) -> Dict

Perform statistical analysis of multiple runs (for stochastic algorithms).

# Arguments
- `n_runs::Int`: Number of runs to perform
- `algo::AlgorithmType`: Algorithm to test
- `n::Int`: Number of samples/terms/iterations
- `config::AlgorithmConfig`: Configuration options

# Returns
Dictionary with statistical analysis results.

# Examples
```julia
# Test Monte Carlo stability
stats = statistical_test(10, MonteCarlo(), 100000)
println("Mean: ", stats["mean"])
println("Std:  ", stats["std"])
```
"""
function statistical_test(n_runs::Int, algo::AlgorithmType, n::Int; 
                         config::AlgorithmConfig=AlgorithmConfig())
    
    println("Statistical Test: $(get_algorithm_name(algo))")
    println("Running $n_runs times with n=$n...")
    println()
    
    estimates = Float64[]
    errors = Float64[]
    times = Float64[]
    
    for i in 1:n_runs
        pi_val, meta = calculate_pi(algo, n; config=config)
        push!(estimates, Float64(pi_val))
        push!(errors, meta["error"])
        push!(times, meta["computation_time"])
        
        if i % max(1, div(n_runs, 5)) == 0
            println("  Completed run $i/$n_runs")
        end
    end
    
    # Calculate statistics
    mean_est = mean(estimates)
    std_est = std(estimates)
    mean_error = mean(errors)
    mean_time = mean(times)
    
    println()
    println("Results:")
    println("-" ^ 40)
    println("Mean estimate:     $(@sprintf("%.10f", mean_est))")
    println("Std deviation:     $(@sprintf("%.2e", std_est))")
    println("Mean error:        $(@sprintf("%.2e", mean_error))")
    println("Mean time:         $(@sprintf("%.4f", mean_time))s")
    println("Bias:              $(@sprintf("%.2e", mean_est - π))")
    
    return Dict(
        "estimates" => estimates,
        "mean" => mean_est,
        "std" => std_est,
        "min" => minimum(estimates),
        "max" => maximum(estimates),
        "mean_error" => mean_error,
        "mean_time" => mean_time,
        "bias" => mean_est - π
    )
end

# Import required functions
using Statistics: mean, std
using Printf
