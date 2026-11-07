# Reflexión individual · Nombre: Mauricio Hernández Quintanar - 3001084 · Equipo JMD

Responde con tus palabras (media página a una página en total). No hay respuestas correctas o incorrectas:
se valora que sea honesta y concreta, con ejemplos de lo que hiciste.

1. **¿Qué te sorprendió?** ¿Qué vulnerabilidad no esperabas encontrar en un sistema que "funcionaba"?
Para mí, personalmente, la parte más interesante fue el escaneo del proyecto completo con Trivy. Encontramos vulnerabilidades muy recientes en las dependencias instaladas. Es interesante como. incluso después de terminar y publicar nuestro trabajo, debemos seguir dando mantenimiento y consultando la seguridad por completo.

2. **¿Cuál te pareció la más grave y por qué?** Piensa en a quién afectaba.
La consulta de los datos bancarios de otros usuarios es la vulnerabilidad más crítica. La información personal de las personas debe de ser protegida, sin importar cuál sea el negocio que la utiliza.

3. **Contenedor y API.** Explica con un ejemplo por qué la seguridad no depende solo del código, sino también de cómo se empaqueta y ejecuta.
Dentro de nuestro contenedor y la imagen, existía un secreto expuesto y tampoco había un usuario predefinido (es decir, se ejecutaba con permisos root). Aunque el código sea completamente seguro, la configuración de la imagen es importante porque decide qué se mete en la imagen (código, variables, etc).

4. **Herramientas.** ¿Qué método o herramienta te ayudó más? ¿Qué no detectó y cómo lo encontraste?
La herramienta que fue más útil para mí fueron Trivy y ZAP. El escaneo de la imagen y de la ejecución son vitales para que nuestro proyecto sea seguro. Saber qué es vulnerable ANTES y DESPUÉS de empaquetar nos permite corregir los erroes muy fácilmente.

5. **Tu forma de trabajar.** ¿Qué harías diferente a partir de ahora al escribir código o al preparar un contenedor?
Revisar bien qué es lo que se está divulgando e ingresando a la máquina. No había pensado en que no debemos guardar TODO el código en la imagen, sino sólo lo necesario para su funcionamiento.

6. **Dificultades.** ¿Qué te costó más trabajo y cómo lo resolviste (tú o tu equipo)?
Mientras hacíamos las pruebas y los controles utilizamos ZAP en muchos puntos. Creo que ZAP es una herramienta muy especializada y tiene muchas opciones que no conozco o no sé cómo interpretar. El reporte y las alertas mostraban cosas que nunca antes había oído en el desarrollo.

7. **Trabajo en equipo.** ¿Qué aprendiste en cada rol (operador, evidencia, revisor)?
Como operador, aprendí a utilizar de forma más eficienta las terminales y los comandos durante el trabajo, también aprendí a moverme entre muchos programas. En la evidencia, a tomar capturas o salidas de comandos que demostraran correctamente lo que hicimos. Como revisor, me di cuenta que hay muchos controles que deben seguirse al verificar código.

8. **Lo que sigue.** ¿Qué te gustaría aprender o practicar más sobre este tema?
Me gustaría aprender mucho más sobre APIs y el funcionamiento de un servidor. Existen muchas vulnerabilidades que hemos omitido en proyectos pasados, como las inyecciones de código o el Cross-Scripting.
