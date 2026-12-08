function k = extincion_polvo(cfg)
%EXTINCION_POLVO  Extincion especifica del polvo (1/m por mg/m^3).
%
%   Particulas esfericas de un solo tamano (Beer-Lambert):
%     alpha = 3 Qext C / (4 rho r),   C en kg/m^3,
%   y la transmision a lo largo de una distancia d es exp(-alpha d). Qext y r
%   segun [Li2024]; la densidad es un supuesto. No es un modelo de Mie espectral.
k = (3 * cfg.polvo.Qext * 1e-6) / ...
    (4 * cfg.polvo.densidad_kgm3 * cfg.polvo.radio_m);
end
