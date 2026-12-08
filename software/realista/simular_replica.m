function [res, tr] = simular_replica(cfg, esc, tab, r)
%SIMULAR_REPLICA  BER y Goodput de los cinco sistemas en una replica.
%
%   Sistemas: 1 luminaria mas cercana, 2 todas con la misma senal,
%   3 seleccion por senal medida, 4 Wi-Fi 2.4 GHz, 5 hibrido (2 + Wi-Fi).
%   res.ber, res.gp (Mb/s) y res.disp: 1 x 5. tr: series en el tiempo.
env = entorno_dinamico(cfg, esc, r);
can = canal_instantaneo(cfg, esc, env, tab);
K = numel(env.t); nL = numel(tab.xLum); L = cfg.packetBits;
R = cfg.R;

Ibg = cfg.ruido.Ibg * ones(K, 1);
hay = ~isnan(env.xv);
deFrente = false(K, 1);
deFrente(hay) = env.dirv(hay).*(env.xm(hay) - env.xv(hay)) > 0;
Ibg(deFrente) = Ibg(deFrente) + cfg.lhd.Ibg_focos;

% --- luminaria mas cercana (por posicion) ---
[~, cerca] = min(abs(env.xm - tab.xLum), [], 2);
% --- seleccion por senal medida, con retardo, error e histeresis ---
[elegida, corte] = seleccion(cfg, env, can, r);

total = sum(can.P, 2);
senal = zeros(K, 3); fondo = zeros(K, 3); disp = ones(K, 3);
senal(:,1) = can.P(sub2ind([K nL], (1:K)', cerca));
senal(:,2) = total;
senal(:,3) = can.P(sub2ind([K nL], (1:K)', elegida));
fondo(:,1) = Ibg + R*(total - senal(:,1));     % las demas solo iluminan
fondo(:,2) = Ibg;
fondo(:,3) = Ibg + R*(total - senal(:,3));
disp(:,3) = 1 - corte;

pe = zeros(K, 5); pOk = zeros(K, 5); tasa = zeros(K, 5); D = zeros(K, 5);
pil = [cfg.basePilotBits, cfg.basePilotBits, cfg.basePilotBits + cfg.adaptExtraPilotBits];
for q = 1:3
    [s0, s1] = ruido_receptor(senal(:,q), fondo(:,q), esc.Ta, cfg);
    [pe(:,q), pOk(:,q)] = ber_ook(R*senal(:,q), s0, s1, cfg.nPreambulo, L);
    tasa(:,q) = cfg.Rb/1e6 * L/(L + pil(q));
    D(:,q) = disp(:,q);
    if q == 2, snr2 = R*senal(:,2)./s1; end
end

% --- Wi-Fi ---
s = RandStream('mt19937ar', 'Seed', cfg.semilla + 100*r + 7);
xg = 0:1:cfg.L;
a = exp(-1/cfg.rf.dcorSombra);
g = randn(s, size(xg)); for k = 2:numel(g), g(k) = a*g(k-1) + sqrt(1-a^2)*g(k); end
sombra = cfg.rf.shadowSigma_dB * interp1(xg, g, env.xm);
bloqAp = false(K, 1);
if any(hay)
    media = cfg.lhd.largo/2; semi = cfg.lhd.ancho/2; n = nnz(hay);
    bloqAp(hay) = corta_caja(cfg.rf.ap, env.rx(hay,:), ...
        [env.xv(hay)-media, repmat([cfg.lhd.yc-semi 0], n, 1)], ...
        [env.xv(hay)+media, repmat([cfg.lhd.yc+semi cfg.lhd.alto], n, 1)]);
end
w = wifi_movil(cfg, sqrt(sum((env.rx - cfg.rf.ap).^2, 2)), sombra, bloqAp, esc.emi);
pe(:,4) = w.ber; pOk(:,4) = (1 - w.ber).^L; D(:,4) = w.disponible;
tasa(:,4) = w.tasa * L/(L + cfg.basePilotBits);

% --- hibrido: todas las luminarias; Wi-Fi si la senal optica es debil ---
% decide con la misma medicion imperfecta que el selector (periodo, retardo,
% error e histeresis): vuelve a la luz solo si supera aMin con holgura
usaW = decision_hibrida(cfg, env, snr2, esc.aMin, r) & w.disponible;
cambio = [false; diff(usaW) ~= 0];             % el paquete del cambio se pierde
pe(:,5) = usaW.*pe(:,4) + ~usaW.*pe(:,2);
pOk(:,5) = usaW.*pOk(:,4) + ~usaW.*pOk(:,2);
tasa(:,5) = usaW.*tasa(:,4) + ~usaW.*tasa(:,2);
D(:,5) = ~cambio;

res.ber = sum(D.*pe, 1) ./ max(sum(D, 1), eps);
res.ber(sum(D, 1) == 0) = NaN;
res.gp = mean(D.*pOk.*tasa, 1);
res.disp = mean(D, 1);
res.bloqueo = mean(~any(can.libre, 2));        % sin ninguna linea de vista
res.usaWifi = mean(usaW);
if nargout > 1
    tr = struct('env', env, 'can', can, 'pe', pe, 'pOk', pOk, 'tasa', tasa, 'D', D, ...
        'cerca', cerca, 'elegida', elegida, 'usaW', usaW, 'xLum', tab.xLum);
end
end

function pide = decision_hibrida(cfg, env, a, aMin, r)
s = RandStream('mt19937ar', 'Seed', cfg.semilla + 100*r + 9);
tU = (0:cfg.csiUpdate_s:env.t(end))';
kObs = max(1, floor(max(0, tU - cfg.feedbackDelay_s)/cfg.dt) + 1);
est = a(kObs) .* max(0, 1 + cfg.csiRelativeNoise*randn(s, numel(tU), 1));
estado = est(1) < aMin;
eU = false(numel(tU), 1);
for u = 1:numel(tU)
    if estado, estado = est(u) < (1 + cfg.hysteresis)*aMin;
    else,      estado = est(u) < aMin;
    end
    eU(u) = estado;
end
pide = eU(min(numel(tU), floor(env.t/cfg.csiUpdate_s) + 1));
end

function [elegida, corte] = seleccion(cfg, env, can, r)
% Selector con informacion de canal retrasada y ruidosa, histeresis y corte.
K = numel(env.t); nL = size(can.P, 2);
s = RandStream('mt19937ar', 'Seed', cfg.semilla + 100*r + 8);
tU = (0:cfg.csiUpdate_s:env.t(end))';
nU = numel(tU);
kObs = max(1, floor(max(0, tU - cfg.feedbackDelay_s)/cfg.dt) + 1);
ruido = randn(s, nU, nL);
est = can.P(kObs, :) .* max(0, 1 + cfg.csiRelativeNoise*ruido);
elU = zeros(nU, 1);
[~, actual] = max(est(1, :));
for u = 1:nU
    [mejor, j] = max(est(u, :));
    if mejor > (1 + cfg.hysteresis)*est(u, actual), actual = j; end
    elU(u) = actual;
end
idx = min(nU, floor(env.t/cfg.csiUpdate_s) + 1);
elegida = elU(idx);
corte = zeros(K, 1);
for u = find([false; diff(elU) ~= 0])'
    k = floor(tU(u)/cfg.dt) + 1;
    if k <= K, corte(k) = min(1, corte(k) + cfg.switchOutage_s/cfg.dt); end
end
end
