pipeline {
//    agent any                             // Cualquier agente disponible de Jenkins. Se reemplazó por un pod de Kubernetes.
    agent {
        kubernetes {                        // El agente es un pod de Kubernetes que Jenkins crea para este build.
            defaultContainer 'node-tool'    // Declaracion del container por defecto, donde se ejecutaran los comandos shell de mas abajo. No es el contenedor del agente de Jenkins.
            yamlFile 'agent-node.yaml'      // Nombre del archivo que tendra la definicion del contenedor agente.

        }
    }

    stages {                                // Lista de etapas del pipeline, ejecutadas en orden.
        stage('CI - Activacion de pnpm') {              // Etapa: aparece como una columna en la vista del pipeline.
            steps {                         // Se ejecutan en el contenedor por defecto del agente Jenkins (jnlp).
                sh 'corepack enable'        // 
                sh 'pnpm --version'         // Ejecutar en el contenedor por defecto, la version de pnpm.
                sh 'node --version'
            }
        }
    }                                       // Cierre de stages
}                                           // Cierre de pipeline