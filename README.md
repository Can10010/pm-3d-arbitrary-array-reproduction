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

* `PM.m`
  
基于 **传播子构造 + 任意三维阵列几何 + 行置换矩阵重排（row permutation）** 的联合角度估计脚本，输出 DOA / DOD 的二维散点图 $(\theta,\phi)$。 

---

## 方法简介（简要）

该实现主要包括以下步骤（对应论文第 3 节算法流程 Step 1–4）：

1. 构建匹配滤波输出的 MIMO 雷达数据模型 $X=AB+N$，其中 $A=A_R\odot A_T$（Khatri–Rao 结构）
2. 由样本协方差 $\hat R_X=XX^H/L$ 构造传播子：将 $\hat R_X$ 分为 $G$（前 $K$ 列）与 $H$（其余列），计算 $\hat P_c$，并拼接 $P=[I;\hat P_c]$
3. 将 $P$ 按接收单元分块 $P_1,\dots,P_N$，利用相邻分块的旋转不变关系递推相位，构造矩阵 $G(\theta_r,\phi_r)$
4. 对 $P$ 左乘行置换矩阵 $C$，用同一 $\hat A_0$ 重复相同过程，得到 2D-DOD $(\theta_t,\phi_t)$。


---

## 参数说明（可直接修改）

在主脚本开头可调整以下参数：

* `M`：发射阵元数（Tx）
* `N`：接收阵元数（Rx）
* `K`：目标数
* `L`：快拍数（snapshots）
* `SNR`：信噪比（dB）
* `lambda`：波长（本仓库示例常取 `lambda = 1` 归一化）



---

## 仿真结果示例

下图展示一组联合角度估计结果，其中黑色星号为估计值，红色叉号为真实值：

<img width="711" height="332" alt="Figure_11" src="https://github.com/user-attachments/assets/12d1b92a-40cb-41c1-8016-65d268959836" />


代码中阵列几何由随机方式生成。为保证结果可复现，建议使用固定随机种子，例如：

```matlab
rng(2026);   % 固定几何与随机过程，便于复现实验图
```

若希望每次运行生成不同几何，可使用：

```matlab
rng('shuffle');
```
--- 
## 依赖说明 
**本仓库复现代码涉及两个外部依赖函数（均不随仓库分发），请自行获取并加入 MATLAB 路径。** 
### 1) Khatri-Rao 积：khatrirao.m 
本代码中使用了 Khatri-Rao 积运算，依赖 MATLAB Tensor Toolbox 中的函数 khatrirao.m。 

源码及许可证请见： http://www.tensortoolbox.org/




## 声明

* 本代码仅用于**学习、研究与算法复现**
* 若用于学术研究或工程应用，请务必引用原论文 
* 欢迎交流与指正实现中的问题

