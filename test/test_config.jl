"""
    test_config.jl

Tests for configuration module.
"""

function test_algorithm_config()
    @testset "AlgorithmConfig" begin
        # Default configuration
        config = AlgorithmConfig()
        @test config.precision == 256
        @test config.max_iterations == 1_000_000
        @test config.convergence_threshold == 1e-15
        @test isnothing(config.random_seed)
        @test config.verbose == true
        @test config.chunk_size == 10000
        
        # Custom configuration
        config_custom = AlgorithmConfig(
            precision=512,
            max_iterations=10_000_000,
            convergence_threshold=1e-20,
            random_seed=42,
            verbose=false,
            chunk_size=5000
        )
        @test config_custom.precision == 512
        @test config_custom.max_iterations == 10_000_000
        @test config_custom.convergence_threshold == 1e-20
        @test config_custom.random_seed == 42
        @test config_custom.verbose == false
        @test config_custom.chunk_size == 5000
        
        # Invalid configurations
        @test_throws ArgumentError AlgorithmConfig(precision=0)
        @test_throws ArgumentError AlgorithmConfig(precision=-1)
        @test_throws ArgumentError AlgorithmConfig(max_iterations=0)
        @test_throws ArgumentError AlgorithmConfig(convergence_threshold=0)
        @test_throws ArgumentError AlgorithmConfig(convergence_threshold=-1)
        @test_throws ArgumentError AlgorithmConfig(chunk_size=0)
    end
end

function test_algorithm_types()
    @testset "Algorithm Types" begin
        # Test algorithm creation
        @test MonteCarlo() isa AlgorithmType
        @test Leibniz() isa AlgorithmType
        @test Machin() isa AlgorithmType
        @test Nilakantha() isa AlgorithmType
        
        # Test algorithm names
        @test get_algorithm_name(MonteCarlo()) == "Monte Carlo Method"
        @test get_algorithm_name(Leibniz()) == "Leibniz Series"
        @test get_algorithm_name(Machin()) == "Machin Formula"
        @test get_algorithm_name(Nilakantha()) == "Nilakantha Series"
        
        # Test algorithm info
        info_mc = get_algorithm_info(MonteCarlo())
        @test haskey(info_mc, "name")
        @test haskey(info_mc, "description")
        @test haskey(info_mc, "convergence_rate")
        @test haskey(info_mc, "recommended_iterations")
        @test info_mc["name"] == "Monte Carlo Method"
        
        info_machin = get_algorithm_info(Machin())
        @test info_machin["recommended_iterations"] == 100
        
        # Test list_algorithms
        algos = list_algorithms()
        @test length(algos) == 4
        @test all(algo -> algo isa AlgorithmType, algos)
    end
end
