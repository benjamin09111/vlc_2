function pruebas_realista()
%PRUEBAS_REALISTA  Verificaciones del modelo dinamico. Falla con error.
raiz = fileparts(fileparts(mfilename('fullpath')));
addpath(genpath(raiz));
cfg = parametros_realista();
rng(1);
ok = @(id, cond, msg) comprobar(id, cond, msg);

% 1. Segmento-caja vectorizado frente a interseccion_aabb
N = 2000;
p0 = 10*rand(N,3); p1 = 10*rand(N,3); bmin = 6*rand(N,3); bmax = bmin + 4*rand(N,3);
ref = false(N,1); for k = 1:N, ref(k) = interseccion_aabb(p0(k,:), p1(k,:), bmin(k,:), bmax(k,:)); end
ok('R-01', isequal(ref, corta_caja(p0, p1, bmin, bmax)), sprintf('caja: %d/%d coinciden', N, N));

% 2. Cilindro movil frente a bloquea_cilindro
A = [5 2.5 3.8]; B = [10*rand(300,1), 5*rand(300,1), 1.8*ones(300,1)];
x = 10*rand(300,1); y = 1.0; w = 0.8; h = 2.5;
ref = false(300,1); for k = 1:300, ref(k) = bloquea_cilindro(A, B(k,:), x(k), y, w, h); end
ok('R-02', isequal(ref, corta_cilindro(A, B, x, y, w/2, h)), 'cilindro movil: 300 casos');

% 3. LOS dinamica sin inclinacion ni obstaculos frente a canal_los; NLOS frente a canal_nlos
tab = tabla_reflexiones(cfg, 5, 0.6, 1);
esc = escenarios_realistas(); e0 = esc(1); e0.tilt = 0;
env = entorno_dinamico(cfg, e0, 1);
can = canal_instantaneo(cfg, e0, env, tab);
k = find(abs(env.xm - round(env.xm)) < 1e-9, 1);
if isempty(k), [~, k] = min(abs(env.xm - round(env.xm))); end
rx = env.rx(k,:);
H = canal_los([5 cfg.yLum cfg.zLum], rx, cfg);
g = canal_nlos([5 cfg.yLum cfg.zLum], [0 0 -1], rx, [0 0 1], paredes_caja(cfg.sala, cfg.nlos.rho), cfg, cfg.nlos.resolucion_m);
esperado = cfg.Plum * can.fT * (H + sum(g));
ok('R-03', abs(can.P(k,1) - esperado)/esperado < 0.02, sprintf('canal dinamico vs estatico: %.2g %%', 100*abs(can.P(k,1)-esperado)/esperado));

% 4. BER y paquete semianaliticos frente a simulacion bit a bit
s0 = 1; s1 = 1.2;
for a = [3 6 8]
    M = 20000; L = 128; n = cfg.nPreambulo;
    Th = ((a + s1*randn(M,n))*ones(n,1)/n + (s0*randn(M,n))*ones(n,1)/n) / 2;
    bits = rand(M,L) < 0.5;
    rxs = a*bits + (s0 + (s1-s0)*bits).*randn(M,L);
    err = sum((rxs > Th) ~= bits, 2);
    [pe, pOk] = ber_ook(a, s0, s1, n, L);
    ok('R-04', abs(mean(err)/L - pe)/pe < 0.05 && abs(mean(err == 0) - pOk) < 0.012, ...
        sprintf('a=%g: BER %.3g vs %.3g; paquete %.3f vs %.3f', a, mean(err)/L, pe, mean(err==0), pOk));
end

% 5. La nube conserva la masa
t = 60; sg = sqrt(cfg.nube.s0^2 + 2*cfg.nube.D*t); xx = -200:0.05:300;
masa = trapz(xx, cfg.nube.s0/sg * exp(-(xx - cfg.nube.u*t).^2/(2*sg^2)));
ok('R-05', abs(masa - cfg.nube.s0*sqrt(2*pi)) < 1e-6, 'masa de la nube constante');

% 6. Cargadores: nunca saltan y respetan la velocidad
e = esc(strcmp({esc.nombre}, 'T_trafico_60'));
env = entorno_dinamico(cfg, e, 3);
dx = abs(diff(env.xv)); mismo = diff(env.dirv) == 0 & ~isnan(dx);
ok('R-06', max(dx(mismo)) <= cfg.lhd.vKmh(2)/3.6*cfg.dt + 1e-9, ...
    sprintf('avance maximo por paso %.3f m; cargador presente %.0f %% del tiempo', max(dx(mismo)), 100*mean(~isnan(env.xv))));

% 7. Wi-Fi movil frente a enlace_wifi
c2 = cfg; c2.rx = [13 0.6 1.8];
w1 = enlace_wifi(true, 3, 40, c2);
w2 = wifi_movil(cfg, norm(c2.rx - cfg.rf.ap), 3, true, 40);
ok('R-07', abs(w1.ber - w2.ber) < 1e-12 && w1.disponible == w2.disponible && w1.tasa == w2.tasa, 'Wi-Fi movil = Wi-Fi base');

% 8. Convergencia del paso temporal
tab = tabla_reflexiones(cfg, 5:10:55);
r1 = simular_replica(cfg, e, tab, 1);
c2 = cfg; c2.dt = cfg.dt/2;
r2 = simular_replica(c2, e, tab, 1);
ok('R-08', max(abs(r1.gp([1 2 4 5]) - r2.gp([1 2 4 5]))) < 0.1, ...
    sprintf('paso %.3f vs %.3f s: diferencia maxima de Goodput %.3f Mb/s', cfg.dt, c2.dt, max(abs(r1.gp([1 2 4 5])-r2.gp([1 2 4 5])))));
% 9. Canal definido en todo el recorrido del cargador, incluidos los extremos
env = entorno_dinamico(cfg, e, 1);
finV = cfg.L + cfg.lhd.largo/2;
env.xv(1:4) = [-cfg.lhd.largo/2; -cfg.lhd.largo/2 + 0.01; finV - 0.01; finV];
env.dirv(1:4) = 1;
can = canal_instantaneo(cfg, e, env, tab);
ok('R-09', all(isfinite(can.P(:))) && all(can.P(:) >= 0), 'sin NaN ni potencias negativas');
env = entorno_dinamico(cfg, e, 2);
d = hypot(env.xp - env.xm, env.yp - cfg.minero.y);
ok('R-12', min(d(:)) >= 0.6 - 1e-9, sprintf('ninguna persona atraviesa al minero (distancia minima %.2f m)', min(d(:))));

% 10. Todos los ordenes de reflexion frente a solo la primera (centro del tramo)
tn = tabla_reflexiones(cfg, 5:10:55, [0.04 0.6]);
t1 = tabla_reflexiones(cfg, 5:10:55, [0.04 0.6], 1);
r04 = tn.G0(31,3,1)/t1.G0(31,3,1); r60 = tn.G0(31,3,2)/t1.G0(31,3,2);
ok('R-10', r04 > 1 && r04 < 3 && r60 > r04, sprintf('todas/primera: %.2f (rho 0.04), %.2f (rho 0.6)', r04, r60));
% 11. La suma de reflejos queda acotada: bajo la ganancia directa a la vertical
H0 = canal_los([5 cfg.yLum cfg.zLum], [5 cfg.yLum cfg.minero.z], cfg);
ok('R-11', all(tn.G0(:) >= 0) && max(tn.G0(:)) < H0, sprintf('reflejo maximo = %.0f %% del directo vertical', 100*max(tn.G0(:))/H0));

% 13. Malla de las reflexiones siguientes: 1 m frente a 0.5 m (sin cargador)
c3 = cfg; c3.soloSinCargador = true;
ta = tabla_reflexiones(c3, 5:10:55, [0.04 0.6]);
c3.resMalla = 0.5;
tb = tabla_reflexiones(c3, 5:10:55, [0.04 0.6]);
dif = abs(sum(ta.G0, 2) - sum(tb.G0, 2)) ./ sum(tb.G0, 2);
dif = max(dif(6:56, 1, :), [], 'all');
ok('R-13', dif < 0.02, sprintf('malla 1 m vs 0.5 m: diferencia maxima %.1f %%', 100*dif));

% 14. Comparacion externa: tunel de referencia de [PJ2020]
a = escenario_referencia(0.10, 'SinFactorPi', true);     % expresion impresa en [PJ2020]
razon = 100*a.razonLosNlos;
ok('R-14', abs(a.tauLos*1e9 - 9.16) < 0.05 && abs(razon - 11.47)/11.47 < 0.15, ...
    sprintf('[PJ2020]: retardo directo %.2f ns (9.16); reflejado/directo %.1f %% (11.47); ganancia directa %.3g', ...
    a.tauLos*1e9, razon, a.gLos));

% 15. Numero de replicas: promedio de 30 frente a 100 (escenario combinado)
E = escenarios_realistas(); e = E(strcmp({E.nombre}, 'C_combinado'));
tab = tabla_reflexiones(cfg, 5:10:55, e.rho, Inf, e.conc);
gp = zeros(100, 5);
for r = 1:100, res = simular_replica(cfg, e, tab, r); gp(r,:) = res.gp; end
dif = max(abs(mean(gp(1:cfg.R_rep,:)) - mean(gp)));
ok('R-15', dif < 0.05, sprintf('30 vs 100 replicas: diferencia maxima de Goodput %.3f Mb/s', dif));
fprintf('Todas las pruebas del modelo dinamico pasaron.\n');
end

function comprobar(id, cond, msg)
if cond, fprintf('  OK   %s  %s\n', id, msg);
else, error('FALLA %s: %s', id, msg); end
end
