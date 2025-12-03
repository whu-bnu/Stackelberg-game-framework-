clc;clear;close all;
% 加载网络
a=[1,2;1,3;1,4;1,5;1,6;1,9;1,10;4,5;2,3;2,8;2,9;3,7];
w = link2adj(a);
n = size(w,1)
e = sum(sum(w))/2
G  = graph(w);
%figure
%plot(G)
%%
% 攻防博弈模型
% 参数
randomsize = 5;  % 随机策略重复次数
theta_a0 = 0.01:0.01:0.1; % 预算约束参数 
theta_d0 = 0.01:0.01:0.1; % 预算约束参数

ta_len = length(theta_a0); td_len = length(theta_d0);
ua11_all = zeros(ta_len,td_len); ua12_all = zeros(ta_len,td_len); 
ua21_all = zeros(ta_len,td_len); ua22_all = zeros(ta_len,td_len);
ud11_all = zeros(ta_len,td_len); ud12_all = zeros(ta_len,td_len); 
ud21_all = zeros(ta_len,td_len); ud22_all = zeros(ta_len,td_len);timeall=[];
p_all = zeros(ta_len,td_len); q_all = zeros(ta_len,td_len);
%th = rand(1,n);
%th=0.5*ones(1,n);
th=degree(G)'/max(degree(G));
w_uv = LTM_pre(w);
row = 0;
for theta_a = theta_a0
    theta_a
    col = 0; row = row +1;
    % 攻方资源和策略
    na = round(n*theta_a);
    TAS = degreeh(w,na);
    RAS_all = cell(randomsize,1);  %随机攻击策略，重复randomsize次
    for i = 1:randomsize
        RAS_all{i} = randperm(n,na);
    end

    for theta_d = theta_d0
        theta_d
        tic
        col = col+1;
        % 防守资源和策略
        nd = round(n*theta_d);
        TDS = degreeh(w,nd);
        RDS_all = cell(randomsize,1);  %随机防守策略，重复randomsize次
        for i = 1:randomsize
            RDS_all{i} = randperm(n,nd);
        end

        % 平均收益矩阵 攻
        ua11_all(row,col) = payoff_LTM(w,TAS,TDS,w_uv,th); % TAS TDS
        ua12 = []; % TAS RDS
        ua21 = []; % RAS TDS
        ua22 = []; % RAS RDS
        for i = 1:randomsize  % 多次随机
            ua12_i = payoff_LTM(w,RAS_all{i},TDS,w_uv,th);
            ua21_i = payoff_LTM(w,TAS,RDS_all{i},w_uv,th);
            ua22_i = payoff_LTM(w,RAS_all{i},RDS_all{i},w_uv,th);
            ua12 = [ua12,ua12_i]; ua21 = [ua21,ua21_i]; ua22 = [ua22,ua22_i];
        end
        ua12_all(row,col) = mean(ua12); ua21_all(row,col) = mean(ua21); ua22_all(row,col) = mean(ua22);
        
        % 平均收益矩阵 守
        ud11_all(row,col) = get_ud(w,TAS,TDS,w_uv,th); % TAS TDS
        ud12 = []; % TAS RDS
        ud21 = []; % RAS TDS
        ud22 = []; % RAS RDS
        for i = 1:randomsize  % 多次随机
            ud12_i = get_ud(w,RAS_all{i},TDS,w_uv,th);
            ud21_i = get_ud(w,TAS,RDS_all{i},w_uv,th);
            ud22_i = get_ud(w,RAS_all{i},RDS_all{i},w_uv,th);
            ud12 = [ud12,ud12_i]; ud21 = [ud21,ud21_i]; ud22 = [ud22,ud22_i];
        end
        ud12_all(row,col) = mean(ud12); ud21_all(row,col) = mean(ud21); ud22_all(row,col) = mean(ud22);
    
    ud_ave = [ud11_all(row,col),ud12_all(row,col);ud21_all(row,col),ud22_all(row,col)];
    ua_ave = [ua11_all(row,col),ua12_all(row,col);ua21_all(row,col),ua22_all(row,col)];
    [p, q, ~] = Multi_LP(ud_ave,ua_ave);
    p_all(row,col) = p(1); q_all(row,col) = q(1);
        
    toc
    timeall=[timeall,toc];
    t = [theta_a,theta_d,toc]
    end

    
end

ua_ave= [ua11_all;ua12_all;ua21_all;ua22_all]
ud_ave= [ud11_all;ud12_all;ud21_all;ud22_all]
p_all
q_all

%% 节点分类
%pcds = p_all;pcas = q_all;  %defender-leader
% pcas = p_all;pcds = q_all;  %attacker-leader
% vd = union(TDS(1:floor(pcds*length(TDS))),RDS_all{1}(1:floor((1-pcds)*length(RDS_all{1}))));
% va = union(TAS(1:floor(pcas*length(TAS))),RAS_all{1}(1:floor((1-pcas)*length(RAS_all{1}))));
% fb = intersect(va,vd);
% ao = setdiff(va,fb)';
% do = setdiff(vd,fb)';
% db = setdiff([1:n],union(va,vd))';
% fb = fb'

