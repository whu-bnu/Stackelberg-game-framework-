%multi-LP
function [best_p, best_q, max_U]=Multi_LP(U_L,U_F)
%U_L=[2 0 0;1 0 0];
%U_F=[0 2 5;0 -1 -4];
[m,n]=size(U_L);

pay_D=sdpvar(n,1);
out_p=zeros(m,n);
out_U=zeros(1,n);
%目标函数
for i=1:n
p=sdpvar(m,1,'full');
pay_D(i)=-p'*U_L(:,i);
c1=[sum(p)==1];
c2=[];
for j=1:n
    if j~=i
    c2=c2+[p'*U_F(:,i)>=p'*U_F(:,j)];
    end
end
c3=[p>=0];
Constraints=c1+c2+c3;
options=sdpsettings('solver','cplex','verbose',0,'savesolveroutput',1); %求解器可用cplex或gurobi,但是两个求解器得到的R的数据结构不完全一样
Re=solvesdp(Constraints,pay_D(i),options);
if Re.problem==0
    out_p(:,i)=double(p);
    out_U(i)=double(pay_D(i));
else
    disp(Re.info);
    %disp('此博弈无领导者最优混合策略');
end
end
[max_U,best_p_ind]=max(-out_U);
best_p=out_p(:,best_p_ind);
best_q=zeros(n,1);
best_q(best_p_ind)=1;
