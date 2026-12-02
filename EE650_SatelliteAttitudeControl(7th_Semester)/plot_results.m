function plot_results(results,p)
names = fieldnames(results.scenarios);
preferred = "stuck_zero_reconfigured";
if isfield(results.scenarios,preferred)
    out = results.scenarios.(preferred);
else
    out = results.scenarios.(names{1});
end
figure("Name","Attitude error comparison","Color","w")
hold on
for k = 1:numel(names)
    s = results.scenarios.(names{k});
    plot(s.time,rad2deg(s.attitude_error),"DisplayName",strrep(names{k},"_"," "))
end
xline(p.fault_time,"--","Fault onset")
xlabel("Time (s)")
ylabel("Geodesic attitude error (deg)")
grid on
legend("Location","best")
title("Quaternion geodesic attitude tracking error")

figure("Name","Wheel speeds","Color","w")
plot(out.time,out.wheel_speed,"LineWidth",1.0)
xline(p.fault_time,"--","Fault onset")
xlabel("Time (s)")
ylabel("Wheel speed (rad/s)")
legend("RW1","RW2","RW3","RW4","Location","best")
grid on
title("Reaction-wheel speeds")

figure("Name","Wheel torques","Color","w")
plot(out.time,out.wheel_torque_actual,"LineWidth",1.0)
hold on
yline(p.tau_max,"--","Positive torque limit")
yline(-p.tau_max,"--","Negative torque limit")
xline(p.fault_time,":","Fault onset")
xlabel("Time (s)")
ylabel("Physical wheel torque (N m)")
legend("RW1","RW2","RW3","RW4","Location","best")
grid on
title("Reaction-wheel actuator torques")

figure("Name","Wheel momentum","Color","w")
plot(out.time,out.wheel_momentum,"LineWidth",1.0)
hold on
yline(p.h_max,"--","Positive momentum limit")
yline(-p.h_max,"--","Negative momentum limit")
xline(p.fault_time,":","Fault onset")
xlabel("Time (s)")
ylabel("Wheel momentum (N m s)")
legend("RW1","RW2","RW3","RW4","Location","best")
grid on
title("Reaction-wheel stored angular momentum")

figure("Name","FDI residuals","Color","w")
plot(out.time,out.fdi_rms,"LineWidth",1.0)
hold on
yline(p.fdi_threshold,"--","FDI threshold")
xline(p.fault_time,":","Fault onset")
xlabel("Time (s)")
ylabel("Moving RMS torque residual (N m)")
legend("RW1","RW2","RW3","RW4","Location","best")
grid on
title("Wheel-specific fault-detection residuals")

figure("Name","Body torque tracking","Color","w")
subplot(3,1,1)
plot(out.time,out.body_torque_command(:,1),"-",out.time,out.body_torque_achieved(:,1),"--","LineWidth",1.0)
ylabel("X torque (N m)")
grid on
legend("Commanded","Achieved","Location","best")
subplot(3,1,2)
plot(out.time,out.body_torque_command(:,2),"-",out.time,out.body_torque_achieved(:,2),"--","LineWidth",1.0)
ylabel("Y torque (N m)")
grid on
subplot(3,1,3)
plot(out.time,out.body_torque_command(:,3),"-",out.time,out.body_torque_achieved(:,3),"--","LineWidth",1.0)
ylabel("Z torque (N m)")
xlabel("Time (s)")
grid on
sgtitle("Commanded versus achieved body torque")

if ~exist("figures","dir")
    mkdir("figures")
end
figs = findall(groot,"Type","figure");
for k = 1:numel(figs)
    f = figs(k);
    filename = fullfile("figures",sprintf("EE650_figure_%02d.png",f.Number));
    saveas(f,filename)
end
end
