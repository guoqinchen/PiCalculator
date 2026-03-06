"""
    logger.jl

Logging module for PiCalculator.

Provides comprehensive logging functionality for tracking calculation progress,
results, and performance metrics.
"""

using Dates

"""
    CalculationLogger

Logger for π calculation processes.

Maintains a log of all calculation events, results, and performance metrics.
Supports both console output and file logging.

# Fields
- `logs::Vector{Dict}`: Storage for all log entries
- `start_time::DateTime`: When the logger was created
- `log_to_file::Bool`: Whether to write logs to file
- `log_file::Union{String, Nothing}`: Path to log file
- `verbose::Bool`: Whether to print to console

# Examples
```julia
# Create a logger with console output
logger = CalculationLogger(verbose=true)

# Create a logger with file output
logger = CalculationLogger(log_to_file=true, log_file="pi_calculation.log")

# Log a calculation event
log_event!(logger, "Monte Carlo", "started", Dict("samples" => 1000000))

# Get all logs
all_logs = get_logs(logger)

# Save logs to file
save_logs(logger, "output.log")
```
"""
mutable struct CalculationLogger
    logs::Vector{Dict{String, Any}}
    start_time::DateTime
    log_to_file::Bool
    log_file::Union{String, Nothing}
    verbose::Bool
    
    function CalculationLogger(;
        log_to_file::Bool = false,
        log_file::Union{String, Nothing} = nothing,
        verbose::Bool = true
    )
        # Create default log file if logging to file but no path specified
        if log_to_file && isnothing(log_file)
            timestamp = Dates.format(now(), "yyyy-mm-dd_HH-MM-SS")
            log_file = "pi_calculation_$(timestamp).log"
        end
        
        logger = new(
            Dict{String, Any}[],
            now(),
            log_to_file,
            log_file,
            verbose
        )
        
        # Log initialization
        log_event!(logger, "System", "logger_initialized", Dict(
            "log_to_file" => log_to_file,
            "log_file" => log_file
        ))
        
        return logger
    end
end

"""
    log_event!(logger::CalculationLogger, algorithm::String, event_type::String, data::Dict)

Log a calculation event.

# Arguments
- `logger::CalculationLogger`: The logger instance
- `algorithm::String`: Name of the algorithm
- `event_type::String`: Type of event (e.g., "started", "completed", "error")
- `data::Dict`: Additional data to log

# Examples
```julia
logger = CalculationLogger()
log_event!(logger, "Monte Carlo", "started", Dict("samples" => 1000000))
log_event!(logger, "Monte Carlo", "completed", Dict("result" => 3.14159, "time" => 1.23))
```
"""
function log_event!(logger::CalculationLogger, algorithm::String, event_type::String, data::Dict)
    entry = Dict{String, Any}(
        "timestamp" => now(),
        "algorithm" => algorithm,
        "event_type" => event_type,
        "data" => data
    )
    
    push!(logger.logs, entry)
    
    # Console output if verbose
    if logger.verbose
        timestamp_str = Dates.format(entry["timestamp"], "HH:MM:SS.sss")
        println("[$timestamp_str] [$algorithm] $event_type")
        for (key, value) in data
            println("  $key: $value")
        end
    end
    
    # File output if enabled
    if logger.log_to_file && !isnothing(logger.log_file)
        _write_to_file(logger, entry)
    end
    
    return entry
end

"""
    log_calculation_start!(logger::CalculationLogger, algorithm::String, params::Dict)

Log the start of a calculation.

# Examples
```julia
logger = CalculationLogger()
log_calculation_start!(logger, "Monte Carlo", Dict("samples" => 1000000, "seed" => 42))
```
"""
function log_calculation_start!(logger::CalculationLogger, algorithm::String, params::Dict)
    log_event!(logger, algorithm, "calculation_started", params)
end

"""
    log_calculation_end!(logger::CalculationLogger, algorithm::String, result::Any, metadata::Dict)

Log the completion of a calculation.

# Examples
```julia
logger = CalculationLogger()
log_calculation_end!(logger, "Monte Carlo", 3.14159, Dict("error" => 1e-6, "time" => 1.23))
```
"""
function log_calculation_end!(logger::CalculationLogger, algorithm::String, result::Any, metadata::Dict)
    data = Dict{String, Any}(
        "result" => result,
        "metadata" => metadata
    )
    log_event!(logger, algorithm, "calculation_completed", data)
end

"""
    log_error!(logger::CalculationLogger, algorithm::String, error::Exception)

Log an error that occurred during calculation.

# Examples
```julia
logger = CalculationLogger()
try
    # calculation code
catch e
    log_error!(logger, "Monte Carlo", e)
end
```
"""
function log_error!(logger::CalculationLogger, algorithm::String, error::Exception)
    data = Dict{String, Any}(
        "error_type" => typeof(error),
        "error_message" => sprint(showerror, error),
        "stacktrace" => stacktrace(catch_backtrace())
    )
    log_event!(logger, algorithm, "error", data)
end

"""
    log_progress!(logger::CalculationLogger, algorithm::String, current::Int, total::Int, extra_data::Dict=Dict())

Log progress of a calculation.

# Examples
```julia
logger = CalculationLogger()
for i in 1:100
    # do work
    if i % 10 == 0
        log_progress!(logger, "Monte Carlo", i, 100)
    end
end
```
"""
function log_progress!(logger::CalculationLogger, algorithm::String, current::Int, total::Int, extra_data::Dict=Dict())
    progress = 100.0 * current / total
    data = merge(Dict(
        "current" => current,
        "total" => total,
        "progress_percent" => round(progress, digits=2)
    ), extra_data)
    
    log_event!(logger, algorithm, "progress", data)
end

"""
    get_logs(logger::CalculationLogger; algorithm::Union{String, Nothing}=nothing, event_type::Union{String, Nothing}=nothing) -> Vector{Dict}

Retrieve logs with optional filtering.

# Arguments
- `logger::CalculationLogger`: The logger instance
- `algorithm::Union{String, Nothing}`: Filter by algorithm name
- `event_type::Union{String, Nothing}`: Filter by event type

# Returns
Vector of log entries matching the filters.

# Examples
```julia
# Get all logs
all_logs = get_logs(logger)

# Get logs for specific algorithm
mc_logs = get_logs(logger, algorithm="Monte Carlo")

# Get only error logs
error_logs = get_logs(logger, event_type="error")
```
"""
function get_logs(logger::CalculationLogger; 
                  algorithm::Union{String, Nothing} = nothing,
                  event_type::Union{String, Nothing} = nothing)
    
    filtered = logger.logs
    
    if !isnothing(algorithm)
        filtered = filter(log -> log["algorithm"] == algorithm, filtered)
    end
    
    if !isnothing(event_type)
        filtered = filter(log -> log["event_type"] == event_type, filtered)
    end
    
    return filtered
end

"""
    get_summary(logger::CalculationLogger) -> Dict

Get a summary of all logged calculations.

# Returns
Dictionary containing:
- "total_calculations": Total number of calculations
- "algorithms_used": List of algorithms used
- "total_errors": Number of errors
- "duration": Total duration from first to last log

# Examples
```julia
summary = get_summary(logger)
println("Total calculations: ", summary["total_calculations"])
```
"""
function get_summary(logger::CalculationLogger)
    calculations = filter(log -> log["event_type"] == "calculation_completed", logger.logs)
    errors = filter(log -> log["event_type"] == "error", logger.logs)
    algorithms = unique([log["algorithm"] for log in logger.logs])
    
    duration = if length(logger.logs) >= 2
        logger.logs[end]["timestamp"] - logger.logs[1]["timestamp"]
    else
        Millisecond(0)
    end
    
    return Dict(
        "total_calculations" => length(calculations),
        "algorithms_used" => algorithms,
        "total_errors" => length(errors),
        "duration" => duration,
        "total_log_entries" => length(logger.logs)
    )
end

"""
    clear_logs!(logger::CalculationLogger)

Clear all logs from the logger.

# Examples
```julia
clear_logs!(logger)
```
"""
function clear_logs!(logger::CalculationLogger)
    empty!(logger.logs)
    log_event!(logger, "System", "logs_cleared", Dict())
end

"""
    save_logs(logger::CalculationLogger, filename::String)

Save logs to a file.

# Arguments
- `logger::CalculationLogger`: The logger instance
- `filename::String`: Path to output file

# Examples
```julia
save_logs(logger, "my_calculation.log")
```
"""
function save_logs(logger::CalculationLogger, filename::String)
    open(filename, "w") do io
        println(io, "# PiCalculator Log")
        println(io, "# Generated: ", now())
        println(io, "# Total entries: ", length(logger.logs))
        println(io, "")
        
        for (i, log) in enumerate(logger.logs)
            timestamp = Dates.format(log["timestamp"], "yyyy-mm-dd HH:MM:SS.sss")
            println(io, "[$i] [$timestamp] [$(log["algorithm"])] $(log["event_type"])")
            
            for (key, value) in log["data"]
                println(io, "    $key: $value")
            end
            println(io, "")
        end
    end
    
    @info "Logs saved to: $filename"
end

"""
    _write_to_file(logger::CalculationLogger, entry::Dict)

Internal function to write a log entry to file.
"""
function _write_to_file(logger::CalculationLogger, entry::Dict)
    try
        open(logger.log_file, "a") do io
            timestamp = Dates.format(entry["timestamp"], "yyyy-mm-dd HH:MM:SS.sss")
            println(io, "[$timestamp] [$(entry["algorithm"])] $(entry["event_type"])")
            
            for (key, value) in entry["data"]
                println(io, "    $key: $value")
            end
            println(io, "")
        end
    catch e
        @warn "Failed to write to log file: $e"
    end
end

"""
    Base.show(io::IO, logger::CalculationLogger)

Pretty printing for CalculationLogger.
"""
function Base.show(io::IO, logger::CalculationLogger)
    summary = get_summary(logger)
    
    println(io, "CalculationLogger(")
    println(io, "  total_log_entries: $(summary["total_log_entries"])")
    println(io, "  total_calculations: $(summary["total_calculations"])")
    println(io, "  total_errors: $(summary["total_errors"])")
    println(io, "  algorithms_used: $(summary["algorithms_used"])")
    println(io, "  log_to_file: $(logger.log_to_file)")
    println(io, "  log_file: $(logger.log_file)")
    println(io, "  verbose: $(logger.verbose)")
    print(io, ")")
end
