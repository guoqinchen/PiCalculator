"""
    example_usage.jl

Usage examples for PiCalculator package.

Run with:
    julia --project=. examples/example_usage.jl
"""

using PiCalculator

println("=" ^ 70)
println("           PiCalculator.jl - Usage Examples")
println("=" ^ 70)
println()

# Example 1: Basic calculations
println("Example 1: Basic Calculations")
println("-" ^ 70)

println("\n1.1 Monte Carlo with 100,000 samples:")
pi_mc, meta_mc = calculate_pi(MonteCarlo(), 100_000)
println("   π ≈ $pi_mc")
println("   Error: $(meta_mc["error"])")

println("\n1.2 Leibniz series with 100,000 terms:")
pi_leib, meta_leib = calculate_pi(Leibniz(), 100_000)
println("   π ≈ $pi_leib")
println("   Error: $(meta_leib["error"])")

println("\n1.3 Machin formula with 50 iterations:")
pi_machin, meta_machin = calculate_pi(Machin(), 50)
println("   π ≈ $(Float64(pi_machin))")
println("   Error: $(meta_machin["error"])")

println("\n1.4 Nilakantha series with 10,000 terms:")
pi_nilak, meta_nilak = calculate_pi(Nilakantha(), 10_000)
println("   π ≈ $pi_nilak")
println("   Error: $(meta_nilak["error"])")

println()

# Example 2: Using quick_calc function
println("Example 2: Quick Calculation Function")
println("-" ^ 70)

pi_quick = quick_calc("monte_carlo", 500_000)
println("Quick Monte Carlo: π ≈ $pi_quick")

pi_quick = quick_calc("machin", 30)
println("Quick Machin: π ≈ $pi_quick")

println()

# Example 3: Result validation
println("Example 3: Result Validation")
println("-" ^ 70)

validation_mc = validate_result(meta_mc)
println("Monte Carlo validation:")
println("   Valid: $(validation_mc.is_valid)")
println("   Absolute Error: $(validation_mc.absolute_error)")
println("   Relative Error: $(validation_mc.relative_error)")
println("   Correct Decimal Places: $(validation_mc.decimal_places_correct)")

validation_machin = validate_result(meta_machin)
println("\nMachin validation:")
println("   Valid: $(validation_machin.is_valid)")
println("   Absolute Error: $(validation_machin.absolute_error)")
println("   Correct Decimal Places: $(validation_machin.decimal_places_correct)")

println()

# Example 4: Algorithm comparison
println("Example 4: Algorithm Comparison")
println("-" ^ 70)

results = [meta_mc, meta_leib, meta_machin, meta_nilak]
compare_algorithms(results)

println()

# Example 5: Using configuration
println("Example 5: Custom Configuration")
println("-" ^ 70)

config = AlgorithmConfig(
    precision=512,
    verbose=false,
    random_seed=42
)

println("Running Monte Carlo with custom config (seed=42)...")
pi_val1, _ = calculate_pi(MonteCarlo(), 100_000; config=config)

println("Running again with same seed...")
pi_val2, _ = calculate_pi(MonteCarlo(), 100_000; config=config)

println("Results match: $(pi_val1 == pi_val2)")
println("π ≈ $pi_val1")

println()

# Example 6: Logging
println("Example 6: Logging Calculations")
println("-" ^ 70)

logger = CalculationLogger(verbose=false)

println("Running calculations with logging...")
result1, meta1, _ = run_calculation(MonteCarlo(), 50_000; logger=logger)
result2, meta2, _ = run_calculation(Leibniz(), 50_000; logger=logger)

summary = get_summary(logger)
println("Total calculations: $(summary["total_calculations"])")
println("Algorithms used: $(summary["algorithms_used"])")

println()

# Example 7: Convergence test
println("Example 7: Convergence Test (Nilakantha)")
println("-" ^ 70)

n_values = [100, 1000, 10000]
println("Testing convergence with n = $n_values...")

config = AlgorithmConfig(verbose=false)
for n in n_values
    pi_val, meta = calculate_pi(Nilakantha(), n; config=config)
    println("  n=$n: π ≈ $(@sprintf("%.10f", pi_val)), error = $(@sprintf("%.2e", meta["error"]))")
end

println()

# Example 8: Estimate required n
println("Example 8: Estimating Required Parameters")
println("-" ^ 70)

target_error = 0.0001
n_mc = estimate_required_n(MonteCarlo(), target_error)
n_leib = estimate_required_n(Leibniz(), target_error)
n_machin = estimate_required_n(Machin(), target_error)

println("To achieve error < $target_error:")
println("  Monte Carlo needs: $n_mc samples")
println("  Leibniz needs: $n_leib terms")
println("  Machin needs: $n_machin iterations")

println()

# Example 9: Algorithm information
println("Example 9: Algorithm Information")
println("-" ^ 70)

for algo in list_algorithms()
    info = get_algorithm_info(algo)
    println("\n$(info["name"]):")
    println("  Convergence: $(info["convergence_rate"])")
    println("  Recommended n: $(info["recommended_iterations"])")
end

println()

# Example 10: High precision calculation
println("Example 10: High Precision Calculation")
println("-" ^ 70)

high_precision_config = AlgorithmConfig(
    precision=1024,
    verbose=false
)

println("Calculating π with 1024-bit precision using Machin formula...")
pi_high, meta_high = calculate_pi(Machin(), 100; config=high_precision_config)

println("Result (first 50 digits):")
pi_str = string(pi_high)
println(pi_str[1:min(52, length(pi_str))])
println("Error: $(meta_high["error"])")

println()
println("=" ^ 70)
println("Examples completed!")
println("=" ^ 70)
println()
println("Try these functions:")
println("  - demo() for a full demonstration")
println("  - run_benchmark() for performance testing")
println("  - interactive_menu() for interactive mode")
println("  - print_help() for complete documentation")
