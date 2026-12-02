function tau = disturbance_torque(t,p)
tau = p.disturbance_amplitude*[sin(2*pi*p.disturbance_frequency*t); cos(2*pi*p.disturbance_frequency*t); 0.6*sin(2*pi*0.5*p.disturbance_frequency*t)];
end
