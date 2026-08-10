# SharpaWave RL Lab - 环境配置指南

## 快速开始（推荐）

迁移文件夹后先运行只读自检：

```bash
bash preflight.sh
```

`assets.sha256` 会校验机器人/物体 USD、触觉映射、抓握缓存和预训练权重，确保复制完整。

### 在新电脑上部署环境

#### 1. 前置要求
- **Miniconda/Anaconda**: 安装地址 https://docs.conda.io/projects/miniconda/en/latest/
- **IsaacLab**: 参考官方安装指南 https://isaac-sim.github.io/IsaacLab/main/source/setup/installation/pip_installation.html
- **系统要求**:
  - Ubuntu 22.04 (已测试)
  - 最少 32GB 内存
  - NVIDIA GPU（RTX 4060及以上推荐）

#### 2. 使用自动脚本安装（推荐）

```bash
# 进入项目目录
cd sharpa-rl-lab

# 运行安装脚本（自动创建名为 env_isaaclab 的环境）
bash setup_env.sh

# 或指定自定义环境名
bash setup_env.sh my_custom_env
```

#### 3. 手动安装（备选方案）

```bash
# 1. 从导出的环境配置创建
conda env create -f environment.yml --name env_isaaclab

# 2. 激活环境
conda activate env_isaaclab

# 3. 安装项目
pip install -e .
```

## 训练步骤

### Step 1: 生成抓握缓存

```bash
conda activate env_isaaclab
export PYTHONPATH=/path/to/IsaacLab/source/isaaclab:$PYTHONPATH
python rl_isaaclab/scripts/gen_grasp.py --task Isaac-Inhand-Rotate-Grasp-Sharpa-Wave-v0 --headless
```

### Step 2: 开始训练

```bash
# 基础训练命令（128 个环境）
python rl_isaaclab/scripts/train.py --task Isaac-Inhand-Rotate-Sharpa-Wave-v0 --num_envs 128 --headless

# 调整环境数量以适应硬件
# 注意：num_envs 默认为 16384，会占用大量显存，建议从 128 开始
python rl_isaaclab/scripts/train.py --task Isaac-Inhand-Rotate-Sharpa-Wave-v0 --num_envs 256 --headless
```

## 文件说明

- **environment.yml**: Conda 环境配置文件（包含所有依赖版本信息）
- **requirements.txt**: pip 依赖列表（备选安装方案）
- **setup_env.sh**: 自动化安装脚本
- **cache/**: 生成的抓握缓存文件（运行 gen_grasp.py 会创建）
- **logs/**: 训练日志和检查点保存目录

## 已知问题与解决方案

### 问题：内存不足
**症状**: `Killed` 错误或 Out of Memory
**解决**: 减少 `--num_envs` 参数，从 128 开始逐步增加

### 问题：找不到 isaaclab 模块
**症状**: `ModuleNotFoundError: No module named 'isaaclab'`
**解决**: 确保正确设置 PYTHONPATH：
```bash
export PYTHONPATH=/path/to/IsaacLab/source/isaaclab:$PYTHONPATH
```

### 问题：CUDA 版本不匹配
**症状**: CUDA runtime error
**解决**: 检查 nvidia-smi 输出的 CUDA 版本，选择对应的 docker 配置（cu124 或 cu128）

## 环境文件信息

当前环境导出日期: 2026-08-06

**关键依赖**:
- Python: 3.10
- PyTorch: 已安装（通过 IsaacLab）
- IsaacLab: 源代码安装
- 强化学习: PPO, ProprioAdapt 算法

## 迁移到其他电脑

### 完整项目迁移步骤

1. **复制项目文件夹**
   ```bash
   cp -r sharpa-rl-lab /path/to/new/location/
   ```

2. **在新电脑上安装 Isaac Sim 4.5、IsaacLab，并设置环境**
   ```bash
   cd /path/to/new/location/sharpa-rl-lab
   bash setup_env.sh
   ```

   将 IsaacLab 放在项目同级的 `../IsaacLab`，或项目内的 `vendor/IsaacLab`；也可设置
   `ISAACLAB_PATH=/绝对路径/IsaacLab`。Isaac Sim/IsaacLab 是运行时（约数十 GB），不属于
   本仓库内约 39 MB 的训练资产，必须在目标电脑提前安装。

3. **校验已随项目迁移的缓存**
   ```bash
   bash preflight.sh
   ```

当前目录已经包含默认 `scale_range` 所需的抓握缓存，无需重新生成。只有修改物体缩放范围后才运行 `gen_grasp.py`。

## 获取帮助

- 查看 README.md 中的完整文档
- 检查 logs/ 目录中的训练日志
- IsaacLab 官方文档: https://isaac-sim.github.io/IsaacLab/

---

**最后更新**: 2026-08-06
