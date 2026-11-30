
pipeline {
    agent any

    environment {
        DOCKER_PATH = 'C:\\Users\\dhany\\AppData\\Local\\Programs\\DockerDesktop\\resources\\bin'
        IMAGE_NAME = 'dhanyasathasivam'
        EC2_HOST = '13.232.62.225'
    }

    triggers {
        pollSCM('H/2 * * * *')
    }

    stages {

        stage('Checkout') {
            steps {
                checkout scm
                bat 'git --version'
            }
        }

        stage('Build and Push DEV') {
            when {
                branch 'dev'
            }
            steps {
                withCredentials([
                    usernamePassword(
                        credentialsId: 'dockerhub-credentials',
                        usernameVariable: 'DOCKER_USER',
                        passwordVariable: 'DOCKER_TOKEN'
                    )
                ]) {
                    bat '''
                    set "PATH=%DOCKER_PATH%;%PATH%"
                    docker build -t %IMAGE_NAME%/dev:%BUILD_NUMBER% .
                    docker tag %IMAGE_NAME%/dev:%BUILD_NUMBER% %IMAGE_NAME%/dev:latest
                    '''

                    bat '''
                   set "DOCKER=C:\\Users\\dhany\\AppData\\Local\\Programs\\DockerDesktop\\resources\\bin\\docker.exe"

                   "%DOCKER%" --version

                   echo %DOCKER_TOKEN% | "%DOCKER%" login -u dhanyasathasivam --password-stdin

                   "%DOCKER%" push dhanyasathasivam/dev:4
                   "%DOCKER%" push dhanyasathasivam/dev:latest
                   '''
		    bat '''
		    "C:\\Users\\dhany\\AppData\\Local\\Programs\\DockerDesktop\\resources\\bin\\docker.exe" push dhanyasathasivam/dev:7
                    "C:\\Users\\dhany\\AppData\\Local\\Programs\\DockerDesktop\\resources\\bin\\docker.exe" push dhanyasathasivam/dev:latest
		    '''
                    bat '''
                    set "PATH=%DOCKER_PATH%;%PATH%"
                    docker push %IMAGE_NAME%/dev:%BUILD_NUMBER%
                    docker push %IMAGE_NAME%/dev:latest
                    '''
                }
            }
        }

        stage('Build and Push PROD') {
            when {
                branch 'master'
            }
            steps {
                withCredentials([
                    usernamePassword(
                        credentialsId: 'dockerhub-credentials',
                        usernameVariable: 'DOCKER_USER',
                        passwordVariable: 'DOCKER_TOKEN'
                    )
                ]) {
                    bat '''
                    set "PATH=%DOCKER_PATH%;%PATH%"
                    docker build -t %IMAGE_NAME%/prod:%BUILD_NUMBER% .
                    docker tag %IMAGE_NAME%/prod:%BUILD_NUMBER% %IMAGE_NAME%/prod:latest
                    '''

                    powershell '''
                    $env:DOCKER_TOKEN | docker login -u $env:DOCKER_USER --password-stdin
                    '''

                    bat '''
                    set "PATH=%DOCKER_PATH%;%PATH%"
                    docker push %IMAGE_NAME%/prod:%BUILD_NUMBER%
                    docker push %IMAGE_NAME%/prod:latest
                    '''
                }
            }
        }

        stage('Deploy to AWS EC2') {
            when {
                branch 'master'
            }
            steps {
                withCredentials([
                    sshUserPrivateKey(
                        credentialsId: 'ec2-ssh-key',
                        keyFileVariable: 'SSH_KEY',
                        usernameVariable: 'SSH_USER'
                    )
                ]) {
                    bat '''
                    ssh -i "%SSH_KEY%" -o StrictHostKeyChecking=no %SSH_USER%@%EC2_HOST% "sudo docker pull dhanyasathasivam/prod:latest && (sudo docker rm -f devops-app || true) && sudo docker run -d --name devops-app --restart always -p 80:80 dhanyasathasivam/prod:latest"
                    '''
                }
            }
        }
    }
}
