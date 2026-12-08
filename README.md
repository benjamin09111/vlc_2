# ¿Cuándo basta la luz? VLC en una galería de minería subterránea

Simulación en MATLAB de un enlace de **comunicación por luz visible (VLC)** en una mina, en tres dimensiones y en el tiempo: un trabajador camina con el receptor en el casco mientras pasan cargadores y personas, el casco se inclina y avanza una nube de polvo.

Proyecto del curso *Comunicaciones por luz visible para industrias inteligentes*, Universidad Diego Portales.
**Autores:** Benjamín Morales (benjamin.morales3@mail.udp.cl) y Philip Magna (philip.magna_d@mail.udp.cl).

![Captura de la simulación en tiempo real](resultados/figuras/captura_simulacion.png)

## Contenido del repositorio

| Archivo o carpeta | Qué es |
|---|---|
| [`presentacion/presentacion_vlc.pptx`](presentacion/presentacion_vlc.pptx) | Presentación del proyecto |
| [`resultados.csv`](resultados.csv) | **Todos los resultados**: BER y Goodput de 39 escenarios y 5 sistemas |
| [`escenarios.csv`](escenarios.csv) | Valores que definen cada escenario |
| [`ejecutar_todo.m`](ejecutar_todo.m) | Un solo comando que replica todo |
| [`software/`](software/) | Código del simulador |
| [`resultados/figuras/`](resultados/figuras/) | Gráficos (PNG y PDF) |
| [`resultados/video/demo_realista.mp4`](resultados/video/demo_realista.mp4) | Video de la simulación (50 s) |

## Cómo ejecutarlo

**Requisito:** MATLAB, sin toolboxes (probado en R2026a).

1. Descargar el repositorio:
   ```bash
   git clone https://github.com/benjamin09111/vlc_2.git
   ```
   (o botón **Code → Download ZIP** y descomprimir).
2. Abrir MATLAB y entrar en la carpeta del repositorio (la que contiene `ejecutar_todo.m`).
3. Replicar todos los resultados (unos 3 a 5 minutos):
   ```matlab
   ejecutar_todo
   ```
   Corre las pruebas, vuelve a escribir `resultados.csv` y `escenarios.csv`, y regenera los gráficos. La semilla aleatoria es fija, así que **los números salen idénticos** a los publicados.
4. Ver la simulación en vivo:
   ```matlab
   addpath(genpath('software'))
   demo_realista                    % en tiempo real
   demo_realista('Velocidad', 3)    % tres veces más rápido
   ```
5. (Opcional) Volver a grabar el video: `ejecutar_todo(true)`.

### Qué se ve en la simulación en vivo

* **Arriba:** la galería en planta. Cuadrados amarillos: luminarias. Punto rojo: el trabajador. Grises: otras personas. Rectángulo: cargador. Sombra gris: polvo.
* **Rayo negro:** llega luz directa. **Rojo punteado:** está tapada. **Línea azul:** el sistema híbrido está usando Wi-Fi.
* **Abajo:** corte transversal donde está el trabajador, señal respecto del ruido, datos útiles entregados y Goodput instantáneo de cada sistema.

La demo muestra una ventana de 150 s elegida porque contiene cruces con cargadores y la nube. Los resultados numéricos no salen de esa ventana sino del promedio de todas las repeticiones.

## Probar condiciones propias

Se parte de un escenario, se cambian los valores y se calcula o se observa:

```matlab
addpath(genpath('software'))
E = escenarios_realistas();
e = E(1);            % referencia: sin tránsito ni polvo
e.veh  = 30;         % cargadores por hora (0 a 60)
e.pers = 3;          % otras personas (0 a 6)
e.rho  = 0.04;       % reflectividad de las paredes (0 a 0.6)
e.conc = 600;        % polvo uniforme, mg/m^3
e.nube = 3000;       % pico de la nube de polvo, mg/m^3 (0 = sin nube)

demo_realista('Escenario', e, 'Velocidad', 3)    % verlo animado

cfg = parametros_realista();                     % o calcular sus métricas
xLum = e.sep/2 : e.sep : cfg.L - e.sep/2;        % posiciones de las luminarias
tab = tabla_reflexiones(cfg, xLum, e.rho, Inf, e.conc);
gp = zeros(30, 5); ber = zeros(30, 5);
for r = 1:30
    res = simular_replica(cfg, e, tab, r);
    gp(r,:) = res.gp; ber(r,:) = res.ber;
end
sistema = {'Cercana'; 'Todas'; 'Seleccion'; 'WiFi'; 'Hibrido'};
table(sistema, mean(gp)', mean(ber, 'omitnan')', 'VariableNames', {'Sistema', 'Goodput_Mbps', 'BER'})
```

Otros valores que se pueden cambiar: `lente` (transmitancia, 0 a 1), `Ta` (°C), `tilt` (inclinación del casco, grados), `emi` (dB de interferencia en Wi-Fi), `sep` (separación entre luminarias, m), `Plum` (W por luminaria) y `aMin` (umbral del híbrido). La geometría y el movimiento están en `software/realista/parametros_realista.m`.

## Qué se simula

* **Galería** de 60 × 5 × 4 m, 6 luminarias LED de 10 W cada 10 m, receptor en el casco a 1.8 m, 10 Mb/s con modulación OOK.
* **Canal:** luz directa con bloqueo geométrico 3D y luz reflejada de todos los órdenes (radiosidad).
* **Condiciones hostiles:** cargadores (llegadas de Poisson, 5 a 15 km/h), personas, inclinación del casco, polvo uniforme y en nube, lente sucio, temperatura, reflectividad de las paredes e interferencia de radio.
* **Estadística:** cada escenario son 30 repeticiones de 10 minutos de operación; se informa el promedio y su intervalo de confianza del 95 %.

### Sistemas comparados

| Nombre en `resultados.csv` | Qué hace |
|---|---|
| `Luminaria cercana` | Cada luminaria es una celda; se usa la más próxima |
| `Todas (misma senal)` | Todas las luminarias transmiten lo mismo |
| `Seleccion medida` | Elige la mejor luminaria con una medición retrasada y con error |
| `Wi-Fi 2.4 GHz` | IEEE 802.11n, antena al centro del tramo |
| `Hibrido` | `Todas` y pasa a Wi-Fi cuando la señal óptica es débil |

### Métricas

* **BER** (confiabilidad): fracción de bits recibidos con error, mientras hay enlace.
* **Goodput** (eficiencia): datos útiles entregados por segundo, descontando cabeceras, paquetes con error y cortes. El máximo es 9.41 Mb/s.

## Resultados principales

Goodput en Mb/s:

| Escenario | Cercana | Todas | Selección | Wi-Fi | Híbrido |
|---|---|---|---|---|---|
| Referencia | 9.41 | 9.41 | 8.37 | 9.41 | 9.41 |
| 30 cargadores/h, paredes 0.04 (carbón) | 8.32 | 9.11 | 7.78 | 9.41 | 9.15 |
| Polvo 1500 mg/m³ | 7.26 | 7.30 | 6.48 | 9.41 | 9.10 |
| Interferencia de radio 40 dB | 9.41 | 9.41 | 8.37 | 2.70 | 9.41 |
| Todo combinado, paredes 0.04 | 7.57 | 8.26 | 7.08 | 9.41 | 8.91 |
| Combinado 0.04 + interferencia | 7.57 | 8.26 | 7.08 | 2.59 | 8.27 |

1. **Las paredes deciden.** Con reflectividad 0.6 (usual en la literatura) ni 60 cargadores por hora afectan el enlace; con la medida en minas de carbón (0.04), sí.
2. **El polvo solo limita en concentraciones extremas** (desde unos 1000 mg/m³).
3. **Conviene que todas las luminarias transmitan lo mismo.**
4. **El respaldo Wi-Fi ayuda**, salvo cuando la radio sufre interferencia.

## Cómo leer los CSV

`resultados.csv` tiene una fila por escenario y sistema:

| Columna | Significado |
|---|---|
| `Escenario`, `Grupo` | Identificador (sus valores están en `escenarios.csv`) |
| `Sistema` | Uno de los cinco sistemas |
| `BER`, `BER_semiIC95` | BER media y semiancho del intervalo de confianza |
| `Goodput_Mbps`, `Goodput_semiIC95` | Goodput medio y semiancho |
| `Disponibilidad_pct` | Porcentaje del tiempo con enlace |
| `SinLineaDeVista_pct` | Porcentaje del tiempo sin ninguna luminaria a la vista |
| `HibridoEnWiFi_pct` | Porcentaje del tiempo en que el híbrido usa Wi-Fi |

Prefijos de escenario: `R0` referencia · `T` tránsito · `P` polvo uniforme · `N` nube · `L` lente · `K` temperatura · `H` casco · `W` paredes · `E` interferencia · `C` combinados · `S` separación · `Q` potencia · `U` umbral del híbrido.

## Estructura del código

| Archivo (en `software/`) | Función |
|---|---|
| `config/parametros.m` | Óptica, ruido, térmica, polvo y radio, con la fuente de cada valor |
| `realista/parametros_realista.m` | Geometría, movimiento y entorno |
| `realista/escenarios_realistas.m` | Definición de los 39 escenarios |
| `realista/entorno_dinamico.m` | Mueve trabajador, casco, cargadores, personas y nube |
| `realista/tabla_reflexiones.m` | Precalcula la luz reflejada |
| `realista/canal_instantaneo.m` | Potencia recibida en cada instante |
| `realista/ber_ook.m` | Probabilidad de error de bit y de paquete |
| `realista/simular_replica.m` | Aplica los cinco sistemas |
| `realista/ejecutar_realista.m` | Corre todos los escenarios y escribe los CSV |
| `realista/pruebas_realista.m` | Pruebas de verificación |
| `realista/figuras_realista.m` | Gráficos |
| `realista/demo_realista.m` | Simulación animada |
| `modelos/` | Funciones físicas (línea de vista, reflexión, polvo, ruido, térmica, Wi-Fi) |

## Verificación

`pruebas_realista` comprueba, entre otras cosas, que el canal en movimiento coincide con el cálculo estático (0.04 %), que la fórmula de errores coincide con una simulación bit a bit, que el paso de 50 ms y las 30 repeticiones son suficientes, y compara con el túnel de referencia de Palacios Játiva *et al.* (IEEE Access, 2020).

## Alcance y límites

Es un **estudio de simulación, sin mediciones en mina**. La validación externa es parcial: respecto del modelo de referencia coinciden el retardo de la luz directa y, aproximadamente, la razón entre luz reflejada y directa (10.1 % frente a 11.47 %), pero la magnitud de la luz directa resulta 3.4 veces menor que la publicada. Varios valores son supuestos (dimensiones de la galería, movimiento del casco, velocidad de los cargadores, suciedad del lente, parámetros térmicos y de radio) y están marcados como `SUPUESTO` en el código. No se modelan la interferencia entre símbolos, la luz dispersada por el polvo, las paredes irregulares, el enlace ascendente, la latencia ni varios usuarios.

## Versión anterior

La primera versión del proyecto (modelo estático) queda disponible en la etiqueta [`modelo-anterior`](https://github.com/benjamin09111/vlc_2/tree/modelo-anterior). Sus cifras no corresponden a las de esta versión.
