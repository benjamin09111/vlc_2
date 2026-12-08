function env = entorno_dinamico(cfg, esc, r)
%ENTORNO_DINAMICO  Movimiento y entorno de la replica r en cada instante.
%
%   Cada elemento usa su propio flujo aleatorio, de modo que cambiar un factor
%   del escenario no altera los demas (comparacion pareada).
t = (0:round(cfg.T/cfg.dt)-1)' * cfg.dt;
K = numel(t);
env.t = t;
flujo = @(j) RandStream('mt19937ar', 'Seed', cfg.semilla + 100*r + j);

% --- minero: ida y vuelta a velocidad constante ------------------------------
s = flujo(1);
largo = diff(cfg.minero.xLim);
fase = 2*largo*rand(s);
u = mod(cfg.minero.v*t + fase, 2*largo);
env.xm = cfg.minero.xLim(1) + min(u, 2*largo - u);
env.rx = [env.xm, cfg.minero.y*ones(K,1), cfg.minero.z*ones(K,1)];

% --- orientacion del casco: dos componentes AR(1) gaussianas ------------------
s = flujo(2);
a = exp(-cfg.dt/cfg.casco.tauTilt);
w = randn(s, K, 2);
z = zeros(K, 2); z(1,:) = w(1,:);
for k = 2:K, z(k,:) = a*z(k-1,:) + sqrt(1-a^2)*w(k,:); end
ang = esc.tilt * z;                          % grados
n = [tand(ang(:,1)), tand(ang(:,2)), ones(K,1)];
env.n = n ./ sqrt(sum(n.^2, 2));

% --- cargadores: Poisson, un solo carril --------------------------------------
s = flujo(3);
previo = 300;
lam = cfg.lhd.maxPorHora/3600;
tl = -previo; lleg = [];
while true
    tl = tl - log(rand(s))/lam;
    if tl > cfg.T, break; end
    lleg(end+1, :) = [tl, rand(s), rand(s), rand(s)];  %#ok<AGROW> instante, marca, velocidad, sentido
end
if ~isempty(lleg)
    lleg = lleg(lleg(:,2) <= esc.veh/cfg.lhd.maxPorHora, :);
end
env.xv = NaN(K, 1);                          % centro del cargador presente
env.dirv = zeros(K, 1);
libre = -Inf;
for j = 1:size(lleg, 1)
    v = (cfg.lhd.vKmh(1) + diff(cfg.lhd.vKmh)*lleg(j,3)) / 3.6;
    d = 1 - 2*(lleg(j,4) < 0.5);
    t0 = max(lleg(j,1), libre);
    dur = (cfg.L + cfg.lhd.largo) / v;
    libre = t0 + dur + cfg.lhd.holgura;
    k = t >= t0 & t < t0 + dur;
    if d > 0, env.xv(k) = v*(t(k)-t0) - cfg.lhd.largo/2;
    else,     env.xv(k) = cfg.L + cfg.lhd.largo/2 - v*(t(k)-t0); end
    env.dirv(k) = d;
end

% --- otras personas caminando ---------------------------------------------------
s = flujo(4);
P = cfg.persona.max;
v = cfg.persona.v(1) + diff(cfg.persona.v)*rand(s, 1, P);
f = 2*cfg.L*rand(s, 1, P);
y = cfg.persona.y(1) + diff(cfg.persona.y)*rand(s, 1, P);
h = cfg.persona.alto(1) + diff(cfg.persona.alto)*rand(s, 1, P);
n = esc.pers;
u = mod(t*v(1:n) + f(1:n), 2*cfg.L);
env.xp = min(u, 2*cfg.L - u);
env.yp = repmat(reshape(y(1:n), 1, n), K, 1); env.hp = h(1:n);
% al cruzarse con el minero se hacen a un lado (0.6 m entre ejes): no lo atraviesan
for p = 1:n
    cruce = abs(env.xp(:,p) - env.xm) < 1 & abs(env.yp(:,p) - cfg.minero.y) < 0.6;
    env.yp(cruce, p) = cfg.minero.y + 0.6;
end

% --- nube de polvo --------------------------------------------------------------
s = flujo(5);
env.nube.t0 = cfg.nube.tEvento(1) + diff(cfg.nube.tEvento)*rand(s);
env.nube.x0 = cfg.nube.xEvento(1) + diff(cfg.nube.xEvento)*rand(s);
env.nube.C0 = esc.nube;
end
