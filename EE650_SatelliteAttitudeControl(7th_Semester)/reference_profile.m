function [qref,wref,wdotref] = reference_profile(t,p)
s = min(max(t/p.reference_ramp_time,0),1);
r = 10*s^3-15*s^4+6*s^5;
rdot = (30*s^2-60*s^3+30*s^4)/p.reference_ramp_time;
rddot = (60*s-180*s^2+120*s^3)/(p.reference_ramp_time^2);
rotvec = r*p.reference_angle;
qref = quat_ops("from_rotvec",rotvec);
wref = rdot*p.reference_angle;
wdotref = rddot*p.reference_angle;
end
