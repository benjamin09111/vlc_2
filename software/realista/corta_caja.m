function hay = corta_caja(p0, p1, bmin, bmax)
%CORTA_CAJA  Segmentos que atraviesan cajas alineadas con los ejes (vectorizado).
%   p0, p1, bmin, bmax son matrices N x 3 (o 1 x 3, que se repiten).
%   Devuelve N x 1 logico. Metodo de las losas.
v = p1 - p0;
v(abs(v) < 1e-12) = 1e-12;
ta = (bmin - p0) ./ v;
tb = (bmax - p0) ./ v;
t0 = max(max(min(ta, tb), [], 2), 0);
t1 = min(min(max(ta, tb), [], 2), 1);
hay = t0 <= t1;
end
