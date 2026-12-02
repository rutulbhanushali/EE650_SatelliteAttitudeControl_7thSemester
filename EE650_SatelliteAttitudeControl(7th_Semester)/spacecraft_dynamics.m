function dx = spacecraft_dynamics(x,tau_actual,G,p,t)
q = x(1:4);
w = x(5:7);
h = x(8:11);
H = p.J*w+G*h;
wdot = p.J\(-cross(w,H)+disturbance_torque(t,p)-G*tau_actual);
qdot = quat_ops("derivative",q,w);
hdot = tau_actual;
dx = [qdot;wdot;hdot];
end
