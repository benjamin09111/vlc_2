function figuras_realista(cuales)
%FIGURAS_REALISTA  Figuras del modelo dinamico, legibles en blanco y negro.
%
%   figuras_realista()            genera todas (usa ../resultados.csv).
%   figuras_realista({'escenario','tiempo'})  solo algunas.
%   Salida: resultados/figuras/fig_r_*.pdf|png.
raiz = fileparts(fileparts(mfilename('fullpath')));
addpath(genpath(raiz));
todas = {'escenario', 'bloques', 'tiempo', 'reflexion', 'polvo', 'emi', 'sensibilidad', 'validacion'};
if nargin < 1, cuales = todas; end
cfg = parametros_realista();
est = estilo_figura();
T = readtable(fullfile(raiz, '..', 'resultados.csv'), ...
    'TextType', 'char', 'VariableNamingRule', 'preserve');
for k = 1:numel(cuales)
    switch cuales{k}
        case 'escenario',    f = escenario(cfg, est);          n = 'fig_r_escenario';
        case 'bloques',      f = bloques(est);                 n = 'fig_r_bloques';
        case 'tiempo',       f = tiempo(cfg, est);             n = 'fig_r_tiempo';
        case 'reflexion',    f = reflexion(T, est);            n = 'fig_r_reflexion';
        case 'polvo',        f = polvo(T, est);                n = 'fig_r_polvo';
        case 'emi',          f = emi(T, est);                  n = 'fig_r_emi';
        case 'sensibilidad', f = sensibilidad(T, est);         n = 'fig_r_sensibilidad';
        case 'validacion',   f = validacion(cfg, est);         n = 'fig_r_validacion';
    end
    set(findall(f, 'Type', 'text'), 'Color', 'k');   % tema oscuro de MATLAB: forzar negro
    r = findall(f, 'Type', 'rectangle'); set(r, 'EdgeColor', 'k');
    est.exportar(f, n);
    close(f);
    fprintf('%s lista\n', n);
end
end

% =====================================================================  esquema
function f = escenario(cfg, est)
f = est.nueva(18, 13.5);
gris = [0.72 0.72 0.72]; negro = [0 0 0];
semiY = cfg.lhd.ancho/2; y1 = cfg.lhd.yc - semiY; y2 = cfg.lhd.yc + semiY;
alcance = (cfg.zLum - cfg.minero.z)*tand(cfg.FOV);

% (a) corte transversal
ax = axes(f, 'Position', [0.07 0.57 0.36 0.38]); hold(ax, 'on'); est.aplicar(ax); grid(ax, 'off');
rectangle(ax, 'Position', [0 0 5 4], 'LineWidth', 1.5);
rectangle(ax, 'Position', [y1 0 cfg.lhd.ancho cfg.lhd.alto], 'FaceColor', gris, 'EdgeColor', negro);
text(ax, cfg.lhd.yc, 1.25, {'C: cargador', '3.1 x 2.8 m'}, 'HorizontalAlignment', 'center', 'FontSize', 8);
monigote(ax, cfg.minero.y, cfg.minero.z, negro);
plot(ax, [cfg.minero.y cfg.yLum], [cfg.minero.z cfg.zLum], '--', 'Color', negro, 'LineWidth', 1.1);
luminaria(ax, cfg.yLum, cfg.zLum, 0.22);
text(ax, cfg.yLum + 0.2, 3.65, 'A: luminaria (z = 3.8 m)', 'FontSize', 8);
text(ax, 0.1, 2.25, 'B', 'FontSize', 9, 'FontWeight', 'bold');
text(ax, 1.05, 3.05, 'D', 'FontSize', 9, 'FontWeight', 'bold');
xlim(ax, [-0.15 5.15]); ylim(ax, [-0.1 4.15]); daspect(ax, [1 1 1]);
xticks(ax, 0:1:5); yticks(ax, 0:1:4);
xlabel(ax, 'ancho y (m)'); ylabel(ax, 'altura z (m)');
title(ax, '(a) Corte transversal', 'Color', 'k', 'FontWeight', 'bold');

% (b) campo de vision
ax = axes(f, 'Position', [0.52 0.57 0.45 0.38]); hold(ax, 'on'); est.aplicar(ax); grid(ax, 'off');
xr = 10; zr = cfg.minero.z;
fill(ax, [xr xr-alcance xr+alcance], [zr cfg.zLum cfg.zLum], [0.9 0.9 0.9], 'EdgeColor', [0.4 0.4 0.4], 'LineStyle', ':');
for x = [5 15]
    luminaria(ax, x, cfg.zLum, 0.45);
    plot(ax, [xr x], [zr cfg.zLum], '-', 'Color', negro, 'LineWidth', 1);
    d = hypot(x - xr, cfg.zLum - zr);
    text(ax, (xr+x)/2, 2.55, sprintf('d = %.1f m', d), 'HorizontalAlignment', 'center', 'FontSize', 8, 'BackgroundColor', 'w');
end
monigote(ax, xr, zr, negro);
plot(ax, [xr xr], [zr 3.5], ':', 'Color', negro);
text(ax, xr + 0.15, 3.35, '70\circ', 'FontSize', 8);
text(ax, xr - 0.15, 3.35, '70\circ', 'FontSize', 8, 'HorizontalAlignment', 'right');
yline(ax, 4, '-', 'Color', negro, 'LineWidth', 1.5);
cota(ax, 5, 15, 0.45, '');
text(ax, 7.3, 0.65, 'separación: 10 m', 'HorizontalAlignment', 'center', 'FontSize', 8);
cota(ax, xr, xr + alcance, 1.0, sprintf('%.1f m', alcance));
text(ax, 5, 4.2, 'A', 'FontWeight', 'bold', 'HorizontalAlignment', 'center');
text(ax, 15, 4.2, 'A', 'FontWeight', 'bold', 'HorizontalAlignment', 'center');
text(ax, xr + 0.35, 1.7, 'B', 'FontWeight', 'bold');
text(ax, 13.9, 3.05, 'E', 'FontWeight', 'bold');
xlim(ax, [2 18]); ylim(ax, [0 4.4]); xticks(ax, 2:2:18); yticks(ax, 0:1:4);
xlabel(ax, 'largo x (m)'); ylabel(ax, 'altura z (m)');
title(ax, '(b) Corte longitudinal: campo de visión', 'Color', 'k', 'FontWeight', 'bold');

% (c) planta
ax = axes(f, 'Position', [0.07 0.08 0.90 0.37]); hold(ax, 'on'); est.aplicar(ax); grid(ax, 'off');
rectangle(ax, 'Position', [0 0 cfg.L 5], 'LineWidth', 1.5);
xl = 5:10:55;
plot(ax, xl, cfg.yLum*ones(size(xl)), 'ks', 'MarkerFaceColor', 'w', 'MarkerSize', 8, 'LineWidth', 1.3);
rectangle(ax, 'Position', [33 y1 cfg.lhd.largo cfg.lhd.ancho], 'FaceColor', gris);
text(ax, 38.75, 3.7, 'C: cargador 11.5 m', 'HorizontalAlignment', 'center', 'FontSize', 8);
flecha(ax, 44.8, 48.5, 4.0);
plot(ax, 12, cfg.minero.y, 'ko', 'MarkerFaceColor', 'k', 'MarkerSize', 7);
flecha(ax, 12.7, 16, cfg.minero.y);
text(ax, 10.6, cfg.minero.y, 'B: minero', 'HorizontalAlignment', 'right', 'FontSize', 8);
plot(ax, [22 41 52], [0.9 0.7 1.1], 'ko', 'MarkerFaceColor', [0.55 0.55 0.55], 'MarkerSize', 7);
text(ax, 22.8, 0.9, 'F', 'FontWeight', 'bold');
plot(ax, 30, 2.5, 'kd', 'MarkerFaceColor', 'k', 'MarkerSize', 8);
text(ax, 30, 1.9, 'G: antena Wi-Fi', 'HorizontalAlignment', 'center', 'FontSize', 8);
t = linspace(0, 2*pi, 60); plot(ax, 19 + 4*cos(t), 3.1 + 1.5*sin(t), 'k:', 'LineWidth', 1.2);
text(ax, 19, 3.9, 'H: nube de polvo', 'HorizontalAlignment', 'center', 'FontSize', 8);
text(ax, 5, 3.2, 'A', 'FontWeight', 'bold', 'HorizontalAlignment', 'center');
xlim(ax, [-0.5 cfg.L+0.5]); ylim(ax, [-0.1 5.1]); xticks(ax, 0:5:60); yticks(ax, 0:1:5);
xlabel(ax, 'largo x (m)'); ylabel(ax, 'ancho y (m)');
title(ax, '(c) Planta del tramo simulado (60 x 5 m)', 'Color', 'k', 'FontWeight', 'bold');
end

function luminaria(ax, x, z, s)
patch(ax, x + [-s s s -s], z + [-0.08 -0.08 0.08 0.08], 'w', 'EdgeColor', 'k', 'LineWidth', 1.2);
end

function monigote(ax, x, z, c)
t = linspace(0, 2*pi, 30);
plot(ax, x + 0.13*cos(t), z - 0.17 + 0.13*sin(t), 'Color', c, 'LineWidth', 1);
plot(ax, [x x], [z-0.3 z-0.95], 'Color', c, 'LineWidth', 1.2);
plot(ax, [x-0.18 x x+0.18], [0 z-0.95 0], 'Color', c, 'LineWidth', 1.2);
plot(ax, [x-0.22 x x+0.22], [z-0.75 z-0.45 z-0.75], 'Color', c, 'LineWidth', 1.2);
plot(ax, x + [-0.17 0.17], [z z], 'k', 'LineWidth', 2.5);          % fotodiodo en el casco
end

function cota(ax, x1, x2, z, txt)
plot(ax, [x1 x2], [z z], 'k-'); plot(ax, [x1 x1], z + [-0.1 0.1], 'k'); plot(ax, [x2 x2], z + [-0.1 0.1], 'k');
text(ax, (x1+x2)/2, z + 0.18, txt, 'HorizontalAlignment', 'center', 'FontSize', 8);
end

function flecha(ax, x1, x2, y)
plot(ax, [x1 x2], [y y], 'k', 'LineWidth', 1);
plot(ax, [x2-0.7 x2 x2-0.7], [y+0.25 y y-0.25], 'k', 'LineWidth', 1);
end

% =====================================================================  bloques
function f = bloques(est)
f = est.nueva(8.8, 10.5);
ax = axes(f, 'Position', [0 0 1 1]); hold(ax, 'on'); axis(ax, 'off'); xlim(ax, [0 10]); ylim(ax, [0 12]);
cajas = { ...
  '1. Entorno (cada 0.05 s)', 'minero, casco, cargadores, personas, nube'; ...
  '2. Canal óptico por luminaria', 'directo (3D, con bloqueo) + reflejado'; ...
  '3. Pérdidas', 'polvo, suciedad del lente, temperatura'; ...
  '4. Receptor', 'ruido, umbral estimado en el preámbulo'; ...
  '5. Paquete', 'probabilidad de bit erróneo y de paquete sin errores'; ...
  '6. Cinco sistemas', 'tres VLC, Wi-Fi e híbrido'; ...
  '7. Métricas (30 réplicas)', 'BER, Goodput, intervalo de confianza 95 %'};
for k = 1:7
    y = 12 - k*1.68 + 0.35;
    rectangle(ax, 'Position', [0.4 y 9.2 1.2], 'Curvature', 0.15, 'LineWidth', 1, 'FaceColor', [0.94 0.94 0.94]);
    text(ax, 5, y + 0.82, cajas{k,1}, 'HorizontalAlignment', 'center', 'FontSize', 8.5, 'FontWeight', 'bold', 'Color', 'k');
    text(ax, 5, y + 0.35, cajas{k,2}, 'HorizontalAlignment', 'center', 'FontSize', 8, 'Color', 'k');
    if k < 7
        plot(ax, [5 5], [y y-0.48], 'k', 'LineWidth', 1);
        plot(ax, [4.82 5 5.18], [y-0.28 y-0.48 y-0.28], 'k', 'LineWidth', 1);
    end
end
end

% =====================================================================  serie temporal
function f = tiempo(cfg, est)
[e, r, t0] = escena_demo(cfg);
tab = tabla_reflexiones(cfg, 5:10:55, e.rho, Inf, e.conc);
[~, tr] = simular_replica(cfg, e, tab, r);
env = tr.env; k = env.t >= t0 & env.t < t0 + 150; t = env.t(k) - t0;
f = est.nueva(18, 13);
ax = axes(f, 'Position', [0.08 0.70 0.90 0.26]); hold(ax, 'on'); est.aplicar(ax);
xv = env.xv(k);
plot(ax, t, env.xm(k), 'k-', 'LineWidth', 1.4);
plot(ax, t, xv, '-', 'Color', [0.55 0.55 0.55], 'LineWidth', 3);
tau = env.t(k) - env.nube.t0; xn = env.nube.x0 + cfg.nube.u*tau; xn(tau < 0) = NaN;
plot(ax, t, xn, 'k:', 'LineWidth', 1.4);
ylim(ax, [0 60]); ylabel(ax, 'posición x (m)');
legend(ax, {'minero', 'cargador (centro)', 'nube (centro)'}, 'Location', 'northeastoutside', 'Box', 'off', 'TextColor', 'k');
title(ax, '(a) Movimiento', 'Color', 'k'); ax.Position = [0.08 0.70 0.66 0.26];

[~, s1] = senal(cfg, e, tr, 2);
[~, s1c] = senal(cfg, e, tr, 1);
ax = axes(f, 'Position', [0.08 0.38 0.66 0.24]); hold(ax, 'on'); est.aplicar(ax);
semilogy(ax, t, max(s1(k), 0.1), 'k-', 'LineWidth', 1.1);
semilogy(ax, t, max(s1c(k), 0.1), '--', 'Color', [0.5 0.5 0.5], 'LineWidth', 1);
yline(ax, 12, 'k-.', 'LineWidth', 1);
set(ax, 'YScale', 'log'); ylabel(ax, 'señal / ruido  a'); ylim(ax, [1 1000]);
legend(ax, {'todas las luminarias', 'luminaria más cercana', 'umbral a = 12'}, 'Location', 'northeastoutside', 'Box', 'off', 'TextColor', 'k');
ax.Position = [0.08 0.38 0.66 0.24];
title(ax, '(b) Calidad del enlace óptico', 'Color', 'k');

ax = axes(f, 'Position', [0.08 0.08 0.66 0.22]); hold(ax, 'on'); est.aplicar(ax);
gp = tr.D .* tr.pOk .* tr.tasa;
mm = @(x) movmean(x, round(1/cfg.dt));
plot(ax, t, mm(gp(k,2)), 'k-', 'LineWidth', 1.1);
plot(ax, t, mm(gp(k,5)), '-', 'Color', [0.6 0.6 0.6], 'LineWidth', 2);
w = double(tr.usaW(k)); w(w == 0) = NaN;
plot(ax, t, 0.8*w, 'k.', 'MarkerSize', 5);
ylim(ax, [0 10.5]); ylabel(ax, 'Goodput (Mb/s)'); xlabel(ax, 'tiempo (s)');
legend(ax, {'VLC (todas)', 'híbrido', 'híbrido usando Wi-Fi'}, 'Location', 'northeastoutside', 'Box', 'off', 'TextColor', 'k');
ax.Position = [0.08 0.08 0.66 0.22];
title(ax, '(c) Datos útiles entregados (media de 1 s)', 'Color', 'k');
end

function [a0, a] = senal(cfg, e, tr, q)
% Razon senal/ruido a = R P / sigma1 del sistema q (1 cercana, 2 todas).
K = numel(tr.env.t); nL = size(tr.can.P, 2);
total = sum(tr.can.P, 2);
if q == 2, P = total; else, P = tr.can.P(sub2ind([K nL], (1:K)', tr.cerca)); end
Ibg = cfg.ruido.Ibg + cfg.R*(total - P);
[~, s1] = ruido_receptor(P, Ibg, e.Ta, cfg);
a0 = P; a = cfg.R*P./s1;
end

% =====================================================================  resultados
function [x, ee] = valores(T, nombres, sistema, campo)
x = zeros(1, numel(nombres)); ee = x;
for k = 1:numel(nombres)
    i = strcmp(T.Escenario, nombres{k}) & strcmp(T.Sistema, sistema);
    assert(nnz(i) == 1, 'No esta %s / %s', nombres{k}, sistema);
    x(k) = T.(campo)(i);
    if strcmp(campo, 'Goodput_Mbps'), ee(k) = T.Goodput_semiIC95(i); end
end
end

function s = sistemas()
s = struct('csv', {'Luminaria cercana', 'Todas (misma senal)', 'Seleccion medida', 'Wi-Fi 2.4 GHz', 'Hibrido'}, ...
    'nombre', {'luminaria cercana', 'todas (misma señal)', 'selección medida', 'Wi-Fi', 'híbrido'}, ...
    'linea', {'--', '-', ':', '-.', '-'}, 'marca', {'o', 's', '^', 'd', 'x'}, ...
    'color', {[0.35 0.35 0.35], [0 0 0], [0 0 0], [0.55 0.55 0.55], [0.65 0.65 0.65]});
end

function dibujar(ax, x, T, nombres, campo, cuales, piso)
s = sistemas();
for q = cuales
    y = valores(T, nombres, s(q).csv, campo);
    if nargin > 6, y = max(y, piso); end
    plot(ax, x, y, [s(q).linea s(q).marca], 'Color', s(q).color, 'LineWidth', 1.3, 'MarkerSize', 6);
end
end

function dos_paneles(f, T, est, x, nombres, etiquetas, xl)
s = sistemas();
ax1 = axes(f, 'Position', [0.14 0.56 0.83 0.32]); hold(ax1, 'on'); est.aplicar(ax1);
dibujar(ax1, x, T, nombres, 'Goodput_Mbps', 1:5);
ylabel(ax1, 'Goodput (Mb/s)'); set(ax1, 'XTick', x, 'XTickLabel', etiquetas);
lg = legend(ax1, {s.nombre}, 'NumColumns', 2, 'Box', 'off', 'TextColor', 'k');
lg.Position = [0.14 0.89 0.83 0.11];
ax2 = axes(f, 'Position', [0.14 0.11 0.83 0.34]); hold(ax2, 'on'); est.aplicar(ax2);
dibujar(ax2, x, T, nombres, 'BER', 1:5, 1e-12);
set(ax2, 'YScale', 'log', 'XTick', x, 'XTickLabel', etiquetas);
ylim(ax2, [5e-13 0.5]); yticks(ax2, 10.^(-12:3:-3)); ylabel(ax2, 'BER'); xlabel(ax2, xl);
end

function f = reflexion(T, est)
f = est.nueva(8.8, 10);
n = {'W_pared_0.00', 'W_pared_0.04', 'W_pared_0.10', 'W_pared_0.30', 'T_trafico_30'};
dos_paneles(f, T, est, 1:5, n, {'0', '0.04', '0.1', '0.3', '0.6'}, 'reflectividad de las paredes \rho');
end

function f = polvo(T, est)
f = est.nueva(8.8, 10);
n = {'R0_referencia', 'P_polvo_0600', 'P_polvo_1000', 'P_polvo_1200', 'P_polvo_1500'};
dos_paneles(f, T, est, [0 600 1000 1200 1500], n, {'0', '600', '1000', '1200', '1500'}, 'polvo uniforme (mg/m^3)');
end

function f = emi(T, est)
f = est.nueva(8.8, 6.2);
n = {'R0_referencia', 'E_emi_30', 'E_emi_40', 'E_emi_50'};
s = sistemas();
ax = axes(f, 'Position', [0.14 0.17 0.83 0.64]); hold(ax, 'on'); est.aplicar(ax);
dibujar(ax, [0 30 40 50], T, n, 'Goodput_Mbps', [2 4 5]);
xticks(ax, [0 30 40 50]); ylim(ax, [0 10.5]);
xlabel(ax, 'subida del piso de ruido Wi-Fi (dB)'); ylabel(ax, 'Goodput (Mb/s)');
lg = legend(ax, {s([2 4 5]).nombre}, 'NumColumns', 3, 'Box', 'off', 'TextColor', 'k');
lg.Position = [0.14 0.86 0.83 0.1];
end

function f = sensibilidad(T, est)
f = est.nueva(8.8, 10);
n = {'U_umbral_06', 'U_umbral_09', 'C_combinado_pared0.1', 'U_umbral_15', 'U_umbral_18'};
a = [6 9 12 15 18];
ax = axes(f, 'Position', [0.14 0.60 0.70 0.33]); est.aplicar(ax);
yyaxis(ax, 'left');
semilogy(ax, a, valores(T, n, 'Hibrido', 'BER'), 'k-o', 'LineWidth', 1.3);
set(ax, 'YScale', 'log'); ylabel(ax, 'BER (círculos)'); ylim(ax, [1e-4 1e-1]); ax.YColor = 'k';
yyaxis(ax, 'right');
plot(ax, a, valores(T, n, 'Hibrido', 'Goodput_Mbps'), 's--', 'Color', [0.45 0.45 0.45], 'LineWidth', 1.3);
ylim(ax, [8 9.5]); ylabel(ax, 'Goodput (cuadrados)'); ax.YColor = 'k';
xticks(ax, a); xlabel(ax, 'umbral del híbrido a_{min}');
title(ax, '(a) Umbral de conmutación', 'Color', 'k');

n = {'Q_potencia_05', 'C_combinado_pared0.1', 'Q_potencia_15', 'Q_potencia_20'};
p = [5 10 15 20];
ax = axes(f, 'Position', [0.14 0.10 0.70 0.33]); hold(ax, 'on'); est.aplicar(ax);
dibujar(ax, p, T, n, 'Goodput_Mbps', [1 2 5]);
s = sistemas();
xticks(ax, p); ylim(ax, [5 9.5]); xlabel(ax, 'potencia óptica por luminaria (W)'); ylabel(ax, 'Goodput (Mb/s)');
legend(ax, {s([1 2 5]).nombre}, 'Location', 'southeast', 'Box', 'off', 'TextColor', 'k');
title(ax, '(b) Potencia', 'Color', 'k');
end

% =====================================================================  validacion
function f = validacion(cfg, est)
f = est.nueva(8.8, 10);
rng(7);
a = 1:0.5:9; n = cfg.nPreambulo; M = 40000; L = 128; sim = zeros(size(a));
for k = 1:numel(a)
    Th = (a(k) + mean(randn(M,n), 2) + mean(randn(M,n), 2)) / 2;
    bits = rand(M, L) < 0.5;
    sim(k) = mean(mean(((a(k)*bits + randn(M, L)) > Th) ~= bits));
end
aa = 1:0.1:9;
teo = ber_ook(aa', ones(numel(aa),1), ones(numel(aa),1), n, L);
ax = axes(f, 'Position', [0.15 0.60 0.82 0.33]); hold(ax, 'on'); est.aplicar(ax);
semilogy(ax, aa, teo, 'k-', 'LineWidth', 1.2);
semilogy(ax, aa, 0.5*erfc(aa/2/sqrt(2)), 'k:', 'LineWidth', 1.2);
semilogy(ax, a, sim, 'ko', 'MarkerSize', 5);
set(ax, 'YScale', 'log'); xlabel(ax, 'señal / ruido  a'); ylabel(ax, 'BER');
legend(ax, {'fórmula usada', 'umbral ideal', 'simulación bit a bit'}, 'Location', 'southwest', 'Box', 'off', 'TextColor', 'k');
title(ax, '(a) Cálculo de la BER', 'Color', 'k');

E = escenarios_realistas(); e = E(strcmp({E.nombre}, 'C_combinado_carbon'));
tab = tabla_reflexiones(cfg, 5:10:55, e.rho, Inf, e.conc);
R = 100; gp = zeros(R, 5);
for r = 1:R, res = simular_replica(cfg, e, tab, r); gp(r,:) = res.gp; end
nn = (1:R)';
ax = axes(f, 'Position', [0.15 0.10 0.82 0.33]); hold(ax, 'on'); est.aplicar(ax);
m = cumsum(gp)./nn;
plot(ax, nn, m(:,1), '--', 'Color', [0.35 0.35 0.35], 'LineWidth', 1.2);
plot(ax, nn, m(:,2), 'k-', 'LineWidth', 1.2);
plot(ax, nn, m(:,5), '-', 'Color', [0.65 0.65 0.65], 'LineWidth', 2);
xline(ax, cfg.R_rep, 'k:', 'LineWidth', 1.2);
xlabel(ax, 'número de réplicas'); ylabel(ax, 'Goodput medio (Mb/s)');
legend(ax, {'luminaria cercana', 'todas', 'híbrido', '30 réplicas'}, 'Location', 'southeast', 'Box', 'off', 'TextColor', 'k', 'NumColumns', 2);
ylim(ax, [6 9.5]);
title(ax, '(b) Convergencia (escenario más severo)', 'Color', 'k');
fprintf('  media con 30 replicas vs 100: %s\n', num2str(m(30,:) - m(100,:), '%.3f '));
end
