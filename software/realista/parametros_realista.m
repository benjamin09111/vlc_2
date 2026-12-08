function cfg = parametros_realista()
%PARAMETROS_REALISTA  Parametros del modelo dinamico de la galeria (version 2).
%
%   Parte de parametros() (sistema optico y ruido de [PJ2020]) y define
%   la geometria, el movimiento y el entorno variable en el tiempo.
%   Cada valor indica su origen:
%     [PJ2020]   Palacios Jativa et al., IEEE Access 8, 2020.
%     [Sandvik]  Ficha del cargador LHD Toro LH517i: 11.5 x 3.1 x 2.8 m,
%                velocidad maxima 29.7 km/h.
%     [Solis25]  Solis et al., Sensors 25(9):2890, 2025 (acimut uniforme del casco).
%     [Graham08] Graham et al., Arch. Phys. Med. Rehabil. 89, 2008 (marcha ~1 m/s).
%     [geom]     Se deduce de la geometria.
%     SUPUESTO   Sin medicion ni fuente verificada; se barre o se declara.
cfg = parametros();
cfg.semilla = 20261208;

% --- Geometria 3D ------------------------------------------------------------
cfg.L = 60;                     % m, tramo de galeria simulado (SUPUESTO)
cfg.sala = [cfg.L 5 4];         % ancho y alto: SUPUESTO (galeria mecanizada)
cfg.zLum = 3.8;                 % m, luminaria bajo el techo (SUPUESTO)
cfg.yLum = 2.5;                 % m, eje de la galeria
cfg.resMalla = 1;               % m, elemento de las reflexiones 2.a y siguientes (R-13)
cfg.separacion = 10;            % m. [geom] con FOV 70 y 2 m sobre el casco hay
                                % linea de vista hasta 2*tan(70) = 5.5 m en planta
cfg.Plum = 10;                  % W opticos por luminaria [PJ2020]

% --- Minero con el receptor en el casco --------------------------------------
cfg.minero.y = 0.6;             % m, camina junto a la pared (SUPUESTO)
cfg.minero.z = 1.8;             % m, altura del casco [PJ2020]
cfg.minero.v = 1.0;             % m/s [Graham08]
cfg.minero.xLim = [1 cfg.L-1];  % m, ida y vuelta
cfg.casco.sigmaTilt = 10;       % grados, desviacion de cada componente (SUPUESTO; se barre)
cfg.casco.tauTilt = 1.0;        % s, tiempo de correlacion del movimiento (SUPUESTO)

% --- Cargadores LHD ------------------------------------------------------------
cfg.lhd.largo = 11.5;           % m [Sandvik]
cfg.lhd.ancho = 3.1;            % m [Sandvik]
cfg.lhd.alto = 2.8;             % m [Sandvik]
cfg.lhd.yc = 2.9;               % m, deja 1.35 m de paso al peaton (SUPUESTO)
cfg.lhd.vKmh = [5 15];          % km/h (SUPUESTO, bajo el maximo de 29.7 [Sandvik])
cfg.lhd.maxPorHora = 60;        % tasa maxima simulada (las menores por adelgazamiento)
cfg.lhd.holgura = 2;            % s entre un cargador y el siguiente: un solo carril [geom]
cfg.lhd.Ibg_focos = 50e-6;      % A, focos cuando el cargador viene de frente (SUPUESTO)

% --- Otras personas ------------------------------------------------------------
cfg.persona.diametro = 0.5;     % m (SUPUESTO)
cfg.persona.alto = [1.7 1.9];   % m con casco (SUPUESTO)
cfg.persona.v = [0.8 1.2];      % m/s, en torno a [Graham08]
cfg.persona.y = [0.4 1.2];      % m, pasillo peatonal (SUPUESTO)
cfg.persona.max = 6;

% --- Polvo: fondo uniforme + nube que avanza con el aire -----------------------
% Solucion de la ecuacion de adveccion-difusion en 1D para una carga puntual:
%   C(x,t) = C0 (s0/s) exp(-(x - x0 - u t)^2 / (2 s^2)),   s^2 = s0^2 + 2 D t
cfg.nube.u = 1.0;               % m/s, velocidad del aire (SUPUESTO)
cfg.nube.D = 1.0;               % m^2/s, dispersion longitudinal (SUPUESTO)
cfg.nube.s0 = 3.0;              % m, largo inicial de la nube (SUPUESTO)
cfg.nube.tEvento = [60 400];    % s, instante en que se genera
cfg.nube.xEvento = [0 30];      % m, punto de generacion
cfg.nube.nCuad = 9;             % puntos de cuadratura a lo largo de cada rayo

% --- Receptor y paquetes --------------------------------------------------------
cfg.nPreambulo = 4;             % bits '1' y 4 '0' de cabecera para estimar el umbral
cfg.dt = 0.05;                  % s entre paquetes evaluados: un cargador a
                                % 15 km/h avanza 0.21 m [geom]
cfg.T = 600;                    % s por replica: cruza el tramo ida y vuelta ~5 veces
cfg.R_rep = 30;                 % replicas (ver prueba de convergencia)

% --- Wi-Fi: punto de acceso al centro del tramo --------------------------------
cfg.rf.ap = [cfg.L/2 cfg.yLum cfg.zLum];
cfg.rf.dcorSombra = 5;          % m, correlacion espacial del sombreado (SUPUESTO)
end
