# PM (Propagator) 3D Arbitrary Arrays — Joint 2D-DOD & 2D-DOA Estimation (复现代码)

本仓库为论文 **“A low-complexity joint 2D-DOD and 2D-DOA estimation algorithm for MIMO radar with arbitrary arrays”** 的 Matlab 复现与实验脚本（propagator method / PM）。
代码实现了在 **双基地 MIMO 雷达**场景下，利用传播子与矩阵重排（行置换）实现 **联合 2D-DOD（发射角）与 2D-DOA（接收角）估计**，并以散点图形式展示 Monte Carlo 结果。

> 说明：本仓库以“能跑、能复现论文设定并验证结论”为目标，未对算法做额外工程优化；代码结构尽量保持直观与可读。

---

## 主要功能

- 支持任意（arbitrary）三维阵列几何的 Tx/Rx 阵列
- 基于传播子（Propagator）构造 `P = [I; Pc]`
- Rx 侧按接收阵元分块递推相位，LS 解方向余弦得到 DOA（θ_r, φ_r）
- Tx 侧通过**行置换矩阵思想**（`P_T = C P`）重排后同样递推，LS 解方向余弦得到 DOD（θ_t, φ_t）
- Monte Carlo 多次试验，输出 DOA / DOD 的二维散点图（θ-φ）

---

## 运行环境

- MATLAB R2016b+（脚本末尾本地函数可用时；若没有使用本地函数，可更低版本）
- 需要函数：
  - `khatriRao`（若你的 MATLAB 没有此函数，可用自定义实现替换）

---

## 快速开始

1. 打开 MATLAB，进入本仓库目录  
2. 运行主脚本（例如：`pm_propagator_3d.m`，以你仓库里的文件名为准）
3. 观察输出图：
   - 左图：DOA (接收角) (θ_r vs φ_r)
   - 右图：DOD (发射角) (θ_t vs φ_t)

---

## 关键参数说明

脚本开头可直接修改：

- `M, N`：Tx/Rx 阵元数
- `K`：目标数
- `L`：快拍数（snapshots）
- `SNR`：信噪比（dB）
- `lambda`：波长（本仓库实验默认 `lambda = 1` 归一化）

