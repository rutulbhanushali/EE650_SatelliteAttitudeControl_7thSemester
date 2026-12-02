function [tau,achieved,info] = allocate_wheels(body_torque,G,p,healthy,h,t,geometry)
healthy = healthy(:)';
tau = zeros(4,1);
if isempty(healthy)
    achieved = zeros(3,1);
    info.feasible = false;
    info.saturated = [];
    info.tracking_error = body_torque;
    return
end
Gh = G(:,healthy);
n = zeros(4,1);
if numel(healthy)==4
    n = geometry.null_vector;
end
eta = 0;
if numel(healthy)==4 && p.use_momentum_management
    eta = eta-p.momentum_gain*(n'*h);
end
if numel(healthy)==4 && p.use_diagnostic_probe
    eta = eta+p.probe_amplitude*sin(2*pi*p.probe_frequency*t);
end
target = -pinv(Gh)*body_torque;
if numel(healthy)==4
    target = target+n(healthy)*eta;
end
lower = -p.tau_max*ones(numel(healthy),1);
upper = p.tau_max*ones(numel(healthy),1);
lower = max(lower,(-p.h_max-h(healthy))/p.Ts);
upper = min(upper,(p.h_max-h(healthy))/p.Ts);
lower = max(lower,-p.tau_max);
upper = min(upper,p.tau_max);
if any(lower>upper)
    error("Momentum state is outside the admissible wheel-momentum set.")
end
[tau_free,qp] = bounded_allocation(Gh,body_torque,target,lower,upper,p);
tau(healthy) = tau_free;
achieved = -G*tau;
info.feasible = qp.feasible;
info.saturated = healthy(abs(tau_free)>=p.tau_max-1e-9);
info.tracking_error = body_torque-achieved;
info.null_target = eta;
info.qp_cost = qp.cost;
info.lower = lower;
info.upper = upper;
end
