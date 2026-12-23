pipeline {
//    agent any                             // Cualquier agente disponible de Jenkins. Se reemplazó por un pod de Kubernetes.
    agent {
        kubernetes {                        // El agente es un pod de Kubernetes que Jenkins crea para este build.
            yaml '''
apiVersion: v1
kind: Pod
spec:
  containers:                     # Contenedores adicionales al contenedor del agente Jenkins (jnlp).
    - name: herramientas          # Contenedor 1.
      image: alpine:3.23
      #command: ["sleep"]          # Mantiene vivo el contenedor para que Jenkins pueda ejecutar comandos en él.
      command:                     # Comando para que el contenedor no sea pasajero y termine inmediatamente.
        - cat
      tty: true
      #args: ["infinity"]
    - name: node-tools            # Contenedor 2 con Node.js, usado en el Tercer paso.
      image: node:24
      #command: ["sleep"]
      command:                     # Comando para que el contenedor no sea pasajero y termine inmediatamente.
        - cat
      tty: true
      #args: ["infinity"]
'''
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
                container('node-tools') {   // Cambia al contenedor node-tools del pod.
                    sh 'node -v'            // Muestra la versión de Node.js instalada en ese contenedor.
                }
            }
        }
    }                                       // Cierre de stages
}                                           // Cierre de pipeline