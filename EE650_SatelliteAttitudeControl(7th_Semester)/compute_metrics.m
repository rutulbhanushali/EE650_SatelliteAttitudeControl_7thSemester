function m = compute_metrics(out,p)
angle_deg = rad2deg(out.attitude_error);
post = out.time>=p.fault_time;
m.peak_attitude_error_deg = max(angle_deg);
m.rms_attitude_error_deg = sqrt(mean(angle_deg.^2));
if any(post)
    m.postfault_rms_attitude_error_deg = sqrt(mean(angle_deg(post).^2));
else
    m.postfault_rms_attitude_error_deg = NaN;
end
m.max_wheel_torque_Nm = max(abs(out.wheel_torque_actual),[],"all");
m.max_wheel_momentum_Nms = max(abs(out.wheel_momentum),[],"all");
m.torque_saturation_fraction = mean(abs(out.wheel_torque_command)>=p.tau_max-1e-9,"all");
m.detection_time_s = out.detection_time;
if isnan(out.detection_time)
    m.detection_delay_s = NaN;
else
    m.detection_delay_s = out.detection_time-p.fault_time;
end
m.isolated_wheel = out.isolated_wheel;
m.fault_type = string(out.mode.fault_type);
m.reconfigured = out.mode.reconfigure;
m.max_body_torque_tracking_error_Nm = max(vecnorm(out.body_torque_command-out.body_torque_achieved,2,2));
end
