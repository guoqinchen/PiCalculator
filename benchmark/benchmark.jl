"""
    benchmark.jl

Performance benchmarking script for PiCalculator.

Usage:
    julia --project=. benchmark/benchmark.jl

This script runs comprehensive benchmarks on all algorithms
and generates a performance report.
"""

using PiCalculator
using Printf
using Dates

"""
    run_single_benchmark(algo::AlgorithmType, n::Int, iterations::Int=5)

Run a single benchmark multiple times and return statistics.

# Arguments
- `algo::AlgorithmType`: Algorithm to benchmark
- `n::Int`: Number of samples/terms/iterations
- `iterations::Int`: Number of benchmark runs (default: 5)

# Returns
Dictionary with benchmark statistics
"""
function run_single_benchmark(algo::AlgorithmType, n::Int, iterations::Int=5)
    config = AlgorithmConfig(verbose=false)
    
    times = Float64[]
    results = Float64[]
    
    # Warmup run
    calculate_pi(algo, n; config=config)
    
    # Benchmark runs
    for i in 1:iterations
        gc_start = Base.gc_num()
        
        t_start = time()
        pi_val, meta = calculate_pi(algo, n; config=config)
        t_end = time()
        
        push!(times, t_end - t_start)
        push!(results, Float64(pi_val))
    end
    
    # Calculate statistics
    mean_time = mean(times)
    std_time = std(times)
    min_time = minimum(times)
    max_time = maximum(times)
    
    mean_result = mean(results)
    std_result = std(results)
    error_val = abs(mean_result - π)
    
    # Calculate throughput
    throughput = if algo isa MonteCarlo
        n / mean_time  # samples per second
    elseif algo isa Machin
        n / mean_time  # iterations per second
    else
        n / mean_time  # terms per second
    end
    
    return Dict(
        "algorithm" => get_algorithm_name(algo),
        "n" => n,
        "mean_time" => mean_time,
        "std_time" => std_time,
        "min_time" => min_time,
        "max_time" => max_time,
        "mean_result" => mean_result,
        "std_result" => std_result,
        "error" => error_val,
        "throughput" => throughput,
        "iterations" => iterations
    )
end

"""
    benchmark_all_algorithms()

Run comprehensive benchmarks on all algorithms.
"""
function benchmark_all_algorithms()
    println("=" ^ 80)
    println("          PiCalculator Performance Benchmark")
    println("=" ^ 80)
    println("Date: ", now())
    println("Julia Version: ", VERSION)
    println()
    
    # Define benchmark configurations
    benchmarks = [
        ("Monte Carlo (100K)", MonteCarlo(), 100_000),
        ("Monte Carlo (1M)", MonteCarlo(), 1_000_000),
        ("Monte Carlo (10M)", MonteCarlo(), 10_000_000),
        ("Leibniz (100K)", Leibniz(), 100_000),
        ("Leibniz (1M)", Leibniz(), 1_000_000),
        ("Leibniz (10M)", Leibniz(), 10_000_000),
        ("Nilakantha (10K)", Nilakantha(), 10_000),
        ("Nilakantha (100K)", Nilakantha(), 100_000),
        ("Nilakantha (1M)", Nilakantha(), 1_000_000),
        ("Machin (50)", Machin(), 50),
        ("Machin (100)", Machin(), 100),
        ("Machin (200)", Machin(), 200),
    ]
    
    results = Dict[]
    
    println("Running benchmarks...")
    println("-" ^ 80)
    println()
    
    for (name, algo, n) in benchmarks
        print("Benchmarking: $name... ")
        
        try
            result = run_single_benchmark(algo, n, 5)
            push!(results, result)
            
            println("✓")
            println("  Time: $(@sprintf("%.4f", result["mean_time"])) ± $(@sprintf("%.4f", result["std_time"])) s")
            println("  Error: $(@sprintf("%.2e", result["error"]))")
            println("  Throughput: $(@sprintf("%.2e", result["throughput"])) ops/s")
            println()
            
        catch e
            println("✗ Error: $e")
            println()
        end
    end
    
    # Generate summary report
    println()
    println("=" ^ 80)
    println("                    BENCHMARK SUMMARY")
    println("=" ^ 80)
    println()
    
    # Performance comparison table
    println("Performance Comparison:")
    println("-" ^ 80)
    @printf("%-25s %12s %15s %15s %12s\n", 
            "Configuration", "Time (s)", "Throughput", "Error", "Accuracy")
    println("-" ^ 80)
    
    for result in results
        config_name = result["algorithm"] * " (n=$(result["n"]))"
        time_str = @sprintf("%.4f±%.4f", result["mean_time"], result["std_time"])
        
        # Format throughput
        throughput = result["throughput"]
        if throughput > 1e6
            throughput_str = @sprintf("%.2fM", throughput / 1e6)
        elseif throughput > 1e3
            throughput_str = @sprintf("%.2fK", throughput / 1e3)
        else
            throughput_str = @sprintf("%.2f", throughput)
        end
        
        error_str = @sprintf("%.2e", result["error"])
        
        # Calculate accuracy (correct decimal places)
        accuracy = floor(Int, -log10(result["error"]))
        accuracy_str = "$(max(0, accuracy)) digits"
        
        @printf("%-25s %12s %15s %15s %12s\n",
                config_name, time_str, throughput_str, error_str, accuracy_str)
    end
    
    println("-" ^ 80)
    println()
    
    # Algorithm-specific analysis
    println("Algorithm Analysis:")
    println("-" ^ 80)
    
    # Group by algorithm
    algo_groups = Dict{String, Vector{Dict}}()
    for result in results
        algo_name = result["algorithm"]
        if !haskey(algo_groups, algo_name)
            algo_groups[algo_name] = Dict[]
        end
        push!(algo_groups[algo_name], result)
    end
    
    for (algo_name, group) in algo_groups
        println("\n$algo_name:")
        
        # Sort by n
        sort!(group, by=r -> r["n"])
        
        for i in 2:length(group)
            prev = group[i-1]
            curr = group[i]
            
            n_ratio = curr["n"] / prev["n"]
            time_ratio = curr["mean_time"] / prev["mean_time"]
            error_ratio = curr["error"] / prev["error"]
            
            println("  n: $(prev["n"]) → $(curr["n"]) (×$n_ratio)")
            println("    Time scaling:   $(@sprintf("%.2f", time_ratio))×")
            println("    Error scaling:  $(@sprintf("%.2f", error_ratio))×")
        end
    end
    
    println()
    println("=" ^ 80)
    println()
    
    # Save results to file
    save_benchmark_results(results)
    
    return results
end

"""
    save_benchmark_results(results::Vector{Dict})

Save benchmark results to a file.
"""
function save_benchmark_results(results::Vector{Dict})
    timestamp = Dates.format(now(), "yyyy-mm-dd_HH-MM-SS")
    filename = "benchmark_results_$(timestamp).txt"
    filepath = joinpath(@__DIR__, filename)
    
    open(filepath, "w") do io
        println(io, "PiCalculator Benchmark Results")
        println(io, "Generated: ", now())
        println(io, "Julia Version: ", VERSION)
        println(io, "")
        println(io, "=" ^ 80)
        println(io, "")
        
        for result in results
            println(io, "Algorithm: $(result["algorithm"])")
            println(io, "  n:           $(result["n"])")
            println(io, "  Mean time:   $(@sprintf("%.6f", result["mean_time"])) s")
            println(io, "  Std time:    $(@sprintf("%.6f", result["std_time"])) s")
            println(io, "  Min time:    $(@sprintf("%.6f", result["min_time"])) s")
            println(io, "  Max time:    $(@sprintf("%.6f", result["max_time"])) s")
            println(io, "  Error:       $(@sprintf("%.2e", result["error"]))")
            println(io, "  Throughput:  $(@sprintf("%.2e", result["throughput"]))")
            println(io, "  Iterations:  $(result["iterations"])")
            println(io, "")
        end
    end
    
    println("Benchmark results saved to: $filepath")
end

"""
    benchmark_convergence()

Benchmark convergence rates of different algorithms.
"""
function benchmark_convergence()
    println("=" ^ 80)
    println("          Convergence Rate Benchmark")
    println("=" ^ 80)
    println()
    
    config = AlgorithmConfig(verbose=false)
    
    # Test different n values for each algorithm
    test_cases = [
        ("Monte Carlo", MonteCarlo(), [10_000, 100_000, 1_000_000]),
        ("Leibniz", Leibniz(), [1_000, 10_000, 100_000]),
        ("Nilakantha", Nilakantha(), [100, 1_000, 10_000]),
        ("Machin", Machin(), [10, 20, 30]),
    ]
    
    for (name, algo, n_values) in test_cases
        println("\n$name Convergence:")
        println("-" ^ 60)
        
        errors = Float64[]
        times = Float64[]
        
        for n in n_values
            pi_val, meta = calculate_pi(algo, n; config=config)
            push!(errors, meta["error"])
            push!(times, meta["computation_time"])
            
            println("  n = $n: error = $(@sprintf("%.2e", meta["error"])), time = $(@sprintf("%.4f", meta["computation_time"]))s")
        end
        
        # Calculate convergence rate
        if length(errors) >= 2
            rate = log(errors[1] / errors[end]) / log(n_values[end] / n_values[1])
            println("  Estimated convergence rate: O(n^$(@sprintf("%.2f", -rate)))")
        end
    end
    
    println()
    println("=" ^ 80)
end

"""
    benchmark_memory()

Benchmark memory usage of different algorithms.
"""
function benchmark_memory()
    println("=" ^ 80)
    println("          Memory Usage Benchmark")
    println("=" ^ 80)
    println()
    
    config = AlgorithmConfig(verbose=false)
    
    test_cases = [
        ("Monte Carlo (1M)", MonteCarlo(), 1_000_000),
        ("Leibniz (1M)", Leibniz(), 1_000_000),
        ("Nilakantha (100K)", Nilakantha(), 100_000),
        ("Machin (100)", Machin(), 100),
    ]
    
    println("Memory usage estimates:")
    println("-" ^ 60)
    
    for (name, algo, n) in test_cases
        # Force garbage collection before measurement
        GC.gc()
        
        mem_before = Base.gc_num()
        pi_val, meta = calculate_pi(algo, n; config=config)
        mem_after = Base.gc_num()
        
        # Estimate memory used (rough approximation)
        mem_used = (mem_after.allocd - mem_before.allocd) / 1024 / 1024  # MB
        
        println("  $name: ~$(@sprintf("%.2f", max(0, mem_used))) MB")
    end
    
    println()
    println("=" ^ 80)
end

# Import Statistics module
using Statistics: mean, std

# Main execution
if abspath(PROGRAM_FILE) == @__FILE__
    println()
    println("Starting PiCalculator Benchmark Suite...")
    println()
    
    # Run all benchmarks
    benchmark_all_algorithms()
    
    println()
    benchmark_convergence()
    
    println()
    benchmark_memory()
    
    println()
    println("Benchmark complete!")
end
