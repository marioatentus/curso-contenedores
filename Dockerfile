# Archivo destinado a construir una imagen docker que contenga la app Node.js del proyecto curso-contenedores. Se ejecuta con docker build -t curso-contenedores . 
#desde el directorio ~/curso-contenedores del host.
# Imagen base: Node.js 24 (incluye node, npm y corepack). Cada línea siguiente crea una capa nueva sobre ella.
# Alpine, una distribución Linux mínima.
# AS builder: crea un build multi-stage. Esta etapa se llama builder y se usa para instalar dependencias, ejecutar tests y compilar. Después, una segunda etapa copia 
#solo el resultado. De este modo, la imagen final no incluye el código fuente, las herramientas de test ni el linter, solo lo necesario para ejecutar la app. 
#Queda más liviana y más segura.

FROM node:24 AS builder

# Fija el directorio de trabajo dentro del contenedor (lo crea si no existe). Los comandos siguientes se ejecutan desde aquí.
WORKDIR /usr/app

# Activa Corepack, que deja disponibles pnpm y yarn. Usa la versión del campo "packageManager" del package.json, si existe.
RUN corepack enable

# Copia todo el contexto de build (el contexto es ~/curso-contenedores) al WORKDIR del contenedor (/usr/app).
COPY . .


# Instala las dependencias del proyecto según package.json y pnpm-lock.yaml. Esto ocurre al construir la imagen, no al ejecutar el contenedor.
# La imagen siempre se construye con las mismas versiones de dependencias, porque se usa el lockfile (pnpm-lock.yaml) y la opción --frozen-lockfile. Si el lockfile 
# no coincide con package.json, falla el build. Asi se evita se rompa el build por cambios en dependencias externas. Esto es importante para la reproducibilidad y 
#seguridad de la imagen. Se instala todas las dependencias, incluidas las de desarrollo, porque se necesitan para compilar y testear. La imagen final no las incluye, 
#solo lo necesario para ejecutar la app.
RUN pnpm install --frozen-lockfile

# Ejecuta los tests del proyecto (script "test" del package.json). Si alguno falla, el build se detiene y no se crea la imagen.
RUN pnpm test

# Revisa el estilo y la calidad del código con el linter, por ejemplo ESLint (script "lint" del package.json). Si encuentra errores, el build falla.
RUN pnpm lint

# Compila el proyecto (script "build" del package.json), por ejemplo de TypeScript a JavaScript, y deja el resultado listo para producción, normalmente en dist/
RUN pnpm build


# Etapa que instala SOLO las dependencias de producción. Parte de Node.js 24 completo y se llama "builder-prod".
# No compila, ni construye, solo instala dependencias productivas. 
FROM node:24 AS builder-prod

# Directorio de trabajo de esta etapa (se crea si no existe). Los comandos siguientes se ejecutan aquí.
WORKDIR /usr/app

# Activa Corepack para tener pnpm disponible, en la versión del campo "packageManager" del package.json si existe.
RUN corepack enable

# Copia solo los manifiestos del proyecto, no el código, para aprovechar la caché: si no cambian, Docker reutiliza la capa del install.
# package.json: dependencias declaradas | pnpm-lock.yaml: versiones exactas | pnpm-workspace.yaml: configuración del workspace de pnpm
COPY package.json pnpm-lock.yaml pnpm-workspace.yaml ./

# Instala solo las dependencias de producción (--prod, sin devDependencies) y exactamente como indica el lockfile (--frozen-lockfile).
RUN pnpm install --prod --frozen-lockfile


# Etapa final: inicia una etapa nueva desde una imagen liviana (Alpine). Nada de "builder" pasa aquí salvo lo que se copie con COPY --from.
FROM node:24-alpine AS runner

# Directorio de trabajo de esta etapa. Se repite porque cada etapa empieza desde cero; se usa el mismo path por orden.
WORKDIR /usr/app

# Copia desde la etapa "builder" solo lo necesario para ejecutar la app. El destino indica la carpeta para conservar la estructura.
# dist/ (código compilado) y package.json desde "builder"; node_modules (solo dependencias de producción) desde "builder-prod".

#Se trae desde de la primera etapa builder el código compilado y el package.json, 
COPY --from=builder /usr/app/dist ./dist
COPY --from=builder /usr/app/package.json .
#y desde la segunda etapa builder-prod los node_modules de producción.
COPY --from=builder-prod /usr/app/node_modules ./node_modules

# Cambia al usuario "node" (sin privilegios, ya incluido en la imagen oficial de Node). Desde aquí, los RUN y el CMD se ejecutan con ese usuario en vez de root. Si alguien vulnera la app, no tiene permisos de administrador dentro del contenedor.
USER node

# Comando que se ejecuta al iniciar cada contenedor (no durante el build), por ejemplo con: docker run --rm -p 13001:3001 curso-contenedores
CMD ["node", "dist/main.js"]

#Levantarlo desde consola del host:
# docker run --rm -p 13001:3001 curso-contenedores

#RUN se ejecuta al construir la imagen (docker build).
#CMD se ejecuta cada vez que arrancas un contenedor (docker run).

#Para crear la imagen, lo ejecutas tú en la terminal:
#docker build -t curso-contenedores .
#Para compilar la app dentro de la imagen, la línea va en el Dockerfile y no la ejecutas tú. Docker la corre automáticamente leyendo el Dockerfile:
#RUN pnpm build

#Ejecucion de la shell dentro del contenedor:
#docker run --rm -ti curso-contenedores bash

#Para lanzar la app dentro del contenedor, ejecutar:
#/usr/app# node dist/main.js



#Para lanzar el contenedor desde el host: #docker run --rm -p 13001:3001 curso-contenedores

#Detener un docker:
#maramire@OMEN:~/curso-contenedores$ docker ps | grep 3001
#79765351458d   dd701ff4d2fe                   "docker-entrypoint.s…"   3 hours ago   Up 3 hours   0.0.0.0:13001->3001/tcp, [::]:13001->3001/tcp   beautiful_dubinsky
#maramire@OMEN:~/curso-contenedores$ docker stop beautiful_dubinsky
#beautiful_dubinsky
#Prueba funcionamiento:
##curl localhost:13001/hi --> Hi there!
#Ver peso de imagenes:
##docker image ls 


#Este Dockerfile construye la imagen de tu app Node.js con un build multi-stage de 3 etapas. Cada etapa tiene una función, y solo la última se convierte en la imagen 
#final.

#Las 3 etapas:

#builder: compila y valida. Copia todo el proyecto e instala todas las dependencias, incluidas las de desarrollo. Después ejecuta tests y linter, y compila a dist/. 
#Si algo falla, el build se detiene. Su único producto útil es la carpeta dist/.
#builder-prod: prepara las dependencias de producción. Copia solo los manifiestos (package.json, lockfile y workspace) e instala con --prod. Su producto es un 
#node_modules sin herramientas de desarrollo.
#runner: la imagen final. Parte de una base Alpine liviana y solo copia lo necesario: dist/ y package.json desde builder, y node_modules desde builder-prod. Luego define 
#el CMD para arrancar la app.

#Por qué se hace así y qué se gana:

#Imagen mucho más liviana. La imagen final no incluye el código fuente, ni las devDependencies (TypeScript, ESLint, frameworks de test), ni la base completa node:24. 
#Puedes comprobar la diferencia con docker image ls.
#Más segura. Tiene menos paquetes y herramientas, así que hay menos vulnerabilidades posibles y menos herramientas a mano para un atacante.
#Calidad garantizada. No se genera una imagen si los tests o el linter fallan.
#Builds reproducibles. Gracias a --frozen-lockfile, siempre se usan las mismas versiones de dependencias.
#Más rapidez con la caché. builder-prod solo copia los manifiestos, así que si cambias código pero no dependencias, Docker reutiliza esa capa y no reinstala.

#Por qué los builders suelen usar node:24 completo:

#La imagen completa trae herramientas de compilación como python, make y g++, que Alpine no incluye. Algunas dependencias con módulos nativos (bcrypt, sharp, 
#sqlite3, etc.) las necesitan para compilarse durante pnpm install. En Alpine fallarían, salvo que las agregues.

#El objetivo del multi-stage es separar el entorno de construcción del entorno de ejecución, para que la imagen final contenga solo lo necesario para ejecutar la app.

#Entrar a la shell del contenedor:
#docker run --rm -ti curso-contenedores sh