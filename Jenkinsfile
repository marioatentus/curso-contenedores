pipeline {
//    agent any                             // Cualquier agente disponible de Jenkins. Se reemplazó por un pod de Kubernetes.
    agent {
        kubernetes {                        // El agente es un pod de Kubernetes que Jenkins crea para este build.
            yamlFile 'agent-node.yaml'      // Nombre del archivo que tendra la definicion del contenedor agente.
            defaultContainer 'herramientas' // Declaracion del container por defecto, donde se ejecutaran los comandos shell de mas abajo. No es el contenedor del agente de Jenkins.
        }
    }

    stages {                                // Lista de etapas del pipeline, ejecutadas en orden.
        stage('Primer paso') {              // Etapa: aparece como una columna en la vista del pipeline.
            steps {                         // Se ejecutan en el contenedor por defecto del agente Jenkins (jnlp).
                sh 'echo "saludos desde el terminal en mi primer stage de Jenkins"'
                sh 'echo "saludos otra vez desde el terminal en mi primer stage de Jenkins"'
            }
        }

        stage('Segundo paso') {             // Se ejecuta solo si la primera terminó bien. Usa el contenedor por defecto (jnlp).
            steps {
                sh 'echo "saludos desde el terminal en mi segundo stage de Jenkins"'
                sh 'echo "saludos otra vez desde el terminal en mi segundo stage de Jenkins"'
            }
        }

        stage('Tercer paso') {              // Tercera etapa: ejecuta comandos dentro del contenedor node-tools.
            steps {
                container('node-tool') {   // Cambia al contenedor node-tools del pod.
                    sh 'node -v'            // Muestra la versión de Node.js instalada en ese contenedor.
                }
            }
        }
    }                                       // Cierre de stages
}                                           // Cierre de pipeline