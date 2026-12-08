function hay = corta_cilindro(A, B, x, y, radio, h)
%CORTA_CILINDRO  Segmento A-B(k,:) contra un cilindro vertical que se mueve.
%   A: 1 x 3; B: K x 3; x: K x 1 (posicion del cilindro en cada instante);
%   y, radio, h: escalares. Devuelve K x 1 logico.
D = B - A;
a = D(:,1).^2 + D(:,2).^2;
a(a < 1e-12) = 1e-12;
cx = A(1) - x; cy = A(2) - y;
b = 2*(D(:,1).*cx + D(:,2).*cy);
c = cx.^2 + cy.^2 - radio^2;
disc = b.^2 - 4*a.*c;
sq = sqrt(max(disc, 0));
t1 = max((-b - sq)./(2*a), 0);
t2 = min((-b + sq)./(2*a), 1);
zmin = min(A(3) + t1.*D(:,3), A(3) + t2.*D(:,3));
hay = disc > 0 & t1 <= t2 & zmin <= h;
end
