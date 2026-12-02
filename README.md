# HorariosMetroVLC

Los horarios de Metrovalencia, rápidos de consultar y fáciles de leer.

App no oficial.

Abres la app y ya ves cuándo pasa tu próximo tren. No hace falta rellenar origen y destino cada vez, ni pasar por menús o formularios. Está pensada para mirarla con una mano, con el tren a punto de llegar.

## Funciones

### Tus trayectos, al abrir la app

Guarda los viajes que haces siempre, por ejemplo de casa al trabajo. La pantalla de inicio muestra los próximos trenes de cada trayecto, con la línea, el destino del tren y los minutos que faltan. Cada trayecto se guarda en los dos sentidos, y basta un toque para darle la vuelta.

### La tarjeta que necesitas, primero

Con tu ubicación aproximada, la app pone arriba el trayecto que te interesa según dónde estés. Si estás cerca de casa, sube el viaje al trabajo. Si estás en el trabajo, el de vuelta. Además aprende los sitios desde donde sueles consultar un trayecto y lo destaca la próxima vez. La ubicación nunca sale del teléfono.

### Llévame a casa

Elige una vez tu parada de casa. Desde cualquier sitio, un botón busca la estación más cercana y te enseña los trenes hacia casa. Si tienes dos estaciones a una distancia parecida, te pregunta desde cuál sales.

### Transbordos claros

Si el trayecto tiene transbordo, cada tren muestra también el tren que tienes que coger en la estación de cambio y a qué hora sale. Así sabes si llegas antes de salir de casa.

### Cualquier trayecto, cualquier día

Consulta el horario completo entre dos estaciones para hoy, para mañana o para el día que elijas. Puedes guardar estaciones favoritas para encontrarlas antes, y añadir un trayecto a la pantalla de inicio desde la misma consulta.

### Incidencias del servicio

Los avisos de Metrovalencia en una pestaña propia, con los prioritarios arriba y un enlace a cada aviso completo.

### Funciona sin conexión

La app guarda los horarios que ya has consultado. Si te quedas sin cobertura en el túnel, sigues viendo tus trenes.

### Sin registro

No hace falta crear una cuenta ni dar datos personales.

## Ejecutar en local

La app saca todos los datos de su API. La URL y el token se pasan al compilar desde
`config/api.json`, que no está en git. Cópialo de `config/api.example.json` y rellénalo.

```
flutter run --dart-define-from-file=config/api.json
```

Sin ese argumento la app arranca pero no puede cargar horarios. En VS Code,
`.vscode/launch.json` ya lo pasa. En Android Studio, ponlo en Run > Edit Configurations >
Additional run args.

## Licencia

MIT. Ver [LICENSE](LICENSE).
