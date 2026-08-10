# 环境配置信息

## 当前环境详情

**导出日期**: 2026-08-06
**原始系统**: Ubuntu 22.04.5 LTS
**Python 版本**: 3.10
**Conda 版本**: miniforge3

## 硬件要求

### 最低配置
- RAM: 32 GB
- GPU: NVIDIA GeForce RTX 4060 (8 GB VRAM) 或更高
- 存储: 50 GB 以上空间

### 推荐配置
- RAM: 32-64 GB
- GPU: RTX 3090, A100 或更高端型号
- 存储: 100 GB 以上空间（用于检查点和日志）

## 软件依赖

### 核心依赖
- **IsaacLab**: 源代码安装 (v0.40+)
- **PyTorch**: CUDA 12.4+ 支持
- **ROS 2**: Humble 版本
- **Gymnasium**: 强化学习环境接口

### Python 包（关键）
- numpy
- torch >= 2.0
- gymnasium
- hydra-core
- tensorboard
- tqdm

## 环境文件说明

### environment.yml
Conda 环境完整配置文件，包含所有 84 个依赖包及其精确版本号。

**优点**:
- 完整可复现
- 包含 ROS2 等系统级依赖

**缺点**:
- 文件较大
- 某些包在不同 Linux 版本上可能不兼容

**使用方法**:
```bash
conda env create -f environment.yml --name env_isaaclab
```

### requirements.txt
pip 依赖列表，包含 3600+ 行依赖信息。

**优点**:
- 可作为备选方案
- 支持 pip 安装

**缺点**:
- 不包含 ROS2 和 C++ 依赖
- 可能遗漏某些隐式依赖

**使用方法**:
```bash
# 必须先创建基础环境
conda create -n env_isaaclab python=3.10
conda activate env_isaaclab
pip install -r requirements.txt
```

## 安装脚本

### setup_env.sh
自动化一键安装脚本

**功能**:
1. 验证 conda 可用性
2. 从 environment.yml 创建环境
3. 自动激活环境
4. 运行 `pip install -e .` 安装项目

**使用**:
```bash
bash setup_env.sh [env_name]

# 示例
bash setup_env.sh  # 创建 env_isaaclab
bash setup_env.sh my_env  # 创建 my_env
```

### train.sh
训练启动脚本

**功能**:
1. 自动检测 IsaacLab 路径
2. 自动生成缺失的抓握缓存
3. 设置环境变量
4. 启动训练

**使用**:
```bash
bash train.sh [num_envs] [max_steps]

# 示例
bash train.sh  # 使用默认参数（128 个环境）
bash train.sh 256  # 使用 256 个环境
bash train.sh 256 10000  # 指定最大步数
```

## 已知兼容性问题

### API 变化
1. **ContactSensorCfg**: 
   - 旧参数 `track_contact_points` 已移除
   - 新增 `track_pose` 参数
   - 代码中已适配

2. **ContactSensorData**:
   - `contact_pos_w` 属性已移除
   - 改用 `pos_w` 属性获取传感器位置
   - 代码中已简化处理

## 故障排查

### 问题 1: "ModuleNotFoundError: No module named 'isaaclab'"
**原因**: PYTHONPATH 未正确设置
**解决**:
```bash
export PYTHONPATH=/path/to/IsaacLab/source/isaaclab:$PYTHONPATH
```

### 问题 2: "RuntimeError: CUDA out of memory"
**原因**: num_envs 参数过大
**解决**: 从 128 开始，逐步增加
```bash
bash train.sh 64  # 从更小的数字开始
```

### 问题 3: "KeyError: 'net_forces_w_history'"
**原因**: 接触传感器配置缺失必要参数
**解决**: 确保 ContactSensorCfg 中启用了 `history_length`

## 版本对应关系

| 组件 | 版本 | 状态 |
|------|------|------|
| IsaacLab | 0.40+ | ✓ 已测试 |
| Python | 3.10 | ✓ 必须 |
| CUDA | 12.4+ | ✓ 推荐 |
| cuDNN | 8.x | ✓ 推荐 |
| PyTorch | 2.0+ | ✓ 已包含 |
| ROS 2 | Humble | ✓ 已安装 |

## 迁移检查清单

在新电脑上部署时，检查以下项目：

- [ ] 已安装 Miniconda/Anaconda
- [ ] 已克隆 IsaacLab 源代码
- [ ] 已设置 ISAACLAB_PATH 环境变量
- [ ] 已运行 `bash setup_env.sh` 创建环境
- [ ] 已验证 `conda activate env_isaaclab` 可行
- [ ] 已运行 `python -c "import isaaclab"` 测试导入
- [ ] 已生成抓握缓存 (`bash train.sh` 会自动生成)
- [ ] 已验证 GPU 可用 (nvidia-smi)

## 后续优化方向

1. **内存优化**
   - 考虑使用梯度检查点
   - 实现更高效的数据加载

2. **性能优化**
   - 调整 decimation 参数
   - 优化接触传感器更新频率

3. **功能完善**
   - 修复坐标变换（contact position transformation）
   - 支持多 GPU 训练
   - 实现模型蒸馏流程

---

**最后更新**: 2026-08-06
**维护者**: AI Assistant
