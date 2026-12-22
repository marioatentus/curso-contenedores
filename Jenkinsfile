pipeline {
    agent any                               // Dónde se ejecuta: cualquier agente (nodo) disponible de Jenkins.

    stages {                                // Lista de etapas del pipeline, ejecutadas en orden.
        stage('Primer paso') {              // Etapa: aparece como una columna en la vista del pipeline.
            steps {                         // Pasos (comandos) que se ejecutan en el agente asignado.
                sh 'echo "saludos desde el terminal en mi primer stage de Jenkins"'
                sh 'echo "saludos otra vez desde el terminal en mi primer stage de Jenkins"'
            }
        }

        stage('Segundo paso') {             // Segunda etapa: se ejecuta solo si la primera terminó bien.
            steps {
                sh 'echo "saludos desde el terminal en mi segundo stage de Jenkins"'
                sh 'echo "saludos otra vez desde el terminal en mi segundo stage de Jenkins"'
            }
        }
    }                                       // Cierre de stages
}                                           // Cierre de pipeline