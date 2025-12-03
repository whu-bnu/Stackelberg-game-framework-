function w = link2adj(a)
% 网络三元组转邻接矩阵
if ~all(all(a))
    a(:,1:2) = a(:,1:2) + 1;
end
a(:,3) = 1;
w = spconvert(a);
n = length(w);  % 节点数
w(n,n) = 0;
w = w - diag(diag(w));
w = spones(w + w');  % 邻接矩阵