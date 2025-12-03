function [sigma,num_active_nodes] = LTM(w, seeds, w_uv, th)

n = size(w,1);
% 1、初始化种子节点，然后激活种子节点作为初始激活集合。
% actived = zeros(1,n); % 所有激活态节点
% actived(seeds) = 1; %n个节点，被激活位置为1，其余为0
% active_term = actived;  % 本轮具有激活能力的节点

active_nodes = seeds;  % 所有激活态节点
active_term = seeds;  % 本轮具有激活能力的节点

while isempty(active_term)==0  % 4、重复23步骤，直至没有可激活的节点。
    % 2、寻找尚未被激活且有激活节点作为邻居节点的节点，放入备选节点集合。
    % unactive_nei = w(active_term==1,:);
    % beixuan = sum(unactive_nei,1);
    % beixuan(beixuan~=0) = 1;
    % beixuan(actived==1) = 0; % 找邻居中未激活的节点

    unactive_nei = w(active_term,:);
    beixuan = sum(unactive_nei,1);
    beixuan(beixuan~=0) = 1;
    beixuan(active_nodes) = 0; % 找邻居中未激活的节点
    beixuan_nodes = find(beixuan==1);
    % 3、依次对备选节点集合中的节点计算激活概率，然后尝试激活，被激活的节点将被放进激活集合。
    p = sum(w_uv(active_nodes,beixuan_nodes),1);
    active_term = beixuan_nodes(p>=th(beixuan_nodes));
    active_nodes = [active_nodes, active_term];
end

num_active_nodes = length(active_nodes);
sigma = num_active_nodes/n;