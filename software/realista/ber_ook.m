function [pe, pOk] = ber_ook(A, s0, s1, nPre, L)
%BER_OOK  Probabilidad de error de bit y de paquete con umbral estimado.
%
%   [pe, pOk] = BER_OOK(A, s0, s1, nPre, L)
%     A       corriente de senal del bit '1' (A), vector columna
%     s0, s1  ruido RMS en '0' y '1' (A)
%     nPre    bits '1' (y otros tantos '0') de cabecera usados para el umbral
%     L       bits utiles del paquete
%   El receptor estima el umbral como la media de los niveles de la cabecera:
%     Th ~ N(A/2, (s0^2 + s1^2) / (4 nPre))
%   Dado Th, pe = [Q(Th/s0) + Q((A-Th)/s1)] / 2 y el paquete llega sin errores
%   con (1-pe)^L. Se promedia sobre Th con cuadratura de Gauss-Hermite.
persistent z w
if isempty(z)
    n = 21;                                   % cuadratura para N(0,1) (Golub-Welsch)
    J = diag(sqrt(1:n-1), 1); J = J + J';
    [V, D] = eig(J);
    z = diag(D)'; w = V(1,:).^2;
end
A = A(:); s0 = s0(:); s1 = s1(:);
assert(~any(isnan([A; s0; s1])), 'ber_ook:nan', 'Canal o ruido con NaN.');
Th = A/2 + sqrt((s0.^2 + s1.^2)/(4*nPre)) * z;
p = 0.25*erfc(Th./(sqrt(2)*s0)) + 0.25*erfc((A - Th)./(sqrt(2)*s1));
p = min(p, 1);
pe = p * w';
pOk = exp(L*log1p(-min(p, 1 - 1e-15))) * w';
end
