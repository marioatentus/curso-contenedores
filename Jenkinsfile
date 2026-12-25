pipeline {
//    agent any                             // Cualquier agente disponible de Jenkins. Se reemplazó por un pod de Kubernetes.
    agent {
        kubernetes {                        // El agente es un pod de Kubernetes que Jenkins crea para este build.
            defaultContainer 'node-tool'    // Declaracion del container por defecto, donde se ejecutaran los comandos shell de mas abajo. No es el contenedor del agente de Jenkins.
            yamlFile 'agent-node.yaml'      // Nombre del archivo que tendra la definicion del contenedor agente.

        }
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
        stage ('CD - Construccion de imagen y delivery') {  //CD, Paso 6: Construccion de la imagen.
            steps{
                container("buildkit"){
                    sh 'buildctl-daemonless.sh -v'
                    sh '''
                    'buildctl-daemonless.sh build \
                    --frontend dockerfile.v0 \              // Construir imsgen basada en formato docker.
                    --local context=. \                      // Contexto esta en la carpeta actual.
                    --local dockerfile=. \                    // Dockerfile esta en la carpeta actal.
                    --output type=image,"name=marioatentus/curso-contenedores:latest"
                    '''
                }
            }
        }
    }                                       // Cierre de stages
}                                           // Cierre de pipeline