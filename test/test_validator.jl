"""
    test_validator.jl

Tests for validation module.
"""

function test_validation_result()
    @testset "ValidationResult" begin
        # Create a validation result
        result = ValidationResult(
            true,           # is_valid
            1e-6,           # absolute_error
            3e-7,           # relative_error
            5,              # decimal_places_correct
            true,           # within_expected_error
            "Test message", # message
            Dict("key" => "value")  # details
        )
        
        @test result.is_valid == true
        @test result.absolute_error == 1e-6
        @test result.relative_error == 3e-7
        @test result.decimal_places_correct == 5
        @test result.within_expected_error == true
        @test result.message == "Test message"
    end
end

function test_validate_calculation()
    @testset "Validate Calculation" begin
        # Valid result
        validation = validate_result(3.14159, "Monte Carlo", 1000000)
        @test validation isa ValidationResult
        @test validation.absolute_error > 0
        @test validation.relative_error > 0
        @test validation.decimal_places_correct >= 0
        
        # Very accurate result
        validation_accurate = validate_result(Float64(π), "Machin", 100)
        @test validation_accurate.absolute_error < 1e-15
        @test validation_accurate.decimal_places_correct >= 10
        
        # Validate from metadata
        config = AlgorithmConfig(verbose=false)
        pi_val, meta = calculate_pi(Leibniz(), 100000; config=config)
        validation_meta = validate_result(meta)
        @test validation_meta isa ValidationResult
        @test validation_meta.absolute_error == meta["error"]
    end
end

function test_error_estimation()
    @testset "Error Estimation" begin
        # Test expected error for each algorithm
        
        # Monte Carlo: ~ 1/sqrt(n)
        mc_error = PiCalculator._expected_error("Monte Carlo", 1000000)
        @test mc_error ≈ 1/sqrt(1000000) rtol=0.1
        
        # Leibniz: ~ 4/(2n+1)
        leib_error = PiCalculator._expected_error("Leibniz", 10000)
        @test leib_error ≈ 4/(2*10000+1) rtol=0.1
        
        # Machin: ~ (1/25)^n
        machin_error = PiCalculator._expected_error("Machin", 10)
        @test machin_error < 1e-10  # Very small
        
        # Nilakantha: ~ 1/n^3
        nilak_error = PiCalculator._expected_error("Nilakantha", 100)
        @test nilak_error ≈ 4/(2*100*101*102) rtol=0.1
        
        # Invalid n
        @test PiCalculator._expected_error("Monte Carlo", 0) == Inf
        @test PiCalculator._expected_error("Monte Carlo", -1) == Inf
    end
end
