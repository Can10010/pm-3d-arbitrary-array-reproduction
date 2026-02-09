%% PM (propagator) — 3D Array 
clc; clear; close all;

%% 参数与真值（对齐：M=8, N=8, K=2）
M = 8; N = 8; K = 2; item = 1000; SNR = 10; L = 100;
lambda = 1;               % 波长
% DOD: (t, phi_t) ; DOA: (r, phi_r)
theta_t = [10 50];    phi_t = [20 100];
theta_r = [40 70];    phi_r = [-45 50];
K = numel(theta_r);

dmax = lambda/2;
rng(2026);                 % 几何 + 噪声都可复现

loc_t = zeros(M,3);
for m = 2:M
    v = randn(1,3); v = v/norm(v);
    loc_t(m,:) = loc_t(m-1,:) + dmax*v;   % 每步 = λ/2
end

loc_r = zeros(N,3);
for n = 2:N
    v = randn(1,3); v = v/norm(v);
    loc_r(n,:) = loc_r(n-1,:) + dmax*v;
end

xt = loc_t(:,1); yt = loc_t(:,2); zt = loc_t(:,3);
xr = loc_r(:,1); yr = loc_r(:,2); zr = loc_r(:,3);

m_r = cosd(phi_r) .* sind(theta_r); n_r = sind(phi_r) .* sind(theta_r); l_r = cosd(theta_r);
m_t = cosd(phi_t) .* sind(theta_t); n_t = sind(phi_t) .* sind(theta_t); l_t = cosd(theta_t);

Ar = exp(-1j*2*pi * (xr*m_r + yr*n_r + zr*l_r)/lambda);
At = exp(-1j*2*pi * (xt*m_t + yt*n_t + zt*l_t)/lambda);

%% 结果缓存
theta_r_est = zeros(item,K); phi_r_est = zeros(item,K);
theta_t_est = zeros(item,K); phi_t_est = zeros(item,K);

%% 创建两个子图：DOA 与 DOD
figure('Position', [100, 100, 1100, 450]);

subplot(1,2,1); hold on; grid on;
title('DOA (接收角) 散点图');
xlabel('\theta_r (°)'); ylabel('\phi_r (°)');

subplot(1,2,2); hold on; grid on;
title('DOD (发射角) 散点图');
xlabel('\theta_t (°)'); ylabel('\phi_t (°)');

%% Monte Carlo
for item_num = 1:item
    disp(['SNR = ',num2str(SNR),' dB, ',num2str(item_num), ' # try : ']);
    
	A = khatriRao(Ar,At);
	S = randn(K,L)+j*randn(K,L);
	X = awgn(A*S,SNR,'measured','dB');
	
    % 传播子
    Rx = (X*X')/L;
    G = Rx(:,1:K); H = Rx(:,K+1:end);
    Pc = (H' * G) / (G' * G);
    P  = [eye(K); Pc];

    % 接收分块
    Pblk = cell(N,1);
    for n=1:N, Pblk{n} = P((n-1)*M+1:n*M,:); end
    [A0_hat,D1] = eig(pinv(Pblk{1})*Pblk{2});

    % 递推相位
    c_rx_beta = zeros(N-2,K);
    for n=2:N-1
        An  = Pblk{n}  * A0_hat;
        An1 = Pblk{n+1}* A0_hat;
        Dn  = pinv(An) * An1;
        c_rx_beta(n-1,:) = -angle(diag(Dn)).' * lambda/(2*pi);
    end
    c_rx = [-angle(diag(D1)).' * lambda/(2*pi); c_rx_beta];

    %% 接收角度估计
    Pr = diff(loc_r);  % 接收阵元位置差
    dir_cosines_r = (Pr \ c_rx).';
    phi_r_est(item_num, :) = atan2d(dir_cosines_r(:,2), dir_cosines_r(:,1));
    theta_r_est(item_num, :) = atan2d(sqrt(dir_cosines_r(:,1).^2 + dir_cosines_r(:,2).^2), dir_cosines_r(:,3));

	% 发射角度：行置换 PT = C*P
	PTblk = cell(M,1);
	for i = 1:M
		PTblk{i} = P(i:M:end , :);   % 取出与第 i 个发射阵元对应的 N 行
	end

    c_tx = zeros(M-1,K);
    for i=1:M-1
        Ai  = PTblk{i}  * A0_hat;
        Ai1 = PTblk{i+1}* A0_hat;
        Di  = pinv(Ai) * Ai1;
        c_tx(i,:) = -angle(diag(Di)).' * lambda/(2*pi);
    end
    
    %% 发射角度估计
    Pt = diff(loc_t);  % 发射阵元位置差
    dir_cosines_t = (Pt \ c_tx).';
    phi_t_est(item_num, :) = atan2d(dir_cosines_t(:,2), dir_cosines_t(:,1));
    theta_t_est(item_num, :) = atan2d(sqrt(dir_cosines_t(:,1).^2 + dir_cosines_t(:,2).^2), dir_cosines_t(:,3));
    
	% ===== DOA 散点（接收）=====
	subplot(1,2,1);
	plot(theta_r_est(item_num,:), phi_r_est(item_num,:), 'k*'); hold on;

	% ===== DOD 散点（发射）=====
	subplot(1,2,2);
	plot(theta_t_est(item_num,:), phi_t_est(item_num,:), 'k*'); hold on;
end

%% 在两个子图中添加真值点和图例（分别对应）
subplot(1,2,1);
H1(1) = plot(theta_r_est(end,:), phi_r_est(end,:), 'k*'); hold on;
H1(2) = plot(theta_r, phi_r, 'rx', 'markersize', 12, 'LineWidth', 2);
legend([H1(1), H1(2)], 'Estimated', 'True', 'Location', 'best');

subplot(1,2,2);
H2(1) = plot(theta_t_est(end,:), phi_t_est(end,:), 'k*'); hold on;
H2(2) = plot(theta_t, phi_t, 'rx', 'markersize', 12, 'LineWidth', 2);
legend([H2(1), H2(2)], 'Estimated', 'True', 'Location', 'best');
