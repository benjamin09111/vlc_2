function w = wifi_movil(cfg, d, sombra_dB, bloqueado, emi_dB)
%WIFI_MOVIL  Enlace Wi-Fi 802.11n de enlace_wifi.m con distancia variable.
%   d, sombra_dB, bloqueado: K x 1. Devuelve ber, tasa (Mb/s) y disponible.
r = cfg.rf;
PL = r.PL0_dB + 10*r.pathExponent*log10(d/r.d0_m) + sombra_dB + r.obstacleLoss_dB*bloqueado;
Pr = r.tx_dBm - PL;
piso = -174 + 10*log10(r.bandwidth_Hz) + r.noiseFigure_dB;
snr = 10.^((Pr - piso - emi_dB)/10);
mcs = zeros(size(d));
for m = 1:numel(r.mcsSens_dBm), mcs(Pr >= r.mcsSens_dBm(m) + emi_dB) = m; end
ber = 0.5*ones(size(d)); tasa = zeros(size(d));
for m = 1:numel(r.mcsSens_dBm)
    s = mcs == m;
    if ~any(s), continue; end
    k = r.mcsBitsSym(m);
    if k == 1
        ber(s) = 0.5*erfc(sqrt(snr(s)));
    else
        M = 2^k;
        ber(s) = min(0.5, 4*(1-1/sqrt(M))*0.5*erfc(sqrt(3*snr(s)/(M-1))/sqrt(2))/k);
    end
    tasa(s) = min(cfg.Rb/1e6, r.macEfficiency*r.mcsRate_Mbps(m));
end
w.ber = ber; w.tasa = tasa; w.disponible = mcs > 0;
end
