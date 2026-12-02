function out = run_scenario(p,controller,G,mode)
N = round(p.duration/p.Ts)+1;
time = (0:N-1)'*p.Ts;
x = [1;zeros(3,1);zeros(3,1);zeros(4,1)];
xhat = zeros(6,1);
P = controller.P;
previous_wref = zeros(3,1);
previous_wdotref = zeros(3,1);
fdi = struct("previous_speed",[],"residual_history",zeros(4,0),"alarm_count",zeros(4,1),"detected",false,"isolated_wheel",0,"detection_time",NaN);
healthy = 1:4;
if ~mode.reconfigure
    healthy = 1:4;
end
out.quaternion = zeros(N,4);
out.rate = zeros(N,3);
out.wheel_momentum = zeros(N,4);
out.wheel_speed = zeros(N,4);
out.wheel_torque_command = zeros(N,4);
out.wheel_torque_actual = zeros(N,4);
out.body_torque_command = zeros(N,3);
out.body_torque_achieved = zeros(N,3);
out.attitude_error = zeros(N,1);
out.reference_quaternion = zeros(N,4);
out.fdi_rms = zeros(N,4);
out.fault_detected = zeros(N,1);
out.isolated_wheel = zeros(N,1);
out.saturation_count = zeros(N,1);
out.estimator_state = zeros(N,6);
for k = 1:N
    t = time(k);
    q = x(1:4);
    w = x(5:7);
    h = x(8:11);
    omega = h./p.Iw;
    [qref,wref,wdotref] = reference_profile(t,p);
    measured_omega = omega+p.sensor_wheel_speed_std*randn(4,1);
    if ~isempty(fdi.previous_speed)
        estimated_wheel_torque = p.Iw_model.*(measured_omega-fdi.previous_speed)/p.Ts;
        estimated_body_torque = -G*estimated_wheel_torque;
        reference_compensation = p.J_design*previous_wdotref+cross(previous_wref,p.J_design*previous_wref);
        xhat = controller.A*xhat+controller.B*(estimated_body_torque-reference_compensation);
    end
    qerr = quat_ops("error",qref,q);
    measurement = [qerr(2:4)+p.sensor_quaternion_std*randn(3,1);w-wref+p.sensor_rate_std*randn(3,1)];
    innovation = measurement-controller.C*xhat;
    xhat = xhat+controller.L*innovation;
    xerror = xhat;
    torque_command = -controller.K*xerror;
    if p.reference_rate_feedforward
        torque_command = torque_command+p.J_design*wdotref+cross(wref,p.J_design*wref);
    end
    if mode.reconfigure && fdi.detected
        healthy = setdiff(1:4,fdi.isolated_wheel);
    end
    [wheel_command,body_achieved,allocation] = allocate_wheels(torque_command,G,p,healthy,h,t,geometry_from_G(G));
    actual = fault_model(wheel_command,mode,p,t);
    [fdi,diag] = fdi_update(fdi,measured_omega,wheel_command,p,t);
    if k<N
        dt = p.Ts/p.integration_substeps;
        for sub = 1:p.integration_substeps
            x = rk4_step(x,actual,G,p,t+(sub-1)*dt,dt);
        end
    end
    out.quaternion(k,:) = q';
    out.rate(k,:) = w';
    out.wheel_momentum(k,:) = h';
    out.wheel_speed(k,:) = omega';
    out.wheel_torque_command(k,:) = wheel_command';
    out.wheel_torque_actual(k,:) = actual';
    out.body_torque_command(k,:) = torque_command';
    out.body_torque_achieved(k,:) = body_achieved';
    out.attitude_error(k) = quat_ops("angle",qerr);
    out.reference_quaternion(k,:) = qref';
    out.fdi_rms(k,:) = diag.rms';
    out.fault_detected(k) = fdi.detected;
    out.isolated_wheel(k) = fdi.isolated_wheel;
    out.saturation_count(k) = numel(allocation.saturated);
    out.estimator_state(k,:) = xhat';
    previous_wref = wref;
    previous_wdotref = wdotref;
end
out.time = time;
out.mode = mode;
out.detection_time = fdi.detection_time;
out.isolated_wheel = fdi.isolated_wheel;
out.fault_time = p.fault_time;
out.steady_state_covariance = P;
end

function geometry = geometry_from_G(G)
[~,~,V] = svd(G);
geometry.null_vector = V(:,end)/norm(V(:,end));
end
