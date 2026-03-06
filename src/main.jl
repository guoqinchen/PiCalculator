"""
    main.jl

Main entry point and high-level interface for PiCalculator.

Provides user-friendly functions for running calculations, benchmarks,
and interactive sessions.
"""

using Random

"""
    run_calculation(algo::AlgorithmType, n::Int; 
                   config::AlgorithmConfig=AlgorithmConfig(),
                   logger::Union{CalculationLogger, Nothing}=nothing) -> Tuple

Run a π calculation with optional logging.

This is the main high-level function for performing calculations.
It handles logging, error handling, and result formatting.

# Arguments
- `algo::AlgorithmType`: Algorithm to use
- `n::Int`: Number of samples/terms/iterations
- `config::AlgorithmConfig`: Configuration options
- `logger::Union{CalculationLogger, Nothing}`: Optional logger

# Returns
Tuple of (pi_estimate, metadata, validation_result)

# Examples
```julia
# Simple calculation
result, meta, valid = run_calculation(MonteCarlo(), 1_000_000)

# With logging
logger = CalculationLogger()
result, meta, valid = run_calculation(Leibniz(), 100000, logger=logger)
```
"""
function run_calculation(algo::AlgorithmType, n::Int; 
                        config::AlgorithmConfig=AlgorithmConfig(),
                        logger::Union{CalculationLogger, Nothing}=nothing)
    
    algo_name = get_algorithm_name(algo)
    
    # Log start if logger provided
    if !isnothing(logger)
        log_calculation_start!(logger, algo_name, Dict(
            "n" => n,
            "precision" => config.precision,
            "random_seed" => config.random_seed
        ))
    end
    
    try
        # Perform calculation
        pi_estimate, metadata = calculate_pi(algo, n; config=config)
        
        # Validate result
        validation = validate_result(metadata)
        
        # Log completion if logger provided
        if !isnothing(logger)
            log_calculation_end!(logger, algo_name, pi_estimate, metadata)
        end
        
        return pi_estimate, metadata, validation
        
    catch e
        # Log error if logger provided
        if !isnothing(logger)
            log_error!(logger, algo_name, e)
        end
        rethrow(e)
    end
end

"""
    interactive_menu()

Run an interactive menu for π calculation.

Provides a user-friendly command-line interface for:
- Selecting algorithms
- Setting parameters
- Running calculations
- Viewing results

# Examples
```julia
interactive_menu()
```
"""
function interactive_menu()
    println("=" ^ 60)
    println("      π Calculator - Interactive Mode")
    println("=" ^ 60)
    println()
    
    # Algorithm selection
    algorithms = list_algorithms()
    
    println("Available algorithms:")
    for (i, algo) in enumerate(algorithms)
        println("  $i. $(get_algorithm_name(algo))")
    end
    println()
    
    print("Select algorithm (1-$(length(algorithms))): ")
    choice = parse(Int, readline())
    
    if choice < 1 || choice > length(algorithms)
        println("Invalid selection.")
        return
    end
    
    selected_algo = algorithms[choice]
    algo_name = get_algorithm_name(selected_algo)
    
    println()
    println("Selected: $algo_name")
    println(get_algorithm_description(selected_algo))
    println()
    
    # Get parameter
    default_n = get_algorithm_info(selected_algo)["recommended_iterations"]
    print("Enter number of iterations/samples (default: $default_n): ")
    input = readline()
    n = isempty(input) ? default_n : parse(Int, input)
    
    # Configure options
    println()
    print("Enable verbose output? (y/n, default: y): ")
    verbose_input = readline()
    verbose = isempty(verbose_input) || lowercase(verbose_input) == "y"
    
    print("Enable file logging? (y/n, default: n): ")
    log_input = readline()
    log_to_file = lowercase(log_input) == "y"
    
    # Create configuration
    config = AlgorithmConfig(verbose=verbose)
    logger = log_to_file ? CalculationLogger(log_to_file=true) : nothing
    
    # Run calculation
    println()
    println("Running calculation...")
    println("-" ^ 60)
    
    result, metadata, validation = run_calculation(
        selected_algo, n; 
        config=config,
        logger=logger
    )
    
    # Display results
    println()
    println("=" ^ 60)
    println("              RESULTS")
    println("=" ^ 60)
    println()
    println("Algorithm:        $algo_name")
    println("Parameter n:      $n")
    println()
    println("Estimated π:      $(metadata["pi_estimate"])")
    println("Reference π:      $π")
    println()
    println("Absolute Error:   $(@sprintf("%.2e", validation.absolute_error))")
    println("Relative Error:   $(@sprintf("%.2e", validation.relative_error))")
    println("Correct Decimals: $(validation.decimal_places_correct)")
    println()
    println("Computation Time: $(@sprintf("%.4f", metadata["computation_time"])) seconds")
    println()
    println("Validation:       $(validation.is_valid ? "✓ PASSED" : "✗ FAILED")")
    println("Message:          $(validation.message)")
    println()
    
    if log_to_file && !isnothing(logger)
        println("Log saved to: $(logger.log_file)")
    end
    
    return result, metadata, validation
end

"""
    run_benchmark(; algorithms::Vector{AlgorithmType}=list_algorithms(),
                  n_values::Dict{String, Int}=Dict())

Run comprehensive benchmarks on all algorithms.

# Arguments
- `algorithms::Vector{AlgorithmType}`: Algorithms to benchmark
- `n_values::Dict{String, Int}`: Custom n values for each algorithm

# Examples
```julia
# Default benchmark
run_benchmark()

# Custom benchmark
run_benchmark(
    algorithms=[MonteCarlo(), Machin()],
    n_values=Dict("Monte Carlo Method" => 1000000, "Machin Formula" => 100)
)
```
"""
function run_benchmark(; algorithms::Vector{AlgorithmType}=list_algorithms(),
                      n_values::Dict{String, Int}=Dict{String, Int}())
    
    println("=" ^ 80)
    println("                    π Calculator - Benchmark Suite")
    println("=" ^ 80)
    println()
    
    results = Dict[]
    
    for algo in algorithms
        algo_name = get_algorithm_name(algo)
        
        # Get n value
        n = if haskey(n_values, algo_name)
            n_values[algo_name]
        else
            get_algorithm_info(algo)["recommended_iterations"]
        end
        
        println("Benchmarking: $algo_name (n=$n)")
        println("-" ^ 80)
        
        # Run calculation with minimal output
        config = AlgorithmConfig(verbose=false)
        
        try
            pi_val, metadata = calculate_pi(algo, n; config=config)
            validation = validate_result(metadata)
            
            push!(results, metadata)
            
            # Display result
            estimate = metadata["pi_estimate"]
            if estimate isa BigFloat
                estimate = Float64(estimate)
            end
            
            println("  Result:    $(@sprintf("%.12f", estimate))")
            println("  Error:     $(@sprintf("%.2e", metadata["error"]))")
            println("  Time:      $(@sprintf("%.4f", metadata["computation_time"]))s")
            println("  Valid:     $(validation.is_valid ? "✓" : "✗")")
            println()
            
        catch e
            println("  ERROR: $e")
            println()
        end
    end
    
    # Summary comparison
    if !isempty(results)
        println()
        compare_algorithms(results)
    end
    
    return results
end

"""
    demo()

Run a demonstration of all algorithms with various parameters.

Shows the capabilities of the PiCalculator package with
pre-configured examples.

# Examples
```julia
demo()
```
"""
function demo()
    println("=" ^ 80)
    println("                    π Calculator - Demo")
    println("=" ^ 80)
    println()
    println("This demo will showcase all available algorithms with different")
    println("parameter values to demonstrate their accuracy and performance.")
    println()
    
    # Demo configurations
    demos = [
        ("Monte Carlo (100k samples)", MonteCarlo(), 100_000),
        ("Monte Carlo (1M samples)", MonteCarlo(), 1_000_000),
        ("Leibniz (100k terms)", Leibniz(), 100_000),
        ("Leibniz (1M terms)", Leibniz(), 1_000_000),
        ("Nilakantha (10k terms)", Nilakantha(), 10_000),
        ("Machin (20 iterations)", Machin(), 20),
        ("Machin (50 iterations)", Machin(), 50),
    ]
    
    results = Dict[]
    
    for (name, algo, n) in demos
        println("Running: $name")
        
        config = AlgorithmConfig(verbose=false)
        pi_val, metadata = calculate_pi(algo, n; config=config)
        validation = validate_result(metadata)
        
        push!(results, metadata)
        
        estimate = metadata["pi_estimate"]
        if estimate isa BigFloat
            estimate = Float64(estimate)
        end
        
        println("  π ≈ $(@sprintf("%.10f", estimate))")
        println("  Error: $(@sprintf("%.2e", validation.absolute_error))")
        println("  Time:  $(@sprintf("%.4f", metadata["computation_time"]))s")
        println()
    end
    
    # Final comparison
    println()
    compare_algorithms(results)
    
    println()
    println("Demo complete! Try running your own calculations with:")
    println("  result, meta, valid = run_calculation(MonteCarlo(), 1000000)")
    println("  interactive_menu()")
    println("  run_benchmark()")
end

"""
    quick_calc(algorithm_name::String="monte_carlo", n::Int=100000) -> Float64

Quick calculation function for simple use cases.

# Arguments
- `algorithm_name::String`: Name of algorithm ("monte_carlo", "leibniz", "machin", "nilakantha")
- `n::Int`: Number of iterations/samples

# Returns
Estimated value of π as Float64

# Examples
```julia
# Quick Monte Carlo
pi_approx = quick_calc("monte_carlo", 1000000)

# Quick Machin (high precision)
pi_precise = quick_calc("machin", 50)
```
"""
function quick_calc(algorithm_name::String="monte_carlo", n::Int=100000)
    algo = if lowercase(algorithm_name) in ["monte_carlo", "montecarlo", "mc"]
        MonteCarlo()
    elseif lowercase(algorithm_name) in ["leibniz", "leibnitz"]
        Leibniz()
    elseif lowercase(algorithm_name) in ["machin", "machin_formula"]
        Machin()
    elseif lowercase(algorithm_name) in ["nilakantha", "nilakantha_series"]
        Nilakantha()
    else
        throw(ArgumentError("Unknown algorithm: $algorithm_name"))
    end
    
    config = AlgorithmConfig(verbose=false)
    pi_val, _ = calculate_pi(algo, n; config=config)
    
    return Float64(pi_val)
end

"""
    estimate_required_n(algorithm::AlgorithmType, target_error::Float64) -> Int

Estimate the required n to achieve a target error.

# Arguments
- `algorithm::AlgorithmType`: Algorithm to use
- `target_error::Float64`: Desired error bound

# Returns
Estimated n value needed

# Examples
```julia
# Estimate samples needed for 0.001 error with Monte Carlo
n = estimate_required_n(MonteCarlo(), 0.001)

# Estimate iterations needed for 1e-10 error with Machin
n = estimate_required_n(Machin(), 1e-10)
```
"""
function estimate_required_n(algorithm::AlgorithmType, target_error::Float64)
    algo_name = get_algorithm_name(algorithm)
    
    if algorithm isa MonteCarlo
        # Error ~ 1/√n  =>  n ~ 1/Error²
        n = ceil(Int, 1 / target_error^2)
    elseif algorithm isa Leibniz
        # Error ~ 4/(2n+1)  =>  n ~ 2/Error
        n = ceil(Int, 2 / target_error)
    elseif algorithm isa Machin
        # Error ~ (1/25)^n  =>  n ~ log(Error) / log(1/25)
        n = ceil(Int, log(target_error / 16) / log(1/25))
    elseif algorithm isa Nilakantha
        # Error ~ 1/n³  =>  n ~ (1/Error)^(1/3)
        n = ceil(Int, (1 / target_error)^(1/3))
    else
        n = ceil(Int, 1 / target_error)
    end
    
    return max(1, n)
end

"""
    print_help()

Print help information about the PiCalculator package.
"""
function print_help()
    println("=" ^ 80)
    println("                    PiCalculator - Help")
    println("=" ^ 80)
    println()
    println("QUICK START:")
    println("  using PiCalculator")
    println("  result = quick_calc(\"monte_carlo\", 1000000)")
    println("  result, meta, valid = run_calculation(Machin(), 50)")
    println()
    println("AVAILABLE FUNCTIONS:")
    println()
    println("  quick_calc(algorithm, n)           - Quick π calculation")
    println("  run_calculation(algo, n)           - Full calculation with metadata")
    println("  interactive_menu()                  - Interactive mode")
    println("  run_benchmark()                     - Benchmark all algorithms")
    println("  demo()                              - Run demonstration")
    println()
    println("  calculate_pi(algo, n)               - Core calculation function")
    println("  validate_result(metadata)           - Validate calculation result")
    println("  get_algorithm_info(algo)            - Get algorithm information")
    println("  list_algorithms()                   - List all algorithms")
    println()
    println("  convergence_test(algo, n_values)    - Test algorithm convergence")
    println("  statistical_test(runs, algo, n)     - Statistical analysis")
    println("  compare_algorithms(results)         - Compare multiple results")
    println()
    println("AVAILABLE ALGORITHMS:")
    println()
    for algo in list_algorithms()
        info = get_algorithm_info(algo)
        println("  • $(info["name"])")
        println("    Convergence: $(info["convergence_rate"])")
        println()
    end
    println()
    println("EXAMPLES:")
    println()
    println("  # Monte Carlo with 1 million samples")
    println("  pi_mc, meta_mc = calculate_pi(MonteCarlo(), 1_000_000)")
    println()
    println("  # Leibniz with 100k terms")
    println("  pi_leib, meta_leib = calculate_pi(Leibniz(), 100_000)")
    println()
    println("  # Machin with high precision")
    println("  config = AlgorithmConfig(precision=512)")
    println("  pi_machin, meta_machin = calculate_pi(Machin(), 100; config=config)")
    println()
    println("  # Validate and compare results")
    println("  validation = validate_result(meta_mc)")
    println("  compare_algorithms([meta_mc, meta_leib, meta_machin])")
    println()
end

# Export main functions
export run_calculation, interactive_menu, run_benchmark, demo, quick_calc,
       estimate_required_n, print_help
