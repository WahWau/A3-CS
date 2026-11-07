# Reflexión individual · Nombre: Daniella Hernández Hernández - 2989955 · Equipo JMD

1. **¿Qué te sorprendió?** 
Lo de las cabeceras en las peticiones. Sabía que se pueden extraer datos de los body responses pero nunca había pensado en las cabeceras como riesgoso en cuanto a filtraciones de información. Conocía el concepto de cabeceras sólo como una herramienta para recibir y transmitir mensajes, no me imaginé que existieran políticas.

2. **¿Cuál te pareció la más grave y por qué?**
El usuario normal que entra a funciones de administrador. Creo que si un usuario cualquiera puede crear su cuenta y acceder a todos los recursos, un atacante puede obtener lo que busca (dañar, información) sin tener que hacer ataques más sofisticados.

3. **Contenedor y API.** 
Si el dockerfile no tiene un usuario definido se ejecuta como administrador, es peligroso mantener la configuración básica; cualquier atacante puede acceder con privilegios máximos. No sólo el código importa, un ambiente seguro es escencial para proteger la información.

4. **Herramientas.**
Las pruebas automatizadas, creo que son la base del sistema. Herramientas como ZAP y trivy son un apoyo para las pruebas y búsqueda de vulnerabilidades externas al código y se complementan bien, pero podrían cambiar según el software que se está analizando.

5. **Tu forma de trabajar.** 
Aplicar la regla del privilegio mínimo incluso para las herramientas (script dockerfile) e investigar y conocer bien las tecnologías implementadas para identificar vulnerabilidades.

6. **Dificultades.**
La fase 4 y la interpretación del reporte con ZAP. Mi rol fue sólo el de revisor y, aunque ayude a la evidencia, tuve que investigar en varias fuentes externas para entender bien los conceptos, cada cabecera, etc.

7. **Trabajo en equipo.** 
Además del rol de operador, me gustó el rol de evidencia. Creo que en ambos aprendí bastante pero documentar las acciones me obligaron a entender la secuencia de pasos y el por qué.

8. **Lo que sigue.**
Me gustaría aprender cosas como las cabeceras, ataques un poco más sofisticados para saber prevenirlos. Es importante trabajar con dependencias seguras y parchadas, tener una api limpia y escribir pruebas para que todo se valide, pero personalmente eso ya lo hemos aplicado en un par de proyectos pasados. Los retos opcionales de inyección de SQL, fuerza bruta y contraseñas son temas más interesantes cuando ya dominas lo anterior.