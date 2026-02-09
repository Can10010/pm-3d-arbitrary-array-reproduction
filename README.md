# Propagator Method (PM) for Joint 2D-DOD & 2D-DOA with Arbitrary Arrays (Reproduction)

本仓库为 **传播子法（Propagator Method, PM）在双基地 MIMO 雷达联合 2D-DOD/2D-DOA（四维角）估计问题中的复现实现**，
基于公开论文的算法推导，使用 MATLAB 进行独立实现与仿真验证。 

---

## 参考论文

Chen Chen, Xiaofei Zhang
**A low-complexity joint 2D-DOD and 2D-DOA estimation algorithm for MIMO radar with arbitrary arrays**
*International Journal of Electronics*, vol. 100, no. 10, pp. 1455–1469, 2013
Published online: 10 Dec 2012
DOI: **10.1080/00207217.2012.743094** 

> 本代码并非作者官方代码，而是基于论文描述的独立复现，仅用于学习与研究目的。 

---

## 仓库内容

* `PM_3D_ArbitraryArray.m`（以你仓库实际文件名为准）
  基于 **传播子构造 + 任意三维阵列几何 + 行置换矩阵重排（row permutation）** 的联合角度估计脚本，输出 DOA / DOD 的二维散点图（θ–φ）。 

---

## 方法简介（简要）

该实现主要包括以下步骤（对应论文第 3 节算法流程 Step 1–4）：

1. 构建匹配滤波输出的 MIMO 雷达数据模型 (X = AB + N)，其中 (A = A_R \odot A_T)（Khatri–Rao 结构） 
2. 由样本协方差 (\hat R_X = XX^H/L) 构造传播子：将 (\hat R_X) 分为 (G)（前 K 列）与 (H)（其余列），计算 (\hat P_c)，并拼接 (P = [I; \hat P_c]) 
3. 将 (P) 按接收阵元分块 (P_1,\dots,P_N)，利用相邻分块的旋转不变关系递推相位，构造矩阵 (G) 后对每个目标做 LS，得到 **2D-DOA（(\theta_r,\phi_r)）** 
4. 对 (P) 左乘行置换矩阵 (C)（论文式(20)：(P_T = CP)），用同一 (\hat A^0) 重复相同过程，得到 **2D-DOD（(\theta_t,\phi_t)）** 

---

## 参数说明（可直接修改）

在主脚本开头可调整以下参数：

* `M`：发射阵元数（Tx）
* `N`：接收阵元数（Rx）
* `K`：目标数
* `L`：快拍数（snapshots）
* `SNR`：信噪比（dB）
* `lambda`：波长（本仓库示例常取 `lambda = 1` 归一化）

### 阵列几何（极简随机版）

为便于快速复现，本仓库采用最简几何（坐标落在半波长范围内）：

```matlab
dmax = lambda/2;
loc_t = dmax*rand(M,3);   loc_r = dmax*rand(N,3);
```

---

## 关于 K 的复现现象（K=2 与 K=3）

论文仿真部分明确采用 **K=2** 的两目标设置，并在 **M=N=8**、**SNR=10 dB**、**L=100** 等条件下展示散点结果（Figure 1/2），并在 **L=200, K=2** 条件下给出 RMSE 对比（Figure 3）。 

在本仓库复现过程中观察到：

* 当 **M=N=8, K=2**（对齐论文仿真设置）时，通常 **SNR≈10 dB** 即可稳定得到正确的 DOA/DOD 散点聚类（与论文图示一致）。 
* 当仅将目标数增至 **K=3**（其余流程不变）时，算法门限与数值敏感性通常会明显增强，需要更高 SNR 才能稳定（论文未对 K>2 给出对应图示或参数讨论）。 

> 论文 Remark B 提到：若 K 未知，可对接收信号矩阵 X 的前 M 行做 SVD 来估计 K。 

---

## 仿真结果示例

下图展示一组联合角度估计结果，其中黑色星号为估计值，红色叉号为真实值：

<img width="700" height="300" alt="Figure_1" src="https://github.com/user-attachments/assets/df9a0a51-0c41-4dda-a2a1-9c9c26cfff95" />


（如需复现该结果，可直接运行主脚本）

---

## 依赖说明

**本仓库复现代码涉及外部依赖函数（如不随仓库分发，请自行获取并加入 MATLAB 路径）。**

### 1) Khatri–Rao 积：`khatriRao.m`

代码中使用 Khatri–Rao 积来构造 MIMO 阵列流形（论文式(3a)/(3b)中的 (\odot) 结构）。 

---

## 声明

* 本代码仅用于**学习、研究与算法复现**
* 若用于学术研究或工程应用，请务必引用原论文 
* 欢迎交流与指正实现中的问题

