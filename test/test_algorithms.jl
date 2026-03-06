"""
    test_algorithms.jl

Tests for π calculation algorithms.
"""

function test_monte_carlo()
    @testset "Monte Carlo Algorithm" begin
        # Basic functionality
        config = AlgorithmConfig(verbose=false, random_seed=42)
        pi_val, meta = calculate_pi(MonteCarlo(), 10000; config=config)
        
        @test isapprox(pi_val, π; atol=0.1)  # Should be within 0.1
        @test meta["algorithm"] == "Monte Carlo"
        @test meta["n_samples"] == 10000
        @test meta["error"] < 0.1
        @test meta["computation_time"] > 0
        
        # Test with different sample sizes
        for n in [1000, 10000, 100000]
            pi_val, meta = calculate_pi(MonteCarlo(), n; config=config)
            @test isapprox(pi_val, π; atol=1.0)  # Loose bound for small samples
            @test meta["n_samples"] == n
        end
        
        # Test reproducibility with same seed
        config1 = AlgorithmConfig(verbose=false, random_seed=123)
        config2 = AlgorithmConfig(verbose=false, random_seed=123)
        pi1, _ = calculate_pi(MonteCarlo(), 10000; config=config1)
        pi2, _ = calculate_pi(MonteCarlo(), 10000; config=config2)
        @test pi1 == pi2
        
        # Test error decreases with more samples (statistical)
        config = AlgorithmConfig(verbose=false, random_seed=42)
        pi_small, meta_small = calculate_pi(MonteCarlo(), 10000; config=config)
        pi_large, meta_large = calculate_pi(MonteCarlo(), 100000; config=config)
        @test meta_large["error"] < meta_small["error"] * 2  # Should generally be better
        
        # Test invalid input
        @test_throws ArgumentError calculate_pi(MonteCarlo(), 0)
        @test_throws ArgumentError calculate_pi(MonteCarlo(), -1)
    end
end

function test_leibniz()
    @testset "Leibniz Algorithm" begin
        # Basic functionality
        config = AlgorithmConfig(verbose=false)
        pi_val, meta = calculate_pi(Leibniz(), 10000; config=config)
        
        @test isapprox(pi_val, π; atol=0.001)
        @test meta["algorithm"] == "Leibniz Series"
        @test meta["n_terms"] == 10000
        @test meta["error"] < 0.001
        @test meta["computation_time"] > 0
        
        # Test convergence
        pi_1000, meta_1000 = calculate_pi(Leibniz(), 1000; config=config)
        pi_10000, meta_10000 = calculate_pi(Leibniz(), 10000; config=config)
        @test meta_10000["error"] < meta_1000["error"]
        
        # Test error estimate
        @test isapprox(meta["error_estimate"], 4.0 / (2 * 10000 + 1); rtol=0.1)
        
        # Test invalid input
        @test_throws ArgumentError calculate_pi(Leibniz(), 0)
        @test_throws ArgumentError calculate_pi(Leibniz(), -1)
    end
end

function test_machin()
    @testset "Machin Algorithm" begin
        # Basic functionality
        config = AlgorithmConfig(verbose=false, precision=256)
        pi_val, meta = calculate_pi(Machin(), 50; config=config)
        
        @test isapprox(Float64(pi_val), π; atol=1e-20)
        @test meta["algorithm"] == "Machin Formula"
        @test meta["n_iterations"] == 50
        @test meta["error"] < 1e-15
        @test meta["computation_time"] > 0
        
        # Test high precision
        config_high = AlgorithmConfig(verbose=false, precision=512)
        pi_high, meta_high = calculate_pi(Machin(), 100; config=config_high)
        @test meta_high["error"] < 1e-30
        
        # Test convergence speed
        pi_10, meta_10 = calculate_pi(Machin(), 10; config=config)
        pi_20, meta_20 = calculate_pi(Machin(), 20; config=config)
        @test meta_20["error"] < meta_10["error"] * 1e-10  # Much faster convergence
        
        # Test invalid input
        @test_throws ArgumentError calculate_pi(Machin(), 0)
        @test_throws ArgumentError calculate_pi(Machin(), -1)
    end
end

function test_nilakantha()
    @testset "Nilakantha Algorithm" begin
        # Basic functionality
        config = AlgorithmConfig(verbose=false)
        pi_val, meta = calculate_pi(Nilakantha(), 1000; config=config)
        
        @test isapprox(pi_val, π; atol=1e-6)
        @test meta["algorithm"] == "Nilakantha Series"
        @test meta["n_terms"] == 1000
        @test meta["error"] < 1e-6
        @test meta["computation_time"] > 0
        
        # Test convergence (faster than Leibniz)
        pi_nilak, meta_nilak = calculate_pi(Nilakantha(), 1000; config=config)
        pi_leib, meta_leib = calculate_pi(Leibniz(), 1000; config=config)
        @test meta_nilak["error"] < meta_leib["error"] * 0.1
        
        # Test error estimate
        @test isapprox(meta["error_estimate"], 
                      4.0 / ((2*1001) * (2*1001+1) * (2*1001+2)); rtol=0.1)
        
        # Test invalid input
        @test_throws ArgumentError calculate_pi(Nilakantha(), 0)
        @test_throws ArgumentError calculate_pi(Nilakantha(), -1)
    end
end
