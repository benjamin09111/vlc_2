function tab = tabla_reflexiones(cfg, xLum, rhos, orden, concs)
%TABLA_REFLEXIONES  Ganancia reflejada (todos los ordenes) con y sin cargador.
%
%   tab = TABLA_REFLEXIONES(cfg, xLum, rhos, orden, concs) calcula, para cada
%   luminaria de xLum y cada medio j (reflectividad rhos(j) y polvo uniforme
%   concs(j) en mg/m^3, atenuado en cada tramo), la ganancia reflejada en una
%   malla de posiciones del minero (xr) y del centro del cargador (xv):
%     tab.G0(ix, i, ir)      sin cargador
%     tab.G(ix, iv, i, ir)   con cargador en xv
%     tab.largo(ix, i, ir)   longitud media del trayecto, ponderada por ganancia
%   orden = 1 deja solo la primera reflexion; orden = Inf (defecto) las suma
%   todas. Con cfg.soloSinCargador = true solo se calculan G0 y largo.
%
%   Primera reflexion: elementos de cfg.nlos.resolucion_m (canal_nlos).
%   Reflexiones siguientes: radiosidad sobre elementos de cfg.resMalla. El flujo B que
%   sale de cada elemento cumple B = rho (E + F' B), con E el flujo directo de
%   la luminaria y F la fraccion que cada elemento lambertiano entrega a otro.
%   El cargador (caja 3D) corta todos los tramos que lo atraviesan; su propia
%   superficie se supone absorbente.
if nargin < 3 || isempty(rhos), rhos = cfg.nlos.rho; end
if nargin < 4 || isempty(orden), orden = Inf; end
if nargin < 5, concs = zeros(size(rhos)); end
kExt = extincion_polvo(cfg);                 % 1/m por mg/m^3
tab.xr = 0:1:cfg.L;
finV = cfg.L + cfg.lhd.largo/2;
tab.xv = unique([-cfg.lhd.largo/2 : 1 : finV, finV]);   % incluye ambos extremos
tab.xLum = xLum;
tab.rhos = rhos;
tab.concs = concs;
nX = numel(tab.xr); nV = numel(tab.xv); nL = numel(xLum); nR = numel(rhos);
RX = [tab.xr(:), repmat([cfg.minero.y cfg.minero.z], nX, 1)];
TX = [xLum(:), repmat([cfg.yLum cfg.zLum], nL, 1)];

% --- primera reflexion (ganancia por unidad de rho) ---------------------------
paredes = paredes_caja(cfg.sala, 1);
for i = 1:nL
    for ix = 1:nX
        [g, tau, P] = canal_nlos(TX(i,:), [0 0 -1], RX(ix,:), [0 0 1], paredes, cfg, cfg.nlos.resolucion_m);
        if i == 1 && ix == 1
            nE = numel(g);
            Gel = zeros(nE, nX, nL); Lel = zeros(nE, nX, nL); centros = P;
        end
        Gel(:, ix, i) = g;
        Lel(:, ix, i) = tau * 299792458;
    end
end

% --- malla gruesa para las reflexiones siguientes ------------------------------
multi = orden > 1 && any(rhos > 0);
if multi
    [E0, F0, R0, dE, D, dR, P2] = malla_gruesa(cfg, paredes, TX, RX);
    n2 = size(P2, 1);
end

% --- sin cargador --------------------------------------------------------------
tab.G0 = zeros(nX, nL, nR); tab.largo = zeros(nX, nL, nR);
for ir = 1:nR
    rho = rhos(ir); k = kExt*concs(ir);
    Gk = Gel .* exp(-k*Lel);
    G = rho*reshape(sum(Gk, 1), nX, nL); GL = rho*reshape(sum(Gk.*Lel, 1), nX, nL);
    if multi && rho > 0
        [E, F, Rr] = deal(E0 .* exp(-k*dE), F0 .* exp(-k*D), R0 .* exp(-k*dR));
        A = eye(n2) - rho*F';
        B = A \ (rho*E);
        Q = A \ (rho*(E.*dE + (F.*D)'*B));          % flujo x longitud recorrida
        Fb = F'*B;                                  % flujo que llega por reflexion
        Gs = rho * (Fb' * Rr)';                     % nX x nL
        GLs = rho * ((F'*Q + (F.*D)'*B)' * Rr + Fb' * (Rr.*dR))';
        G = G + Gs; GL = GL + GLs;
    end
    tab.G0(:, :, ir) = G;
    L = GL ./ G; L(G == 0) = 0;
    tab.largo(:, :, ir) = L;
end

if isfield(cfg, 'soloSinCargador') && cfg.soloSinCargador, return; end

% --- con cargador --------------------------------------------------------------
tab.G = zeros(nX, nV, nL, nR);
media = cfg.lhd.largo/2; semi = cfg.lhd.ancho/2;
if multi, [a, b] = find(triu(true(n2), 1)); end
for iv = 1:nV
    bmin = [tab.xv(iv)-media, cfg.lhd.yc-semi, 0];
    bmax = [tab.xv(iv)+media, cfg.lhd.yc+semi, cfg.lhd.alto];
    libreRx = true(nE, nX);
    for ix = 1:nX, libreRx(:, ix) = ~corta_caja(RX(ix,:), centros, bmin, bmax); end
    libreTx = true(nE, nL);
    for i = 1:nL, libreTx(:, i) = ~corta_caja(TX(i,:), centros, bmin, bmax); end
    if multi
        corta = corta_caja(P2(a,:), P2(b,:), bmin, bmax);
        V = true(n2);
        V(sub2ind([n2 n2], a(corta), b(corta))) = false;
        V = V & V';
        VE = true(n2, nL); for i = 1:nL, VE(:, i) = ~corta_caja(TX(i,:), P2, bmin, bmax); end
        VR = true(n2, nX); for ix = 1:nX, VR(:, ix) = ~corta_caja(RX(ix,:), P2, bmin, bmax); end
    end
    for ir = 1:nR
        rho = rhos(ir); k = kExt*concs(ir);
        G = zeros(nX, nL);
        for i = 1:nL
            G(:, i) = rho * sum(Gel(:,:,i) .* exp(-k*Lel(:,:,i)) .* (libreRx & libreTx(:,i)), 1)';
        end
        if multi && rho > 0
            Ev = E0 .* exp(-k*dE) .* VE; Fv = F0 .* exp(-k*D) .* V; Rv = R0 .* exp(-k*dR) .* VR;
            B = (eye(n2) - rho*Fv') \ (rho*Ev);
            G = G + rho * ((Fv'*B)' * Rv)';
        end
        tab.G(:, iv, :, ir) = reshape(G, nX, 1, nL);
    end
end
end

function [E, F, R, dE, D, dR, P] = malla_gruesa(cfg, paredes, TX, RX)
res = cfg.resMalla;
P = []; N = []; dA = [];
for w = paredes
    nu = max(1, ceil(norm(w.u)/res)); nv = max(1, ceil(norm(w.v)/res));
    [I, J] = ndgrid(((1:nu)-0.5)/nu, ((1:nv)-0.5)/nv);
    P = [P; w.origen + I(:)*w.u + J(:)*w.v];                       %#ok<AGROW>
    N = [N; repmat(w.normal, nu*nv, 1)];                           %#ok<AGROW>
    dA = [dA; repmat(norm(cross(w.u, w.v))/(nu*nv), nu*nv, 1)];    %#ok<AGROW>
end
n = size(P, 1); nL = size(TX, 1); nX = size(RX, 1);
m = -log(2)/log(cosd(cfg.phiHalf));
E = zeros(n, nL); dE = zeros(n, nL);
for i = 1:nL
    a = P - TX(i,:); d = sqrt(sum(a.^2, 2));
    E(:, i) = (m+1)./(2*pi*d.^2) .* max(-a(:,3)./d, 0).^m .* max(-sum(a.*N, 2)./d, 0) .* dA;
    dE(:, i) = d;
end
dx = P(:,1)' - P(:,1); dy = P(:,2)' - P(:,2); dz = P(:,3)' - P(:,3);
D = sqrt(dx.^2 + dy.^2 + dz.^2); D(1:n+1:end) = inf;
cA = max(N(:,1).*dx + N(:,2).*dy + N(:,3).*dz, 0) ./ D;          % salida de a
cB = max(-(N(:,1)'.*dx + N(:,2)'.*dy + N(:,3)'.*dz), 0) ./ D;    % llegada a b
F = cA .* cB ./ (pi*D.^2) .* dA';
F = F ./ max(1, sum(F, 2));          % conservacion: nadie entrega mas de lo que emite
D(1:n+1:end) = 0;
R = zeros(n, nX); dR = zeros(n, nX);
g = cfg.filterGain * cfg.concentratorGain;
for ix = 1:nX
    b = RX(ix,:) - P; d = sqrt(sum(b.^2, 2));
    cPsi = -b(:,3)./d;
    R(:, ix) = max(sum(b.*N, 2)./d, 0) .* max(cPsi, 0) .* (cPsi >= cosd(cfg.FOV)) ...
        * cfg.Apd * g ./ (pi*d.^2);
    dR(:, ix) = d;
end
end
