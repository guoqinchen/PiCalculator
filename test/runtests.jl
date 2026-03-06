"""
    runtests.jl

Test suite for PiCalculator package.

Run with: julia --project=. -e "using Pkg; Pkg.test()"
"""

using Test
using PiCalculator
using Random

# Include test files
include("test_algorithms.jl")
include("test_config.jl")
include("test_logger.jl")
include("test_validator.jl")
include("test_integration.jl")

# Run all tests
@testset "PiCalculator Test Suite" begin
    @testset "Configuration Tests" begin
        test_algorithm_config()
        test_algorithm_types()
    end
    
    @testset "Algorithm Tests" begin
        test_monte_carlo()
        test_leibniz()
        test_machin()
        test_nilakantha()
    end
    
    @testset "Logger Tests" begin
        test_logger_creation()
        test_log_events()
        test_log_retrieval()
    end
    
    @testset "Validator Tests" begin
        test_validation_result()
        test_validate_calculation()
        test_error_estimation()
    end
    
    @testset "Integration Tests" begin
        test_end_to_end()
        test_run_calculation()
        test_quick_calc()
    end
end

println("\nAll tests passed! ✓")
