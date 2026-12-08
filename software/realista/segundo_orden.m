function T = segundo_orden(resoluciones)
%SEGUNDO_ORDEN  Cuanto aporta la 2a reflexion frente a la 1a en la galeria.
%
%   Tramo de 20 m con una luminaria al centro y el receptor en el casco a 0,
%   2.5, 5, 7.5 y 10 m en planta. Devuelve la razon G2/G1 (media sobre las
%   posiciones) para paredes de reflectividad 0.04, 0.1, 0.3 y 0.6.
if nargin < 1, resoluciones = [1 0.5]; end
cfg = parametros_realista();
dim = [20 5 4];
tx = [10 cfg.yLum cfg.zLum];
m = -log(2)/log(cosd(cfg.phiHalf));
g = cfg.filterGain*cfg.concentratorGain;
paredes = paredes_caja(dim, 1);
rhos = [0.04 0.1 0.3 0.6];
T = zeros(numel(resoluciones), numel(rhos));
for q = 1:numel(resoluciones)
    P = []; N = []; dA = [];
    for w = paredes
        nu = ceil(norm(w.u)/resoluciones(q)); nv = ceil(norm(w.v)/resoluciones(q));
        [I, J] = ndgrid(((1:nu)-0.5)/nu, ((1:nv)-0.5)/nv);
        P = [P; w.origen + I(:)*w.u + J(:)*w.v];                       %#ok<AGROW>
        N = [N; repmat(w.normal, nu*nv, 1)];                           %#ok<AGROW>
        dA = [dA; repmat(norm(cross(w.u, w.v))/(nu*nv), nu*nv, 1)];    %#ok<AGROW>
    end
    % luminaria -> elemento
    a = P - tx; d = sqrt(sum(a.^2, 2));
    E = (m+1)./(2*pi*d.^2) .* max(-a(:,3)./d, 0).^m .* max(-sum(a.*N, 2)./d, 0) .* dA;
    % elemento -> elemento (lambertiano)
    dx = P(:,1)' - P(:,1); dy = P(:,2)' - P(:,2); dz = P(:,3)' - P(:,3);
    D2 = dx.^2 + dy.^2 + dz.^2; D2(1:size(D2,1)+1:end) = inf;
    cA = max(N(:,1).*dx + N(:,2).*dy + N(:,3).*dz, 0) ./ sqrt(D2);       % salida de a (fila)
    cB = max(-(N(:,1)'.*dx + N(:,2)'.*dy + N(:,3)'.*dz), 0) ./ sqrt(D2); % llegada a b (columna)
    F = cA .* cB ./ (pi*D2) .* dA';
    F = F ./ max(1, sum(F, 2));          % ningun elemento reparte mas de lo que recibe
    razon = [];
    for x = [10 7.5 5 2.5 0]
        rx = [x cfg.minero.y cfg.minero.z];
        b = rx - P; d2 = sqrt(sum(b.^2, 2));
        cPsi = -b(:,3)./d2;
        R = max(sum(b.*N, 2)./d2, 0) .* max(cPsi, 0) .* (cPsi >= cosd(cfg.FOV)) ...
            * cfg.Apd*g ./ (pi*d2.^2);
        G1 = E' * R;                     % por unidad de rho
        G2 = (E' * F) * R;               % por unidad de rho^2
        razon(end+1) = G2/G1;                                          %#ok<AGROW>
    end
    T(q, :) = rhos * mean(razon);
end
end
