pipeline {
//    agent any                             // Cualquier agente disponible de Jenkins. Se reemplazó por un pod de Kubernetes.
    agent {
        kubernetes {                        // El agente es un pod de Kubernetes que Jenkins crea para este build.
            defaultContainer 'node-tool'    // Declaracion del container por defecto, donde se ejecutaran los comandos shell de mas abajo. No es el contenedor del agente de Jenkins.
            yamlFile 'agent-node.yaml'      // Nombre del archivo que tendra la definicion del pod y contenedores del agente Jenkins.

        }
    }
    // Variables de ambiente para ir taggeando las versiones de imagenes a descargar para los kubernetes.
    environment{
        // Nombre de la imagen. Repositorio de destino en Docker Hub sin etiqueta.
        DH_REPO = 'marioantonioramirezcaceres/curso-contenedores'
        // Namespace de la aplicacion que se actualizara durante el despliegue.
        K8S_NAMESPACE ='curso-contenedores'
    }

    stages {                                // Lista de etapas del pipeline, ejecutadas en orden.
        stage('CI - Activacion de pnpm') {  // CI, Paso 1 en la construccion de la app.
            steps {                         // Se ejecutan en el contenedor por defecto del agente Jenkins (jnlp).
                sh 'corepack enable'        // 
                sh 'pnpm --version'         // Ejecutar en el contenedor por defecto, la version de pnpm.
                sh 'node --version'
            }
        }
        stage ('CI - Instalacion de dependencias') {   //CI, Paso 2: instalacion dependencias.
            steps{
                sh 'pnpm install --frozen-lockfile'
            }
        }
        stage ('CI - Ejecucion de Linter') {   //CI, Paso 3:  Revisa estilo y errores comunes del código sin ejecutarlo (en NestJS, con ESLint).
            steps{
                sh 'pnpm lint'
            }
        }
        stage ('CI - Ejecucion de Testing') {   //CI, Paso 4: Testing. Pruebas con el software.
            steps{
                sh 'pnpm test'
            }
        }
        stage ('CI - Construccion de aplicacion') {   //CI, Paso 5: Build.
            steps{
                sh 'pnpm build'
            }
        }
        stage('CD - Construcción de imagen y delivery') {   // CD, Paso 6: construcción de la imagen con BuildKit.
            steps {
                container('buildkit') {                     // Ejecuta en el contenedor con BuildKit.
                    sh 'buildctl-daemonless.sh -v'          // Muestra la versión de BuildKit.
                    // export va a buscar la variable secret en el path del contenedor buildkit
                    // build: construye la imagen a partir del Dockerfile del repositorio.
                    //   --frontend dockerfile.v0 → interpreta un Dockerfile estándar.
                    //   --local context=.        → contexto de build: la carpeta actual (raíz del repo).
                    //   --local dockerfile=.     → el Dockerfile está en la carpeta actual.
                    //   --output type=image,...  → genera una imagen con ese nombre (sin publicarla: push=false).
                    sh '''
                        IMAGE_TAG="${GIT_COMMIT:0:7}"
                        export DOCKER_CONFIG=/docker-config/dockerhub

                        buildctl-daemonless.sh build \
                          --frontend dockerfile.v0 \
                          --local context=. \
                          --local dockerfile=. \
                          --output type=image,"name=${DH_REPO}:${IMAGE_TAG}",push=true
                    '''
                }
            }
        }
        stage('CD - Despliegue continuo') {
            steps{
                container('kubectl-tool'){
                    withKubeConfig([credentialsId: 'kubernetes-config', serverUrl: 'https://kubernetes.default.svc']){
                        sh '''
                            IMAGE_TAG="${GIT_COMMIT:0:7}"
                            # Vamos a buscar la imagen al repositorio, la imagen y su version.
                            kubectl -n ${K8S_NAMESPACE} set image deployment/curso-contenedores bootcamp-react=${DH_REPO}:${IMAGE_TAG}
                            # Comando para monitorear status de la actualizacion.
                            kubectl -n ${K8S_NAMESPACE} rollout status deployment/curso-contenedores

                        '''
                    }
                }
            }
        }
    }                                       // Cierre de stages
}                                           // Cierre de pipeline