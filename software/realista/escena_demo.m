function [e, r, t0] = escena_demo(cfg)
%ESCENA_DEMO  Escenario, replica y ventana de 150 s para la demo y la figura temporal.
%   Combinado con paredes de roca oscura (rho = 0.1). Se elige la replica y la
%   ventana en que un cargador pasa junto al minero y la nube lo alcanza; es una
%   ilustracion, los resultados salen del promedio de todas las replicas.
E = escenarios_realistas();
e = E(strcmp({E.nombre}, 'C_combinado_pared0.1'));
mejor = -1; r = 1; t0 = 0;
for q = 1:30
    env = entorno_dinamico(cfg, e, q);
    cerca = ~isnan(env.xv) & abs(env.xv - env.xm) < 6;
    xn = env.nube.x0 + cfg.nube.u*(env.t - env.nube.t0);
    enNube = env.t >= env.nube.t0 & abs(xn - env.xm) < 4;
    for ini = 0:10:cfg.T-150
        k = env.t >= ini & env.t < ini + 150;
        p = min(sum(cerca & k)*cfg.dt, 12) + min(sum(enNube & k)*cfg.dt, 12);
        if p > mejor, mejor = p; r = q; t0 = ini; end
    end
end
end
