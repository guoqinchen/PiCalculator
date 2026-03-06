"""
    test_integration.jl

Integration tests for PiCalculator.
"""

function test_end_to_end()
    @testset "End-to-End Tests" begin
        # Test complete workflow with each algorithm
        config = AlgorithmConfig(verbose=false, random_seed=42)
        
        # Monte Carlo
        pi_mc, meta_mc = calculate_pi(MonteCarlo(), 100000; config=config)
        validation_mc = validate_result(meta_mc)
        @test isapprox(pi_mc, π; atol=0.05)
        @test validation_mc.is_valid
        
        # Leibniz
        pi_leib, meta_leib = calculate_pi(Leibniz(), 100000; config=config)
        validation_leib = validate_result(meta_leib)
        @test isapprox(pi_leib, π; atol=0.001)
        @test validation_leib.is_valid
        
        # Machin
        pi_machin, meta_machin = calculate_pi(Machin(), 30; config=config)
        validation_machin = validate_result(meta_machin)
        @test isapprox(Float64(pi_machin), π; atol=1e-15)
        @test validation_machin.is_valid
        
        # Nilakantha
        pi_nilak, meta_nilak = calculate_pi(Nilakantha(), 10000; config=config)
        validation_nilak = validate_result(meta_nilak)
        @test isapprox(pi_nilak, π; atol=1e-8)
        @test validation_nilak.is_valid
    end
end

function test_run_calculation()
    @testset "Run Calculation" begin
        config = AlgorithmConfig(verbose=false, random_seed=42)
        
        # Without logger
        result, meta, validation = run_calculation(MonteCarlo(), 100000; config=config)
        @test isapprox(result, π; atol=0.05)
        @test validation isa ValidationResult
        
        # With logger
        logger = CalculationLogger(verbose=false)
        result, meta, validation = run_calculation(
            Leibniz(), 100000;
            config=config,
            logger=logger
        )
        @test isapprox(result, π; atol=0.001)
        @test length(logger.logs) >= 3  # init + start + end
    end
end

function test_quick_calc()
    @testset "Quick Calc" begin
        # Test all algorithm names
        pi_mc = quick_calc("monte_carlo", 100000)
        @test isapprox(pi_mc, π; atol=0.05)
        
        pi_mc2 = quick_calc("MonteCarlo", 100000)
        @test isapprox(pi_mc2, π; atol=0.05)
        
        pi_leib = quick_calc("leibniz", 100000)
        @test isapprox(pi_leib, π; atol=0.001)
        
        pi_machin = quick_calc("machin", 30)
        @test isapprox(pi_machin, π; atol=1e-10)
        
        pi_nilak = quick_calc("nilakantha", 10000)
        @test isapprox(pi_nilak, π; atol=1e-8)
        
        # Invalid algorithm
        @test_throws ArgumentError quick_calc("unknown", 1000)
    end
end
