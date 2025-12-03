function u = payoff_LTM(w,X,Y,w_uv,th)
% 输入 w 网络邻接矩阵
%      X 攻击节点集，攻击方挑选的种子节点；
%      Y 防守节点集，不具备首轮传播能力

% 输出 u 收益

seeds = setdiff(X,intersect(X,Y)); % 有效种子
[sigma,num_active_nodes] = LTM(w, seeds, w_uv, th);

u = sigma;


