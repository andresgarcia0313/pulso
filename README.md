# Pulso

**Sabe qué le pasa a tu computador con solo mirar la barra.**

![Dos paneles de Pulso: uno en verde con todo en orden y otro en rojo que muestra qué está fallando](docs/imagenes/portada.png)

## ¿Tienes prisa? Instálalo ya

| Tu equipo | Haz esto |
|---|---|
| **Windows 11** | [Descarga el instalador](https://github.com/andresgarcia0313/pulso/releases/latest/download/Pulso-Instalador.exe) y ábrelo. Si Windows te avisa, dale en **Más información** y **Ejecutar de todas formas** |
| **Mac o Linux** | Copia esta línea en la terminal y dale Enter |

```sh
curl -fsSL https://raw.githubusercontent.com/andresgarcia0313/pulso/main/instalar.sh | bash
```

Listo, eso es todo. Mira tu barra: ahí están los medidores. Es gratis y no pide clave de administrador.

## Por qué lo hice

En mi portátil con Linux siempre tengo unos indicadores en la barra. Con una mirada sé si el equipo está cargado y de qué.

Cuando empecé a usar un Mac, eso me hizo falta desde el primer momento. Para saber por qué se ponía lento tocaba abrir
el monitor de actividad, buscar entre decenas de procesos y adivinar.

Así que hice Pulso. Me gustó tanto cómo quedó en el Mac que lo llevé también a Windows y a Linux.

**Un computador lento siempre tiene una razón. Deberías poder verla sin salir a buscarla.**

## Así se lee

![Verde: va sobrado. Naranja: está exigido. Rojo lleno: se quedó sin aire](docs/imagenes/colores.png)

Mientras todo esté en verde, olvídate de Pulso. Si algo se pone rojo, dale un clic: te dice
qué está mal y qué programas tienen ocupado el procesador.

| Medidor | Lo que te dice |
|---|---|
| Temperatura | Qué tan caliente está el procesador |
| Carga | Cuántas tareas están pidiendo turno. Si pasan del número ideal, hay fila |
| Procesador | Cuánto está trabajando en este momento |
| Memoria | Cuánto espacio ocupan los programas que tienes abiertos |
| Memoria virtual | Lo que no cupo en la memoria y se fue al disco, que es más lento |
| Disco | Qué tan lleno está |

## Así se ve en cada sistema

![Los seis medidores en la barra de menús del Mac, en el panel de KDE y en la barra de tareas de Windows 11](docs/imagenes/en-cada-sistema.png)

## Instalarlo

<details>
<summary><b>Windows 11</b></summary>

1. Descarga [Pulso-Instalador.exe](https://github.com/andresgarcia0313/pulso/releases/latest/download/Pulso-Instalador.exe) y ábrelo.
2. Windows te va a decir que no conoce al autor. Es normal: ese aviso se quita pagando un certificado anual y Pulso es
   gratis. Entra en **Más información** y luego en **Ejecutar de todas formas**.

Si no aparece esa opción, tu Windows tiene activo el Control inteligente de aplicaciones, que no deja abrir programas sin
certificado. No lo apagues solo por Pulso: escríbeme y miramos.

¿Prefieres PowerShell? Esta línea hace lo mismo:

```powershell
irm https://raw.githubusercontent.com/andresgarcia0313/pulso/main/instalar.ps1 | iex
```

**Para quitarlo:** Configuración > Aplicaciones > Pulso > Desinstalar.
</details>

<details>
<summary><b>Mac</b></summary>

Necesitas un chip de Apple (M1 o posterior) y macOS 15 o posterior.

```sh
curl -fsSL https://raw.githubusercontent.com/andresgarcia0313/pulso/main/instalar.sh | bash
```

Si no ves los medidores, tu barra de menús está llena. Quita algún icono y aparecen.

**Para quitarlo:**

```sh
curl -fsSL https://raw.githubusercontent.com/andresgarcia0313/pulso/main/instalar.sh | bash -s -- --quitar
```
</details>

<details>
<summary><b>Linux</b></summary>

Está hecho para KDE Plasma 6.2 o posterior, en equipos de 64 bits (x86_64). En otros escritorios sale un solo icono en
la bandeja con el medidor que esté peor; ahí todavía no lo he probado bien, así que cuéntame cómo te va.

```sh
curl -fsSL https://raw.githubusercontent.com/andresgarcia0313/pulso/main/instalar.sh | bash
```

**Para quitarlo:**

```sh
curl -fsSL https://raw.githubusercontent.com/andresgarcia0313/pulso/main/instalar.sh | bash -s -- --quitar
```
</details>

## Lo que seguro te estás preguntando

**¿Y no me pone más lento el equipo?**
No. Lo medí en mis tres computadores y en ninguno llegó al 0,5 % del procesador.

**¿Manda mis datos a alguna parte?**
No. Pulso no se conecta a Internet. Y no tienes que creerme: el código está aquí completo.

**¿Por qué dice «Sin dato» en la temperatura?**
Porque algunos equipos con Windows no la informan. Los otros cinco medidores funcionan igual.

## Cuéntame qué te pareció

Esta es la primera versión y la he probado en mis tres equipos. Me falta el tuyo.

Dime lo que te gustó y, sobre todo, lo que no: qué no entendiste, qué falló, qué le falta.
**[Escríbeme aquí](https://github.com/andresgarcia0313/pulso/issues/new/choose)**, con dos líneas me ayudas un montón.

Y si te sirvió, regálame una estrella arriba y pásaselo a esa persona que siempre dice «este computador está lentísimo».

---

¿Quieres ver cómo está hecho o meterle mano? Empieza por [la guía para desarrolladores](docs/desarrollo.md).

Hecho en Colombia por Andrés García. Es libre, con [licencia MIT](LICENSE). También usa [trabajo de otras personas](TERCEROS.md).
