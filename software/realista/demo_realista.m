function demo_realista(varargin)
%DEMO_REALISTA  Animacion en tiempo real del modelo dinamico.
%
%   demo_realista                    la muestra en pantalla, en tiempo real.
%   demo_realista('Velocidad', 3)    tres veces mas rapido.
%   demo_realista('Video', true)     graba resultados/video/demo_realista.mp4
%                                    (a 3x: 150 s de operacion en 50 s).
%   Opcion 'Duracion': segundos de operacion que se muestran (150).
%   Opcion 'Escenario': una estructura como las de escenarios_realistas, para
%   ver condiciones propias desde el instante 0.
%
%   La replica se calcula antes de animarla. En pantalla manda el reloj: si el
%   dibujo se atrasa se saltan cuadros, de modo que el tiempo mostrado no se
%   desfasa del real.
p = inputParser;
addParameter(p, 'Video', false, @islogical);
addParameter(p, 'Velocidad', [], @isnumeric);
addParameter(p, 'Duracion', 150, @isnumeric);
addParameter(p, 'Foto', [], @isnumeric);      % instante (s) para una sola imagen
addParameter(p, 'Archivo', '', @ischar);
addParameter(p, 'Escenario', [], @(x) isempty(x) || isstruct(x));
parse(p, varargin{:}); o = p.Results;
if isempty(o.Velocidad), o.Velocidad = 1 + 2*o.Video; end   % pantalla 1x, video 3x
raiz = fileparts(fileparts(mfilename('fullpath')));
addpath(genpath(raiz));
cfg = parametros_realista();
if isempty(o.Escenario)
    [e, r, t0] = escena_demo(cfg);
else
    e = o.Escenario; r = 1; t0 = 0;
end
tab = tabla_reflexiones(cfg, e.sep/2 : e.sep : cfg.L - e.sep/2, e.rho, Inf, e.conc);
[~, tr] = simular_replica(cfg, e, tab, r);
env = tr.env; xLum = tab.xLum;

total = sum(tr.can.P, 2);
[~, s1] = ruido_receptor(total, cfg.ruido.Ibg, e.Ta, cfg);
a = cfg.R*total./s1;
gp = movmean(tr.D .* tr.pOk .* tr.tasa, [round(1/cfg.dt) 0]);

gris = [0.6 0.6 0.6]; rojo = [0.8 0.1 0.1]; azul = [0.1 0.35 0.7];
f = figure('Color', 'w', 'Position', [60 60 1280 720], 'Name', 'VLC en galeria: demo', 'NumberTitle', 'off');

% --- planta -------------------------------------------------------------------
axP = ax_(f, [0.05 0.66 0.92 0.27]);
xlim(axP, [0 cfg.L]); ylim(axP, [0 5]); xticks(axP, 0:5:60);
xlabel(axP, 'largo (m)'); ylabel(axP, 'ancho (m)');
tit = title(axP, '', 'Color', 'k', 'FontSize', 13);
xc = linspace(0, cfg.L, 240);
nube = imagesc(axP, xc, [0 5], zeros(2, numel(xc)), [0 3000]);
colormap(axP, flipud(gray(256))*0.7 + 0.3);
veh = patch(axP, nan(1,4), nan(1,4), [0.85 0.65 0.15], 'EdgeColor', 'k');
vehTxt = text(axP, nan, nan, 'cargador', 'HorizontalAlignment', 'center', 'Color', 'k');
rayo = gobjects(1, numel(xLum));
for i = 1:numel(xLum), rayo(i) = plot(axP, nan, nan, '-', 'LineWidth', 1.6); end
wifi = plot(axP, nan, nan, '-', 'Color', azul, 'LineWidth', 2.5);
plot(axP, xLum, cfg.yLum*ones(size(xLum)), 'ks', 'MarkerFaceColor', [1 0.9 0.3], 'MarkerSize', 12);
plot(axP, cfg.rf.ap(1), cfg.rf.ap(2) + 0.9, 'kd', 'MarkerFaceColor', azul, 'MarkerSize', 10);
text(axP, cfg.rf.ap(1) + 0.8, cfg.rf.ap(2) + 0.9, 'Wi-Fi', 'Color', azul);
gente = plot(axP, nan, nan, 'ko', 'MarkerFaceColor', gris, 'MarkerSize', 9);
minero = plot(axP, nan, nan, 'ko', 'MarkerFaceColor', rojo, 'MarkerSize', 11);

% --- corte transversal en la posicion del minero ------------------------------
axC = ax_(f, [0.05 0.09 0.22 0.45]);
xlim(axC, [0 5]); ylim(axC, [0 4.1]); daspect(axC, [1 1 1]);
title(axC, 'Corte donde está el minero', 'Color', 'k'); xlabel(axC, 'ancho (m)'); ylabel(axC, 'altura (m)');
caja = patch(axC, nan(1,4), nan(1,4), [0.85 0.65 0.15], 'EdgeColor', 'k');
rc = plot(axC, [cfg.minero.y cfg.yLum], [cfg.minero.z cfg.zLum], 'k-', 'LineWidth', 1.6);
plot(axC, cfg.yLum, cfg.zLum, 'ks', 'MarkerFaceColor', [1 0.9 0.3], 'MarkerSize', 12);
plot(axC, [cfg.minero.y cfg.minero.y], [0 1.65], 'Color', rojo, 'LineWidth', 4);
casco = plot(axC, nan, nan, 'k', 'LineWidth', 4);

% --- senal en el tiempo ---------------------------------------------------------
axS = ax_(f, [0.33 0.33 0.40 0.21]);
set(axS, 'YScale', 'log'); ylim(axS, [1 1000]); xlim(axS, [-30 0]);
title(axS, 'Señal / ruido de la luz (últimos 30 s)', 'Color', 'k');
yline(axS, e.aMin, '--', 'Color', rojo, 'LineWidth', 1.3);
text(axS, -29, 2.5, 'bajo esta línea hay errores: el híbrido pasa a Wi-Fi', 'Color', rojo, 'FontSize', 9);
lS = plot(axS, nan, nan, 'k-', 'LineWidth', 1.4);
axG = ax_(f, [0.33 0.09 0.40 0.17]);
xlim(axG, [-30 0]); ylim(axG, [0 10.5]);
title(axG, 'Datos útiles (Mb/s): negro = solo luz, azul = híbrido', 'Color', 'k'); xlabel(axG, 'segundos');
lV = plot(axG, nan, nan, 'k-', 'LineWidth', 1.5);
lH = plot(axG, nan, nan, '-', 'Color', azul, 'LineWidth', 2);

% --- barras -----------------------------------------------------------------------
axB = ax_(f, [0.83 0.09 0.14 0.45]);
nombres = {'1 cercana', 'todas', 'selección', 'Wi-Fi', 'híbrido'};
barras = barh(axB, 1:5, zeros(1,5), 0.6, 'FaceColor', gris);
set(axB, 'YTick', 1:5, 'YTickLabel', nombres, 'YDir', 'reverse'); xlim(axB, [0 10.5]);
title(axB, 'Goodput ahora (Mb/s)', 'Color', 'k');
estado = annotation(f, 'textbox', [0.33 0.555 0.64 0.045], 'String', '', 'EdgeColor', 'none', ...
    'FontSize', 13, 'FontWeight', 'bold', 'HorizontalAlignment', 'center', 'Color', 'k');

% --- bucle -------------------------------------------------------------------------
paso = max(1, round(o.Velocidad/20/cfg.dt));            % 20 cuadros por segundo
k0 = round(t0/cfg.dt) + 1;
kk = k0 : paso : min(numel(env.t), k0 + round(o.Duracion/cfg.dt) - 1);
if ~isempty(o.Foto), kk = k0 + round(o.Foto/cfg.dt); end
if o.Video
    dirV = fullfile(raiz, '..', 'resultados', 'video');
    if ~exist(dirV, 'dir'), mkdir(dirV); end
    archivo = o.Archivo; if isempty(archivo), archivo = fullfile(dirV, 'demo_realista.mp4'); end
    vw = VideoWriter(archivo, 'MPEG-4'); vw.FrameRate = 20; vw.Quality = 90; open(vw);
    limpiar = onCleanup(@() close(vw));
end
ancho = cfg.lhd.largo/2; semi = cfg.lhd.ancho/2;
vivo = ~o.Video && isempty(o.Foto);
inicio = tic; j = 1;
while j <= numel(kk)
    if ~ishandle(f), return; end
    k = kk(j);
    tau = env.t(k) - env.nube.t0;
    C = e.conc*ones(size(xc));
    if tau >= 0
        s = sqrt(cfg.nube.s0^2 + 2*cfg.nube.D*tau);
        C = C + env.nube.C0*cfg.nube.s0/s * exp(-(xc - env.nube.x0 - cfg.nube.u*tau).^2/(2*s^2));
    end
    set(nube, 'CData', [C; C]);
    xm = env.xm(k);
    set(minero, 'XData', xm, 'YData', cfg.minero.y);
    set(gente, 'XData', env.xp(k,:), 'YData', env.yp(k,:));
    xv = env.xv(k);
    if isnan(xv)
        set(veh, 'XData', nan(1,4), 'YData', nan(1,4)); set(vehTxt, 'Position', [-50 0 0]);
    else
        set(veh, 'XData', xv + [-ancho ancho ancho -ancho], 'YData', cfg.lhd.yc + [-semi -semi semi semi]);
        set(vehTxt, 'Position', [xv cfg.lhd.yc + 1 0]);
        vehTxt.Visible = xv > 2 && xv < cfg.L - 2;
    end
    for i = 1:numel(xLum)
        d = norm([xLum(i) cfg.yLum cfg.zLum] - env.rx(k,:));
        cosRx = dot([xLum(i) cfg.yLum cfg.zLum] - env.rx(k,:), env.n(k,:))/d;
        dentro = cosRx >= cosd(cfg.FOV);
        if tr.can.libre(k,i)
            set(rayo(i), 'XData', [xLum(i) xm], 'YData', [cfg.yLum cfg.minero.y], 'Color', 'k', 'LineStyle', '-');
        elseif dentro
            set(rayo(i), 'XData', [xLum(i) xm], 'YData', [cfg.yLum cfg.minero.y], 'Color', rojo, 'LineStyle', ':');
        else
            set(rayo(i), 'XData', nan, 'YData', nan);
        end
    end
    if tr.usaW(k)
        set(wifi, 'XData', [cfg.rf.ap(1) xm], 'YData', [cfg.rf.ap(2)+0.9 cfg.minero.y]);
    else
        set(wifi, 'XData', nan, 'YData', nan);
    end
    set(tit, 'String', sprintf(['t = %5.1f s    línea negra: luz directa    punteada roja: tapada    ' ...
        'gris: polvo (%.0f mg/m^3 junto al minero)'], env.t(k) - t0, interp1(xc, C, xm)));

    if ~isnan(xv) && abs(xm - xv) <= ancho
        set(caja, 'XData', cfg.lhd.yc + [-semi semi semi -semi], 'YData', [0 0 cfg.lhd.alto cfg.lhd.alto]);
    else
        set(caja, 'XData', nan(1,4), 'YData', nan(1,4));
    end
    [~, i] = min(abs(xLum - xm));
    if tr.can.libre(k,i), set(rc, 'Color', 'k', 'LineStyle', '-'); else, set(rc, 'Color', rojo, 'LineStyle', ':'); end
    inc = env.n(k,2)/env.n(k,3);
    set(casco, 'XData', cfg.minero.y + [-0.3 0.3], 'YData', cfg.minero.z + 0.3*inc*[1 -1]);

    v = max(1, k - round(30/cfg.dt)) : k;
    set(lS, 'XData', env.t(v) - env.t(k), 'YData', max(a(v), 1));
    set(lV, 'XData', env.t(v) - env.t(k), 'YData', gp(v,2));
    set(lH, 'XData', env.t(v) - env.t(k), 'YData', gp(v,5));
    set(barras, 'YData', gp(k,:));
    if tr.usaW(k), set(estado, 'String', 'El híbrido está usando WI-FI', 'Color', azul);
    else,          set(estado, 'String', 'El híbrido está usando LUZ (VLC)', 'Color', 'k'); end
    drawnow;
    if o.Video
        im = print(f, '-RGBImage', '-r96');
        writeVideo(vw, imresize_(im, [720 1280]));
    end
    if vivo     % el reloj manda: espera si va adelantado, salta si va atrasado
        if j == 1, inicio = tic; end     % el primer dibujo tarda: no cuenta
        porCuadro = paso*cfg.dt/o.Velocidad;
        pause(max(0, j*porCuadro - toc(inicio)));
        j = max(j + 1, floor(toc(inicio)/porCuadro) + 1);
    else
        j = j + 1;
    end
end
if vivo
    fprintf('%.0f s de operacion mostrados en %.1f s.\n', numel(kk)*paso*cfg.dt, toc(inicio));
end
if ~isempty(o.Foto), exportgraphics(f, o.Archivo, 'Resolution', 110); close(f); end
end

function ax = ax_(f, pos)
ax = axes(f, 'Position', pos); hold(ax, 'on'); box(ax, 'on');
set(ax, 'Color', 'w', 'XColor', 'k', 'YColor', 'k', 'FontSize', 10, 'YDir', 'normal', 'Layer', 'top');
end

function B = imresize_(A, tam)
% Reescalado por vecino mas cercano, sin toolboxes.
fi = round(linspace(1, size(A,1), tam(1))); co = round(linspace(1, size(A,2), tam(2)));
B = A(fi, co, :);
end
