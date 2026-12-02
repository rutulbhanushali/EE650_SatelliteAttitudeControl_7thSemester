function results = run_ee650_project()
clc
close all
rng(650,"twister")
p = sat_params();
[G,geometry] = pyramid_geometry(p);
controller = build_lqg(p);
fprintf("\nEE650 reaction-wheel fault-tolerant attitude-control project\n")
fprintf("Geometry rank: %d, condition number: %.5f\n",geometry.rank,geometry.condition_number)
fprintf("Controllability rank: %d/6, observability rank: %d/6\n",controller.controllability_rank,controller.observability_rank)
modes = {
    struct("name","healthy","fault_enabled",false,"fault_type","none","reconfigure",true,"fault_wheel",2)
    struct("name","stuck_zero_reconfigured","fault_enabled",true,"fault_type","stuck_zero","reconfigure",true,"fault_wheel",2)
    struct("name","stuck_zero_no_reconfiguration","fault_enabled",true,"fault_type","stuck_zero","reconfigure",false,"fault_wheel",2)
    struct("name","runaway_reconfigured","fault_enabled",true,"fault_type","runaway","reconfigure",true,"fault_wheel",2)
    struct("name","effectiveness_loss_reconfigured","fault_enabled",true,"fault_type","effectiveness_loss","reconfigure",true,"fault_wheel",2)
    struct("name","bias_reconfigured","fault_enabled",true,"fault_type","bias","reconfigure",true,"fault_wheel",2)
};
results = struct();
results.parameters = p;
results.geometry = geometry;
results.G = G;
results.controller = controller;
results.scenarios = struct();
results.metrics = struct();
for k = 1:numel(modes)
    mode = modes{k};
    fprintf("\nRunning %s\n",mode.name)
    out = run_scenario(p,controller,G,mode);
    metrics = compute_metrics(out,p);
    results.scenarios.(mode.name) = out;
    results.metrics.(mode.name) = metrics;
    print_metrics(metrics,mode.name)
end
results.monte_carlo = run_monte_carlo(p,controller,G);
save("EE650_MATLAB_results.mat","results","-v7.3")
plot_results(results,p)
metric_names = fieldnames(results.metrics);
metric_rows = cell(numel(metric_names),1);
for k = 1:numel(metric_names)
    m = results.metrics.(metric_names{k});
    metric_rows{k} = table(string(metric_names{k}),m.peak_attitude_error_deg,m.rms_attitude_error_deg,m.postfault_rms_attitude_error_deg,m.max_wheel_torque_Nm,m.max_wheel_momentum_Nms,m.torque_saturation_fraction,m.detection_delay_s,m.isolated_wheel,m.max_body_torque_tracking_error_Nm, ...
        'VariableNames',{'scenario','peak_attitude_error_deg','rms_attitude_error_deg','postfault_rms_attitude_error_deg','max_wheel_torque_Nm','max_wheel_momentum_Nms','torque_saturation_fraction','detection_delay_s','isolated_wheel','max_body_torque_tracking_error_Nm'});
end
writetable(vertcat(metric_rows{:}),"EE650_metrics.csv")
fprintf("\nSaved EE650_MATLAB_results.mat and EE650_metrics.csv\n")
end

function print_metrics(m,label)
fprintf("%s\n",label)
fprintf("  Peak attitude error: %.6f deg\n",m.peak_attitude_error_deg)
fprintf("  RMS attitude error: %.6f deg\n",m.rms_attitude_error_deg)
fprintf("  Post-fault RMS attitude error: %.6f deg\n",m.postfault_rms_attitude_error_deg)
fprintf("  Maximum wheel torque: %.6f N m\n",m.max_wheel_torque_Nm)
fprintf("  Maximum wheel momentum: %.6f N m s\n",m.max_wheel_momentum_Nms)
fprintf("  Torque saturation fraction: %.4f\n",m.torque_saturation_fraction)
fprintf("  Detection delay: %.3f s\n",m.detection_delay_s)
fprintf("  Isolated wheel: %d\n",m.isolated_wheel)
end
