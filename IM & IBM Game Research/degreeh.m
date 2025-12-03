function seeds = degreeh(w,k)
% 依据度中心性选k个种子
% w邻接矩阵，k种子个数
dc=full(sum(w,1));
[~,dc_index] = sort(dc,'descend');
seeds = dc_index(1:k);