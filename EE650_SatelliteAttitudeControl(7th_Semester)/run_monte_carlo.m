function summary = run_monte_carlo(p,controller,G)
rng(p.seed,"twister")
n = p.monte_carlo_runs;
delay = nan(n,1);
postfault_rms = nan(n,1);
false_alarm = false(n,1);
correct_isolation = false(n,1);
for k = 1:n
    trial = p;
    scaleJ = 1+p.randomize_inertia_fraction*(2*rand-1);
    scaleIw = 1+p.randomize_wheel_inertia_fraction*(2*rand(4,1)-1);
    scaleD = 1+p.randomize_disturbance_fraction*(2*rand-1);
    trial.J = p.J*scaleJ;
    trial.Iw = p.Iw.*scaleIw;
    trial.disturbance_amplitude = p.disturbance_amplitude*scaleD;
    mode = struct("name","mc_stuck","fault_enabled",true,"fault_type","stuck_zero","reconfigure",true,"fault_wheel",2);
    out = run_scenario(trial,controller,G,mode);
    metrics = compute_metrics(out,trial);
    delay(k) = metrics.detection_delay_s;
    postfault_rms(k) = metrics.postfault_rms_attitude_error_deg;
    correct_isolation(k) = metrics.isolated_wheel==mode.fault_wheel;
    mode.fault_enabled = false;
    mode.name = "mc_healthy";
    healthy = run_scenario(trial,controller,G,mode);
    false_alarm(k) = any(healthy.fault_detected);
end
summary.detection_delay_s = delay;
summary.postfault_rms_attitude_error_deg = postfault_rms;
summary.false_alarm = false_alarm;
summary.correct_isolation = correct_isolation;
summary.mean_detection_delay_s = mean(delay,"omitnan");
summary.p95_detection_delay_s = prctile(delay,95);
summary.mean_postfault_rms_deg = mean(postfault_rms,"omitnan");
summary.p95_postfault_rms_deg = prctile(postfault_rms,95);
summary.false_alarm_count = sum(false_alarm);
summary.correct_isolation_count = sum(correct_isolation);
summary.run_count = n;
end
