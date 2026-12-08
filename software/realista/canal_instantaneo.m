function can = canal_instantaneo(cfg, esc, env, tab)
%CANAL_INSTANTANEO  Potencia optica recibida de cada luminaria en cada instante.
%
%   can.P(k,i)    potencia recibida (W) de la luminaria i en el instante k
%   can.libre(k,i) linea de vista sin obstrucciones y dentro del campo de vision
%   can.fT        factor termico de potencia
K = numel(env.t);
nL = numel(tab.xLum);
m = -log(2)/log(cosd(cfg.phiHalf));
Gop = cfg.filterGain * cfg.concentratorGain;
kExt = extincion_polvo(cfg);
[fT, ~] = modelo_termico(esc.Ta, cfg.termico.Rth_std, cfg);
hay = ~isnan(env.xv);
ir = find(abs(tab.rhos - esc.rho) < 1e-9 & abs(tab.concs - esc.conc) < 1e-9, 1);
assert(~isempty(ir), 'La tabla no incluye rho = %g con %g mg/m^3.', esc.rho, esc.conc);
media = cfg.lhd.largo/2; semi = cfg.lhd.ancho/2;
bmin = [env.xv - media, repmat([cfg.lhd.yc - semi, 0], K, 1)];
bmax = [env.xv + media, repmat([cfg.lhd.yc + semi, cfg.lhd.alto], K, 1)];
can.P = zeros(K, nL);
can.libre = false(K, nL);
for i = 1:nL
    tx = [tab.xLum(i) cfg.yLum cfg.zLum];
    v = env.rx - tx;
    d = sqrt(sum(v.^2, 2));
    cosTx = -v(:,3)./d;
    cosRx = sum(-v.*env.n, 2)./d;
    visible = cosRx >= cosd(cfg.FOV) & cosTx > 0;
    H = (m+1)*cfg.Apd./(2*pi*d.^2) .* max(cosTx,0).^m .* max(cosRx,0) * Gop .* visible;

    bloq = false(K, 1);
    if any(hay)
        bloq(hay) = corta_caja(tx, env.rx(hay,:), bmin(hay,:), bmax(hay,:));
    end
    for p = 1:size(env.xp, 2)
        bloq = bloq | corta_cilindro(tx, env.rx, env.xp(:,p), env.yp(:,p), ...
                                     cfg.persona.diametro/2, env.hp(p));
    end

    % polvo: concentracion media a lo largo del rayo
    Cn = nube_media(cfg, env, tx, env.rx);
    tLos = exp(-kExt * (esc.conc + Cn) .* d);

    % reflexiones: tabla en (posicion del minero, posicion del cargador)
    Gn = interp1(tab.xr(:), tab.G0(:, i, ir), env.xm, 'linear');
    if any(hay)
        Gn(hay) = interp2(tab.xv, tab.xr, tab.G(:, :, i, ir), env.xv(hay), env.xm(hay), 'linear');
    end
    largo = interp1(tab.xr(:), tab.largo(:, i, ir), env.xm, 'linear');
    tNlos = exp(-kExt * Cn .* largo);   % el polvo uniforme ya esta en la tabla

    can.P(:, i) = esc.Plum * fT * esc.lente * (H.*~bloq.*tLos + Gn.*tNlos);
    can.libre(:, i) = visible & ~bloq;
end
can.fT = fT;
end

function C = nube_media(cfg, env, tx, rx)
C = zeros(size(rx, 1), 1);
if env.nube.C0 <= 0, return; end
tau = env.t - env.nube.t0;
act = tau >= 0;
if ~any(act), return; end
s = sqrt(cfg.nube.s0^2 + 2*cfg.nube.D*tau(act));
xc = env.nube.x0 + cfg.nube.u*tau(act);
f = ((1:cfg.nube.nCuad) - 0.5) / cfg.nube.nCuad;
x = tx(1) + (rx(act,1) - tx(1)) * f;
C(act) = env.nube.C0 * cfg.nube.s0./s .* mean(exp(-(x - xc).^2 ./ (2*s.^2)), 2);
end
