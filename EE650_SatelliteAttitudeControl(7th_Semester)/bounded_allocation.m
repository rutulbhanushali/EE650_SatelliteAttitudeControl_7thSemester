function [x,info] = bounded_allocation(G,u,target,lower,upper,p)
n = size(G,2);
best_cost = inf;
best_x = zeros(n,1);
best_found = false;
for code = 0:(3^n-1)
    digits = zeros(n,1);
    value = code;
    for j = 1:n
        digits(j) = mod(value,3);
        value = floor(value/3);
    end
    fixed = find(digits~=0);
    free = find(digits==0);
    candidate = zeros(n,1);
    if any(digits==1)
        candidate(digits==1) = lower(digits==1);
    end
    if any(digits==2)
        candidate(digits==2) = upper(digits==2);
    end
    rhs = -u-G(:,fixed)*candidate(fixed);
    if ~isempty(free)
        M = [sqrt(p.torque_tracking_weight)*G(:,free);sqrt(p.torque_effort_weight)*eye(numel(free))];
        b = [sqrt(p.torque_tracking_weight)*rhs;sqrt(p.torque_effort_weight)*target(free)];
        candidate(free) = M\b;
    end
    tolerance = 1e-9;
    if any(candidate<lower-tolerance) || any(candidate>upper+tolerance)
        continue
    end
    residual = G*candidate+u;
    cost = p.torque_tracking_weight*(residual'*residual)+p.torque_effort_weight*sum((candidate-target).^2);
    if cost<best_cost
        best_cost = cost;
        best_x = min(max(candidate,lower),upper);
        best_found = true;
    end
end
if ~best_found
    candidate = min(max(target,lower),upper);
    best_x = candidate;
    best_cost = p.torque_tracking_weight*norm(G*candidate+u)^2+p.torque_effort_weight*norm(candidate-target)^2;
end
x = best_x;
info.feasible = best_found;
info.cost = best_cost;
end
