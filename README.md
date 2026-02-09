# LCSE — Nexys PIC Final Project (AY 2024/25)

Entregable del curso **LCSE (2024/25)**: diseño e implementación de un sistema complejo sobre **FPGA Nexys Artix-7** que integra una **CPU Harvard**, **ALU**, **ROM**, **RAM**, **UART RS-232 (115200 bps)** y un **módulo DMA** para acelerar la comunicación host↔CPU. Además, incluye mejoras: **maestro I2C** para el sensor **ADT7420**, **visualización en 7 segmentos**, **conversión a Fahrenheit** y **control RGB dependiente de la temperatura**.

> Para una explicación completa del diseño, simulaciones y resultados: ver `LCSE- Plantilla Memoria Final.docx`.

---

## Características principales

- **CPU Harvard + ROM**: ejecución de un programa que interpreta y ejecuta instrucciones recibidas.
- **UART RS-232 @ 115200 bps**: interfaz con el usuario (p.ej. PuTTY) para enviar instrucciones y recibir respuestas.
- **DMA + RAM**: recepción/transmisión mediante buffers en RAM y protocolo de ACK con CPU/UART.
- **Interrupciones + RETI**: entrada en rutina de servicio cuando llega una instrucción completa y retorno al flujo normal.
- **Mejoras**:
  - Lectura de temperatura desde **ADT7420 vía I2C**.
  - **Conversor °C→°F** y visualización en displays.
  - **RGB driver** sensible al rango de temperatura.
  - Soporte de temperatura en **BCD** (decenas + unidades).

---

## Arquitectura (alto nivel)

Top-level: **`Nexys_PIC.vhd`**  
Bloques principales:
- `PICtop.vhd`: integración CPU/ALU/ROM + DMA + UART + RAM
- `CPU.vhd`, `ALU.vhd`, `ROM.vhd`
- `RS232top.vhd`, `RS232_RX.vhd`, `RS232_TX.vhd`, `ShiftRegister.vhd`
- `DMA.vhd`
- `RAM.vhd`, `RAM_spec.vhd`, `RAM_gen.vhd`
- `i2c_master.vhd`, `Fahrenheit_converter.vhd`
- Constraints: `Nexys_PIC.xdc`

---

## Mapa de memoria (RAM “específica”)

Direcciones clave (ver `PIC_pkg.vhd`):
- `0x00..0x02` — **DMA_RX_BUFFER** (3 bytes: instrucción recibida)
- `0x03` — **NEW_INST** (flag: nueva instrucción)
- `0x04..0x05` — **DMA_TX_BUFFER** (2 bytes: respuesta a transmitir)
- `0x10..0x17` — **SWITCH_BASE** (8 “switches” lógicos)
- `0x20..0x29` — **LEVER_BASE** (actuadores)
- `0x31` — **T_STAT** (temperatura “usuario” en **BCD**; valor por defecto: **25°C** = `0x25`)
- `0x40..` — **GP_RAM_BASE** (RAM general)

---

## Interfaz UART (comandos)

Formato: **3 bytes ASCII** por instrucción (CMD + arg1 + arg2).  
Respuesta típica: **2 bytes ASCII** en el buffer TX.

Parámetros serie recomendados: **115200, 8N1**.

### Comandos de escritura (responden `OK` o `ER`)
- **`I <idx> <val>`** — set “switch” lógico  
  - `idx`: `0..7`  
  - `val`: `0..1`  
  - Escribe en `0x10 + idx`
- **`A <idx> <val>`** — set actuador  
  - `idx`: `0..9`  
  - `val`: `0..9`  
  - Escribe en `0x20 + idx`
- **`T <d> <u>`** — set temperatura de usuario en BCD  
  - `d`: decenas (típicamente `0..3`)  
  - `u`: unidades `0..9`  
  - Guarda en `0x31` como `0xDU` (ej.: `T 3 2` ⇒ `0x32` ⇒ **32°C**)

### Comando de consulta de estado (`S`)
- **`S A <idx>`** — devuelve estado del actuador `idx`  
  - Respuesta: `A` + `<valor>`
- **`S I <idx>`** — devuelve estado del switch lógico `idx`  
  - Respuesta: `S` + `<0|1>`
- **`S T 0`** — devuelve temperatura de usuario  
  - Respuesta: `<decenas>` + `<unidades>` (2 bytes ASCII)

---

## I2C + sensor ADT7420 y visualización en placa

- Maestro I2C (`i2c_master.vhd`) para leer el **ADT7420** integrado.
- La temperatura (sensor o usuario) se muestra en los **4 displays derechos**.
- Conmutación mediante switches físicos:
  - **SW0**: selecciona **°F** vs **°C**
  - **SW1**: selecciona **sensor** vs **usuario**
- LEDs:
  - LEDs **15..8**: reflejan el estado de los “switches” lógicos en RAM.
  - LEDs RGB: color según rango de temperatura (frío→azul, caliente→rojo, etc.).

---

## Simulación y verificación

Testbenches incluidos:
- `tb_PICtop.vhd`
- `tb_Nexys_PIC.vhd`
- `ALU_tb.vhd`, `RAM_tb.vhd`, `tb_i2c_master.vhd`
- Archivos de waveform: `*.wcfg`

Se han validado:
- Behavioral simulation
- Post-synthesis timing simulation
- Post-implementation timing simulation

---

## Cómo construir y programar (Vivado)

1. Crear un proyecto Vivado para **Nexys Artix-7**.
2. Añadir todos los `.vhd` y el constraints `Nexys_PIC.xdc`.
3. Marcar **`Nexys_PIC`** como top module.
4. Ejecutar **Synthesis → Implementation → Generate Bitstream**.
5. Programar la placa desde **Hardware Manager**.
6. (Opcional) Conectar por UART y probar comandos (p.ej. PuTTY).

---

## Autoría y licencia

- Autor: **Luigi Palmisano**
- Curso: **LCSE (AY 2024/25)**
- Licencia: **MIT** (ver `LICENSE`)
