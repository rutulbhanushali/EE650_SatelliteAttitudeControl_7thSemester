function [G,geometry] = pyramid_geometry(p)
azimuth = p.alpha0 + (0:3)*pi/2;
G = [sin(p.beta)*cos(azimuth); sin(p.beta)*sin(azimuth); cos(p.beta)*ones(1,4)];
[~,S,V] = svd(G);
singular_values = diag(S);
geometry.rank = rank(G);
geometry.condition_number = singular_values(1)/singular_values(3);
geometry.null_vector = V(:,end);
geometry.null_vector = geometry.null_vector/norm(geometry.null_vector);
geometry.one_wheel_condition = nan(1,4);
for k = 1:4
    keep = setdiff(1:4,k);
    geometry.one_wheel_condition(k) = cond(G(:,keep));
end
geometry.azimuth = azimuth;
geometry.beta = p.beta;
end
