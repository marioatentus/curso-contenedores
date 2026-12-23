pipeline {
//    agent any                               // Dónde se ejecuta: cualquier agente (nodo) disponible de Jenkins. Se usa kubernetes al ser any. Podria ser dockers.
    agent {
        kubernetes {
            yaml '''
apiVersion: v1
kind: pod
spec:
    containers:                             //2 contenedores dentro del pod complementarios al agente Jenkins.
        - name: herramientas
          image: alpine:3.23
        - name: node-tools                  // (*).
          image: node:24
'''
        }

    }
    stages {                                // Lista de etapas del pipeline, ejecutadas en orden.
        stage('Primer paso') {              // Etapa: aparece como una columna en la vista del pipeline.
            steps {                         // Pasos (comandos) que se ejecutan en el contenedor por defecto (agente asignado).
                sh 'echo "saludos desde el terminal en mi primer stage de Jenkins"'
                sh 'echo "saludos otra vez desde el terminal en mi primer stage de Jenkins"'
            }
        }

        stage('Segundo paso') {             // Segunda etapa: se ejecuta solo si la primera terminó bien. Se ejecutan en el contenedor por defecto (agente Jenkins).
            steps {
                sh 'echo "saludos desde el terminal en mi segundo stage de Jenkins"'
                sh 'echo "saludos otra vez desde el terminal en mi segundo stage de Jenkins"'
            }
        }
        stage('Tercer paso') {             // Segunda etapa: se ejecuta solo si la primera terminó bien.
            steps {
                    container("node-tools") {           // Tercera etapa: ejecuta comandos en contenedor node-tool (*).
                        sh "node -v"                    // Comando shell a ejecutar en el contenedor indicado en el paso (*)
                    }         
            }
        }


        
    }                                       // Cierre de stages
}                                           // Cierre de pipeline