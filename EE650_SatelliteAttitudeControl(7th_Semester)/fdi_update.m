function [state,diagnostic] = fdi_update(state,omega_measured,tau_command,p,t)
if isempty(state.previous_speed)
    state.previous_speed = omega_measured;
    state.previous_command = tau_command;
    state.residual_history = zeros(4,0);
    state.alarm_count = zeros(4,1);
    state.detected = false;
    state.isolated_wheel = 0;
    state.detection_time = NaN;
    diagnostic.rms = zeros(4,1);
    diagnostic.residual = zeros(4,1);
    return
end
measured_acceleration = p.Iw_model.*(omega_measured-state.previous_speed)/p.Ts;
residual = measured_acceleration-state.previous_command;
state.residual_history(:,end+1) = residual;
if size(state.residual_history,2)>p.fdi_window
    state.residual_history = state.residual_history(:,end-p.fdi_window+1:end);
end
rms_value = sqrt(mean(state.residual_history.^2,2));
if size(state.residual_history,2)>=p.fdi_minimum_samples
    state.alarm_count = state.alarm_count + (rms_value>p.fdi_threshold);
    state.alarm_count(rms_value<=p.fdi_threshold) = 0;
end
if ~state.detected && any(state.alarm_count>=p.fdi_persistence)
    [~,wheel] = max(rms_value);
    state.detected = true;
    state.isolated_wheel = wheel;
    state.detection_time = t;
end
state.previous_speed = omega_measured;
state.previous_command = tau_command;
diagnostic.rms = rms_value;
diagnostic.residual = residual;
diagnostic.detected = state.detected;
diagnostic.isolated_wheel = state.isolated_wheel;
end
