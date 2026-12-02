function report = test_project()
p = sat_params();
[G,g] = pyramid_geometry(p);
c = build_lqg(p);
assert(size(G,1)==3 && size(G,2)==4)
assert(g.rank==3)
assert(abs(norm(g.null_vector)-1)<1e-10)
assert(norm(G*g.null_vector)<1e-10)
assert(c.controllability_rank==6)
assert(c.observability_rank==6)
h = zeros(4,1);
u = [1e-3;-2e-3;0.5e-3];
[tau,achieved,info] = allocate_wheels(u,G,p,1:4,h,0,g);
assert(all(abs(tau)<=p.tau_max+1e-9))
assert(norm(achieved-u)<1e-5)
assert(info.feasible)
h0 = 0.17*ones(4,1);
[~,~,~] = allocate_wheels(zeros(3,1),G,p,1:4,h0,0,g);
assert(all(abs(h0)<=p.h_max))
q1 = [1;0;0;0];
q2 = quat_ops("from_rotvec",[0.1;0;0]);
angle = quat_ops("angle",quat_ops("error",q1,q2));
assert(abs(angle-0.1)<1e-10)
report.geometry_rank = g.rank;
report.controllability_rank = c.controllability_rank;
report.observability_rank = c.observability_rank;
report.healthy_allocation_error = norm(achieved-u);
report.closed_loop_spectral_radius = max(abs(c.closed_loop_poles));
disp(report)
end
