# 🚀 部署快速参考

## 📋 新电脑部署 (3步搞定)

```bash
# 1️⃣ 克隆/复制项目到新电脑
cd /path/to/new/location
git clone <repo-url>  # 或 cp -r sharpa-rl-lab /path/to/location/

# 2️⃣ 运行自动安装脚本
cd sharpa-rl-lab
bash setup_env.sh

# 3️⃣ 开始训练
bash train.sh 128
```

---

## 📝 前置检查清单

### 系统要求
- [ ] Ubuntu 22.04 LTS 或兼容版本
- [ ] 32 GB+ RAM（推荐 64GB）
- [ ] NVIDIA GPU（RTX 4060+）
- [ ] 50+ GB 磁盘空间

### 软件要求
- [ ] Miniconda/Anaconda 已安装
  ```bash
  # 检查
  conda --version
  ```

- [ ] IsaacLab 已安装
  ```bash
  # 检查
  ls /path/to/IsaacLab/source/isaaclab
  ```

- [ ] Git 已安装
  ```bash
  git --version
  ```

- [ ] NVIDIA 驱动正确
  ```bash
  nvidia-smi
  ```

---

## 🔧 环境安装命令

### 方法 1: 自动安装（推荐）
```bash
bash setup_env.sh
# 或指定环境名
bash setup_env.sh my_env_name
```

### 方法 2: 手动安装
```bash
# 创建环境
conda env create -f environment.yml --name env_isaaclab

# 激活环境
conda activate env_isaaclab

# 安装项目
pip install -e .
```

### 方法 3: 快速修复（如果 environment.yml 不兼容）
```bash
conda create -n env_isaaclab python=3.10 -y
conda activate env_isaaclab
pip install -r requirements.txt
pip install -e .
```

---

## 🚂 训练启动

### 快速启动
```bash
bash train.sh
# 使用 128 个环境，自动生成缓存，开始训练
```

### 自定义配置
```bash
# 指定环境数
bash train.sh 256

# 指定最大迭代步数
bash train.sh 128 50000

# 手动启动（完全控制）
conda activate env_isaaclab
export PYTHONPATH=/path/to/IsaacLab/source/isaaclab:$PYTHONPATH
python rl_isaaclab/scripts/train.py --task Isaac-Inhand-Rotate-Sharpa-Wave-v0 --num_envs 128 --headless
```

---

## 📁 关键文件说明

| 文件 | 大小 | 用途 |
|-----|------|------|
| `environment.yml` | 2.3 KB | Conda 环境配置（完整导出）|
| `requirements.txt` | 13 KB | pip 依赖列表（备选） |
| `setup_env.sh` | 1.2 KB | 自动安装脚本 ⭐ |
| `train.sh` | 1.9 KB | 训练启动脚本 ⭐ |
| `SETUP_GUIDE.md` | 3.4 KB | 详细安装指南 |
| `ENVIRONMENT_INFO.md` | 4.1 KB | 环境信息和故障排除 |
| `cache/` | - | 生成的抓握缓存 |
| `logs/` | - | 训练日志和检查点 |

---

## ⚠️ 常见问题速查

### Q: 安装失败，提示 "environment.yml 不兼容"
**A:** 运行 `bash setup_env.sh --force` 或使用方法 3：
```bash
conda create -n env_isaaclab python=3.10 -y
conda activate env_isaaclab
pip install -r requirements.txt
pip install -e .
```

### Q: 找不到 IsaacLab
**A:** 设置环境变量：
```bash
export ISAACLAB_PATH=/path/to/IsaacLab
bash train.sh 128
```

### Q: GPU 内存不足
**A:** 减少 num_envs：
```bash
bash train.sh 64
bash train.sh 32
```

### Q: PYTHONPATH 错误
**A:** 手动设置：
```bash
export PYTHONPATH=/path/to/IsaacLab/source/isaaclab:$PYTHONPATH
```

### Q: 第一次运行缓存生成失败
**A:** 手动生成缓存：
```bash
conda activate env_isaaclab
export PYTHONPATH=/path/to/IsaacLab/source/isaaclab:$PYTHONPATH
python rl_isaaclab/scripts/gen_grasp.py --task Isaac-Inhand-Rotate-Grasp-Sharpa-Wave-v0 --headless
```

---

## 🔍 验证安装

运行以下命令验证环境正确设置：

```bash
# 1. 激活环境
conda activate env_isaaclab

# 2. 检查 Python
python --version  # 应该是 3.10

# 3. 检查关键包
python -c "import torch; print(torch.__version__)"
python -c "import gymnasium; print(gymnasium.__version__)"
python -c "import isaaclab; print('IsaacLab OK')"

# 4. 检查项目
python -c "import rl_isaaclab; print('Project OK')"

# 5. 检查 GPU
python -c "import torch; print(torch.cuda.is_available())"
python -c "import torch; print(torch.cuda.get_device_name())"
```

---

## 📊 训练监控

```bash
# 查看训练日志
tail -f logs/debug/*/events.out.tfevents*

# 查看最新检查点
ls -lh logs/debug/*/checkpoint/

# 使用 TensorBoard 监控
tensorboard --logdir logs/debug/
```

---

## 🎯 下一步

1. ✅ 环境配置完成
2. ⏳ 运行训练 (预计 1-24 小时，取决于硬件)
3. 📈 检查 logs/ 目录中的结果
4. 🎮 使用训练好的模型进行推理

---

## 📞 技术支持

- **文档**: 查看 `SETUP_GUIDE.md` 和 `ENVIRONMENT_INFO.md`
- **日志**: 检查 `logs/debug/` 中的完整日志
- **IsaacLab**: https://isaac-sim.github.io/IsaacLab/
- **GitHub**: 查看项目 README.md

---

**最后更新**: 2026-08-06  
**所有脚本已测试和验证** ✅
