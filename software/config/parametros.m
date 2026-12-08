function cfg = parametros()
%PARAMETROS  Sistema optico, ruido, termica, polvo y radio, con su origen.
%
%   La geometria, el movimiento y el entorno variable de la galeria estan en
%   realista/parametros_realista.m, que parte de estos valores.
%
%   Origen:  [PJ2020] Palacios Jativa et al., IEEE Access 8, 2020.
%            [Li2024] Li et al., Applied Optics 63(14), 2024.
%            [802.11n] IEEE Std 802.11n-2009.
%            [Tanghe2008] IEEE Trans. Wireless Commun. 7(7), 2008.
%            SUPUESTO = valor sin respaldo de medicion.

% --- Transmisor y receptor optico [PJ2020, Tabla 3] ---------------------------
cfg.Ptotal = 10;                % W opticos por luminaria
cfg.Apd = 1.0e-4;               % m^2, area del fotodiodo (1 cm^2)
cfg.R = 0.53;                   % A/W, responsividad
cfg.phiHalf = 60;               % grados, semiangulo a media potencia
cfg.FOV = 70;                   % grados, semiangulo del campo de vision
cfg.eta = 1.5;                  % indice de refraccion del concentrador
cfg.filterGain = 1;
cfg.concentratorGain = cfg.eta^2 / sind(cfg.FOV)^2;

% --- Enlace de datos ----------------------------------------------------------
cfg.Rb = 10e6;                  % bit/s (SUPUESTO)
cfg.packetBits = 128;           % bits de datos por paquete (SUPUESTO)
cfg.basePilotBits = 8;          % cabecera de todos los sistemas
cfg.adaptExtraPilotBits = 16;   % cabecera adicional del selector (SUPUESTO)

% --- Medicion del canal para seleccionar y conmutar (SUPUESTOS) ---------------
cfg.csiUpdate_s = 0.12;         % s, periodo de medicion
cfg.feedbackDelay_s = 0.06;     % s, retardo
cfg.csiRelativeNoise = 0.08;    % error relativo
cfg.hysteresis = 0.05;          % histeresis relativa
cfg.switchOutage_s = 0.025;     % s sin datos al cambiar de luminaria

% --- Ruido del receptor [PJ2020, Tabla 3; Komine y Nakagawa 2004] -------------
cfg.ruido.q = 1.6e-19;          % C
cfg.ruido.kB = 1.38e-23;        % J/K
cfg.ruido.G = 10;               % ganancia en lazo abierto
cfg.ruido.Gamma = 1.5;          % factor de ruido del canal del FET
cfg.ruido.gm = 0.03;            % S, transconductancia del FET
cfg.ruido.Cpd = 112e-8;         % F/m^2 (112 pF/cm^2)
cfg.ruido.I2 = 0.562;           % factores de ancho de banda de ruido
cfg.ruido.I3 = 0.0868;
cfg.ruido.Ibg = 10e-9;          % A, corriente de fondo
cfg.ruido.Id0 = 1e-9;           % A a 25 C, corriente oscura (SUPUESTO)

% --- Modelo termico del LED (SUPUESTOS) ---------------------------------------
cfg.termico.Tref_C = 25;        % C
cfg.termico.etaOpt0 = 0.30;     % eficiencia optica a 25 C
cfg.termico.kT = 0.004;         % 1/K, caida relativa del flujo
cfg.termico.Rth_std = 1.5;      % K/W, juntura-ambiente

% --- Polvo ---------------------------------------------------------------------
cfg.polvo.Qext = 2.2;           % eficiencia de extincion [Li2024]
cfg.polvo.radio_m = 2e-6;       % radio de particula [Li2024]
cfg.polvo.densidad_kgm3 = 1500; % SUPUESTO

% --- Reflexiones ----------------------------------------------------------------
cfg.nlos.rho = 0.6;             % reflectividad de pared [PJ2020]; se barre
cfg.nlos.resolucion_m = 0.5;    % lado del elemento en la primera reflexion

% --- Wi-Fi 2.4 GHz, IEEE 802.11n, 20 MHz, un flujo -----------------------------
cfg.rf.freq_Hz = 2.4e9;
cfg.rf.tx_dBm = 20;                   % 100 mW
cfg.rf.bandwidth_Hz = 20e6;
cfg.rf.noiseFigure_dB = 7;            % SUPUESTO
cfg.rf.d0_m = 1;
cfg.rf.PL0_dB = 20*log10(4*pi*cfg.rf.freq_Hz*cfg.rf.d0_m/299792458);
cfg.rf.pathExponent = 2.2;            % SUPUESTO en el rango de [Tanghe2008]
cfg.rf.shadowSigma_dB = 5;            % SUPUESTO en el rango de [Tanghe2008]
cfg.rf.obstacleLoss_dB = 15;          % dB, maquina metalica (SUPUESTO)
cfg.rf.macEfficiency = 0.65;          % SUPUESTO
cfg.rf.mcsRate_Mbps = [6.5 13 19.5 26 39 52 58.5 65];       % [802.11n]
cfg.rf.mcsSens_dBm  = [-82 -79 -77 -74 -70 -66 -65 -64];    % [802.11n]
cfg.rf.mcsBitsSym   = [1 2 2 4 4 6 6 6];
end
