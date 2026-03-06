# PiCalculator.jl

一个功能完整的Julia圆周率(π)计算包，实现了多种经典算法，提供高精度计算、结果验证和详细日志记录功能。

## 功能特性

- **多种算法实现**：
  - 蒙特卡洛方法 (Monte Carlo) - 基于随机采样的统计方法
  - 莱布尼茨级数 (Leibniz) - 经典的交错级数
  - 马青公式 (Machin) - 快速收敛的高精度算法
  - 尼拉坎塔级数 (Nilakantha) - 比莱布尼茨更快收敛的级数

- **灵活的配置系统**：
  - 自定义计算精度
  - 可设置的迭代次数/采样数
  - 随机种子控制（用于可重复的蒙特卡洛计算）
  - 进度报告和详细日志

- **结果验证**：
  - 自动误差计算
  - 与已知π值的比较
  - 收敛性验证
  - 正确小数位数统计

- **日志系统**：
  - 详细的计算过程记录
  - 支持文件日志
  - 可过滤的日志查询
  - 计算摘要统计

## 安装

```julia
using Pkg
Pkg.activate(".")
Pkg.instantiate()
```

## 快速开始

```julia
using PiCalculator

# 快速计算
pi_approx = quick_calc("monte_carlo", 1_000_000)
println("π ≈ $pi_approx")

# 使用特定算法计算
pi_val, metadata = calculate_pi(Machin(), 50)
println("π = $pi_val")
println("Error = $(metadata["error"])")

# 运行演示
demo()

# 运行基准测试
run_benchmark()
```

## 详细使用说明

### 1. 基本计算

```julia
using PiCalculator

# 蒙特卡洛方法（100万次采样）
pi_mc, meta_mc = calculate_pi(MonteCarlo(), 1_000_000)

# 莱布尼茨级数（10万项）
pi_leib, meta_leib = calculate_pi(Leibniz(), 100_000)

# 马青公式（50次迭代，高精度）
config = AlgorithmConfig(precision=512)
pi_machin, meta_machin = calculate_pi(Machin(), 50; config=config)

# 尼拉坎塔级数（1万项）
pi_nilak, meta_nilak = calculate_pi(Nilakantha(), 10_000)
```

### 2. 配置选项

```julia
# 创建自定义配置
config = AlgorithmConfig(
    precision=256,              # BigFloat精度位数
    max_iterations=1_000_000,   # 最大迭代次数
    convergence_threshold=1e-15,# 收敛阈值
    random_seed=42,             # 随机种子（蒙特卡洛）
    verbose=true,               # 是否显示进度
    chunk_size=10000           # 分块处理大小
)

# 使用配置进行计算
pi_val, meta = calculate_pi(MonteCarlo(), 100_000; config=config)
```

### 3. 结果验证

```julia
# 验证计算结果
validation = validate_result(meta)
println("Valid: $(validation.is_valid)")
println("Error: $(validation.absolute_error)")
println("Correct decimals: $(validation.decimal_places_correct)")

# 比较多个算法的结果
results = [meta_mc, meta_leib, meta_machin, meta_nilak]
compare_algorithms(results)
```

### 4. 日志记录

```julia
# 创建日志记录器
logger = CalculationLogger(log_to_file=true, log_file="my_calculation.log")

# 运行计算并记录
result, meta, validation = run_calculation(
    MonteCarlo(), 1_000_000;
    logger=logger
)

# 查看日志摘要
summary = get_summary(logger)
println("Total calculations: $(summary["total_calculations"])")

# 保存日志
save_logs(logger, "output.log")
```

### 5. 交互式菜单

```julia
# 启动交互式菜单
interactive_menu()
```

### 6. 收敛性测试

```julia
# 测试算法的收敛性
n_values = [1000, 10000, 100000, 1000000]
results = convergence_test(MonteCarlo(), n_values)

# 统计测试（适用于随机算法）
stats = statistical_test(10, MonteCarlo(), 100_000)
println("Mean: $(stats["mean"])")
println("Std:  $(stats["std"])")
```

### 7. 估算所需参数

```julia
# 估算达到目标误差所需的n值
n_mc = estimate_required_n(MonteCarlo(), 0.001)      # 蒙特卡洛
n_machin = estimate_required_n(Machin(), 1e-20)      # 马青公式

println("Monte Carlo needs n=$n_mc for error < 0.001")
println("Machin needs n=$n_machin for error < 1e-20")
```

## 算法说明

### 蒙特卡洛方法
- **原理**：在单位正方形内随机投点，统计落在单位圆内的比例
- **收敛速度**：O(1/√n)
- **特点**：简单易实现，适合并行化，但收敛较慢
- **适用场景**：大规模并行计算，教学演示

### 莱布尼茨级数
- **公式**：π/4 = 1 - 1/3 + 1/5 - 1/7 + ...
- **收敛速度**：O(1/n)
- **特点**：数学上优雅，实现简单
- **适用场景**：教学演示，理论研究

### 马青公式
- **公式**：π/4 = 4·arctan(1/5) - arctan(1/239)
- **收敛速度**：O((1/25)ⁿ)
- **特点**：收敛极快，历史上用于手工计算π的数百位
- **适用场景**：高精度计算

### 尼拉坎塔级数
- **公式**：π = 3 + 4/(2·3·4) - 4/(4·5·6) + 4/(6·7·8) - ...
- **收敛速度**：O(1/n³)
- **特点**：比莱布尼茨快，比马青慢，实现简单
- **适用场景**：中等精度快速计算

## 项目结构

```
PiCalculator/
├── Project.toml          # 项目配置
├── README.md             # 本文件
├── src/
│   ├── PiCalculator.jl   # 主模块
│   ├── config.jl         # 配置模块
│   ├── algorithms.jl     # 算法实现
│   ├── logger.jl         # 日志模块
│   ├── validator.jl      # 验证模块
│   └── main.jl           # 主程序接口
├── test/
│   ├── runtests.jl       # 测试入口
│   ├── test_algorithms.jl # 算法测试
│   ├── test_config.jl    # 配置测试
│   ├── test_logger.jl    # 日志测试
│   ├── test_validator.jl # 验证测试
│   └── test_integration.jl # 集成测试
├── benchmark/
│   └── benchmark.jl      # 性能基准测试
└── docs/                 # 文档目录
```

## 运行测试

```bash
# 运行所有测试
julia --project=. -e "using Pkg; Pkg.test()"

# 或在Julia REPL中
using Pkg
Pkg.activate(".")
Pkg.test()
```

## 运行基准测试

```bash
julia --project=. benchmark/benchmark.jl
```

基准测试将生成详细的性能报告，包括：
- 各算法的执行时间
- 计算精度
- 吞吐量（每秒处理的样本/项数）
- 收敛速度分析
- 内存使用估算

## API参考

### 核心函数

- `calculate_pi(algo, n; config)` - 计算π的核心函数
- `quick_calc(algorithm_name, n)` - 快速计算函数
- `run_calculation(algo, n; config, logger)` - 带日志的计算函数

### 配置

- `AlgorithmConfig(...)` - 创建配置对象
- `MonteCarlo()`, `Leibniz()`, `Machin()`, `Nilakantha()` - 算法类型

### 验证

- `validate_result(metadata)` - 验证计算结果
- `compare_algorithms(results)` - 比较多个算法结果
- `convergence_test(algo, n_values)` - 收敛性测试

### 日志

- `CalculationLogger(...)` - 创建日志记录器
- `log_event!(logger, algorithm, event_type, data)` - 记录事件
- `get_logs(logger)` - 获取日志
- `save_logs(logger, filename)` - 保存日志到文件

### 工具函数

- `demo()` - 运行演示
- `run_benchmark()` - 运行基准测试
- `interactive_menu()` - 交互式菜单
- `print_help()` - 显示帮助信息

## 性能对比

| 算法 | 1万步误差 | 100万步误差 | 特点 |
|------|----------|------------|------|
| 蒙特卡洛 | ~0.01 | ~0.001 | 统计方法，适合并行 |
| 莱布尼茨 | ~0.0001 | ~0.000001 | 简单但收敛慢 |
| 尼拉坎塔 | ~0.000001 | ~10⁻¹² | 中等速度 |
| 马青公式 | ~10⁻¹⁴ | ~10⁻²⁸ | 极快收敛，高精度 |

## 许可证

MIT License

## 贡献

欢迎提交Issue和Pull Request！

## 作者

Guoqin Chen