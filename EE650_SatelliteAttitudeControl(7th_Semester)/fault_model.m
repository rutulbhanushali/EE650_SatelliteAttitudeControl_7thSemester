function tau_actual = fault_model(tau_command,mode,p,t)
tau_actual = tau_command;
if ~mode.fault_enabled || t< p.fault_time
    return
end
wheel = mode.fault_wheel;
switch lower(mode.fault_type)
    case "stuck_zero"
        tau_actual(wheel) = 0;
    case "runaway"
        tau_actual(wheel) = p.runaway_torque;
    case "effectiveness_loss"
        tau_actual(wheel) = p.fault_effectiveness*tau_command(wheel);
    case "bias"
        tau_actual(wheel) = tau_command(wheel)+p.fault_bias;
    case "none"
    otherwise
        error("Unknown fault type: %s",mode.fault_type)
end
end
