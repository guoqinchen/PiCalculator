"""
    test_logger.jl

Tests for logging module.
"""

function test_logger_creation()
    @testset "Logger Creation" begin
        # Default logger
        logger = CalculationLogger()
        @test logger isa CalculationLogger
        @test logger.verbose == true
        @test logger.log_to_file == false
        @test isnothing(logger.log_file)
        @test length(logger.logs) == 1  # Initialization log
        
        # Non-verbose logger
        logger_quiet = CalculationLogger(verbose=false)
        @test logger_quiet.verbose == false
        
        # File logger
        logger_file = CalculationLogger(log_to_file=true)
        @test logger_file.log_to_file == true
        @test !isnothing(logger_file.log_file)
        @test occursin("pi_calculation_", logger_file.log_file)
        
        # Logger with custom file
        logger_custom = CalculationLogger(log_to_file=true, log_file="custom.log")
        @test logger_custom.log_file == "custom.log"
    end
end

function test_log_events()
    @testset "Log Events" begin
        logger = CalculationLogger(verbose=false)
        
        # Clear initialization log
        clear_logs!(logger)
        @test length(logger.logs) == 1  # logs_cleared event
        
        # Log calculation start
        log_calculation_start!(logger, "Monte Carlo", Dict("samples" => 1000))
        @test length(logger.logs) == 2
        @test logger.logs[end]["event_type"] == "calculation_started"
        @test logger.logs[end]["algorithm"] == "Monte Carlo"
        
        # Log calculation end
        log_calculation_end!(logger, "Monte Carlo", 3.14159, Dict("error" => 1e-6))
        @test length(logger.logs) == 3
        @test logger.logs[end]["event_type"] == "calculation_completed"
        
        # Log progress
        log_progress!(logger, "Monte Carlo", 50, 100)
        @test length(logger.logs) == 4
        @test logger.logs[end]["event_type"] == "progress"
        @test logger.logs[end]["data"]["progress_percent"] == 50.0
        
        # Log generic event
        log_event!(logger, "Test", "custom_event", Dict("key" => "value"))
        @test length(logger.logs) == 5
        @test logger.logs[end]["event_type"] == "custom_event"
    end
end

function test_log_retrieval()
    @testset "Log Retrieval" begin
        logger = CalculationLogger(verbose=false)
        clear_logs!(logger)
        
        # Add various logs
        log_calculation_start!(logger, "Monte Carlo", Dict())
        log_calculation_start!(logger, "Leibniz", Dict())
        log_calculation_end!(logger, "Monte Carlo", 3.14, Dict())
        log_error!(logger, "Leibniz", ErrorException("test error"))
        
        # Get all logs
        all_logs = get_logs(logger)
        @test length(all_logs) == 5  # Including clear_logs and 4 events
        
        # Filter by algorithm
        mc_logs = get_logs(logger, algorithm="Monte Carlo")
        @test all(log -> log["algorithm"] == "Monte Carlo", mc_logs)
        
        # Filter by event type
        error_logs = get_logs(logger, event_type="error")
        @test length(error_logs) == 1
        @test error_logs[1]["algorithm"] == "Leibniz"
        
        # Get summary
        summary = get_summary(logger)
        @test summary["total_calculations"] == 2
        @test summary["total_errors"] == 1
        @test "Monte Carlo" in summary["algorithms_used"]
        @test "Leibniz" in summary["algorithms_used"]
    end
end
