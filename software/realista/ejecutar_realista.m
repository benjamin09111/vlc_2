function T = ejecutar_realista(varargin)
%EJECUTAR_REALISTA  Corre todos los escenarios del modelo dinamico.
%
%   T = EJECUTAR_REALISTA() escribe en la raiz del repositorio
%     resultados.csv  BER y Goodput de cada escenario y sistema
%     escenarios.csv  valores de cada escenario
%   Opciones: 'Replicas' (cfg.R_rep), 'Guardar' (true).
p = inputParser;
addParameter(p, 'Replicas', [], @isnumeric);
addParameter(p, 'Guardar', true, @islogical);
parse(p, varargin{:});
raiz = fileparts(fileparts(mfilename('fullpath')));
addpath(genpath(raiz));
cfg = parametros_realista();
R = cfg.R_rep; if ~isempty(p.Results.Replicas), R = p.Results.Replicas; end
esc = escenarios_realistas();
sis = {'Luminaria cercana', 'Todas (misma senal)', 'Seleccion medida', 'Wi-Fi 2.4 GHz', 'Hibrido'};
seps = unique([esc.sep]);
tabs = cell(size(seps));
for i = 1:numel(seps)
    tic; xLum = seps(i)/2 : seps(i) : cfg.L - seps(i)/2;
    e = esc([esc.sep] == seps(i));
    medios = unique([[e.rho]' [e.conc]'], 'rows');
    tabs{i} = tabla_reflexiones(cfg, xLum, medios(:,1)', Inf, medios(:,2)');
    fprintf('Reflexiones, separacion %.1f m (%d luminarias): %.0f s\n', seps(i), numel(xLum), toc);
end
filas = {};
tic;
for e = 1:numel(esc)
    tab = tabs{seps == esc(e).sep};
    ber = NaN(R, 5); gp = zeros(R, 5); disp = zeros(R, 5); bl = zeros(R, 1); uw = zeros(R, 1);
    for r = 1:R
        res = simular_replica(cfg, esc(e), tab, r);
        ber(r,:) = res.ber; gp(r,:) = res.gp; disp(r,:) = res.disp;
        bl(r) = res.bloqueo; uw(r) = res.usaWifi;
    end
    for q = 1:5
        x = ber(~isnan(ber(:,q)), q);
        n = numel(x);
        filas(end+1, :) = {esc(e).nombre, esc(e).grupo, sis{q}, mean(x), 1.96*std(x)/sqrt(max(n,1)), ...
            mean(gp(:,q)), 1.96*std(gp(:,q))/sqrt(R), 100*mean(disp(:,q)), 100*mean(bl), 100*mean(uw)}; %#ok<AGROW>
    end
end
fprintf('%d escenarios x %d replicas en %.0f s\n', numel(esc), R, toc);
T = cell2table(filas, 'VariableNames', {'Escenario', 'Grupo', 'Sistema', 'BER', 'BER_semiIC95', ...
    'Goodput_Mbps', 'Goodput_semiIC95', 'Disponibilidad_pct', 'SinLineaDeVista_pct', 'HibridoEnWiFi_pct'});
if p.Results.Guardar
    writetable(T, fullfile(raiz, '..', 'resultados.csv'));
    E = struct2table(esc(:));
    E.Properties.VariableNames = {'Escenario', 'Grupo', 'Cargadores_por_hora', 'Personas', ...
        'Polvo_uniforme_mg_m3', 'Nube_pico_mg_m3', 'Transmitancia_lente', 'Temperatura_C', ...
        'EMI_WiFi_dB', 'Inclinacion_casco_grados', 'Separacion_luminarias_m', ...
        'Reflectividad_paredes', 'Potencia_luminaria_W', 'Umbral_hibrido'};
    writetable(E, fullfile(raiz, '..', 'escenarios.csv'));
end
end
