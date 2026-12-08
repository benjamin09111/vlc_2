function esc = escenarios_realistas()
%ESCENARIOS_REALISTAS  Un factor a la vez sobre la referencia, mas combinados.
%   veh      cargadores por hora            pers     otras personas
%   conc     polvo uniforme (mg/m^3)        nube     pico de la nube de polvo (mg/m^3)
%   lente    transmitancia de los lentes    Ta       temperatura ambiente (C)
%   emi      elevacion de ruido Wi-Fi (dB)  tilt     inclinacion del casco (grados)
%   sep      separacion entre luminarias (m)
%   rho      reflectividad de las paredes (0.6 = PJ2020; 0.04 = carbon medido)
%   Plum     potencia optica por luminaria (W)
%   aMin     senal/ruido minimo del hibrido (12 = BER 1e-9)
base = struct('nombre', 'R0_referencia', 'grupo', 'R0', 'veh', 0, 'pers', 0, 'conc', 0, ...
    'nube', 0, 'lente', 1, 'Ta', 25, 'emi', 0, 'tilt', 10, 'sep', 10, 'rho', 0.6, 'Plum', 10, 'aMin', 12);
esc = base;
    function agregar(nombre, grupo, varargin)
        e = base; e.nombre = nombre; e.grupo = grupo;
        for k = 1:2:numel(varargin), e.(varargin{k}) = varargin{k+1}; end
        esc(end+1) = e;
    end
for v = [10 30 60], agregar(sprintf('T_trafico_%02d', v), 'T', 'veh', v, 'pers', 3); end
for c = [600 1000 1200 1500], agregar(sprintf('P_polvo_%04d', c), 'P', 'conc', c); end
for c = [1500 3000], agregar(sprintf('N_nube_%04d', c), 'N', 'nube', c); end
agregar('L_lente_0.6', 'L', 'lente', 0.6);
agregar('K_temp_45', 'K', 'Ta', 45);
for a = [0 20], agregar(sprintf('H_casco_%02d', a), 'H', 'tilt', a); end
for s = [7.5 5], agregar(sprintf('S_sep_%.1f', s), 'S', 'sep', s, 'veh', 30, 'pers', 3); end
for p = [0.3 0.1 0.04 0]
    agregar(sprintf('W_pared_%.2f', p), 'W', 'rho', p, 'veh', 30, 'pers', 3);
end
for e = [30 40 50], agregar(sprintf('E_emi_%02d', e), 'E', 'emi', e); end
comb = {'veh', 30, 'pers', 3, 'nube', 3000, 'conc', 600, 'lente', 0.6, 'Ta', 45};
agregar('C_combinado', 'C', comb{:});
agregar('C_combinado_emi40', 'C', comb{:}, 'emi', 40);
agregar('C_combinado_pared0.1', 'C', comb{:}, 'rho', 0.1);
agregar('C_combinado_carbon', 'C', comb{:}, 'rho', 0.04);
agregar('C_combinado_carbon_emi40', 'C', comb{:}, 'rho', 0.04, 'emi', 40);
agregar('W_carbon_sin_trafico', 'W0', 'rho', 0.04);
agregar('H_casco_30', 'H', 'tilt', 30);
for s = [7.5 5]
    agregar(sprintf('S_oscura_%.1f', s), 'S2', comb{:}, 'rho', 0.1, 'sep', s);
end
% sensibilidad: potencia y umbral del hibrido, en el combinado con paredes oscuras
for w = [5 15 20]
    agregar(sprintf('Q_potencia_%02d', w), 'Q', comb{:}, 'rho', 0.1, 'Plum', w);
end
for a = [6 9 15 18]
    agregar(sprintf('U_umbral_%02d', a), 'U', comb{:}, 'rho', 0.1, 'aMin', a);
end
end
