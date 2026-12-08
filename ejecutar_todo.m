function ejecutar_todo(conVideo)
%EJECUTAR_TODO  Replica todos los resultados del proyecto.
%
%   ejecutar_todo         pruebas, resultados.csv, escenarios.csv y figuras
%   ejecutar_todo(true)   ademas graba el video de la simulacion (varios minutos)
%
%   Solo requiere MATLAB (sin toolboxes).
if nargin < 1, conVideo = false; end
raiz = fileparts(mfilename('fullpath'));
addpath(genpath(fullfile(raiz, 'software')));
reloj = tic;
fprintf('\n== 1/4  Pruebas de verificacion ==\n');     pruebas_realista();
fprintf('\n== 2/4  Escenarios (resultados.csv) ==\n'); ejecutar_realista();
fprintf('\n== 3/4  Figuras (resultados/figuras) ==\n'); figuras_realista();
demo_realista('Foto', 93, 'Archivo', fullfile(raiz, 'resultados', 'figuras', 'captura_simulacion.png'));
if conVideo
    fprintf('\n== 4/4  Video (resultados/video) ==\n'); demo_realista('Video', true);
else
    fprintf('\n== 4/4  Video omitido: ejecutar_todo(true) para grabarlo ==\n');
end
fprintf('\nListo en %.0f min. Simulacion en vivo: demo_realista\n', toc(reloj)/60);
end
