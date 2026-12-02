function xnext = rk4_step(x,tau,G,p,t,dt)
k1 = spacecraft_dynamics(x,tau,G,p,t);
k2 = spacecraft_dynamics(x+0.5*dt*k1,tau,G,p,t+0.5*dt);
k3 = spacecraft_dynamics(x+0.5*dt*k2,tau,G,p,t+0.5*dt);
k4 = spacecraft_dynamics(x+dt*k3,tau,G,p,t+dt);
xnext = x+(dt/6)*(k1+2*k2+2*k3+k4);
xnext(1:4) = quat_ops("normalize",xnext(1:4));
end
