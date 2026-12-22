pipeline {

    agent any                              # Donde quiero que se ejecute.

    stages {
        stage ("Primer paso"){             # Escenario.
            steps{                         # Dentro del step se puede ejecutar el comando que se quiera en el agente que Jenkins decida.
                sh 'echo "saludos desde el terminal en mi primer stage de Jenkins"'
                sh 'echo "saludos otra vez desde el terminal en mi primer stage de Jenkins"'

            }

        }
        stage ("Segundo paso"){             # Escenario.
            steps{
                sh 'echo "saludos desde el terminal en mi segundo stage de Jenkins"'
                sh 'echo "saludos otra vez desde el terminal en mi segundo stage de Jenkins"'    

            }

        }


    }

}