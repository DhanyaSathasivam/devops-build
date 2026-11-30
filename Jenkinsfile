
pipeline {
    agent any

    environment {
        DOCKER_PATH = 'C:\\Users\\dhany\\AppData\\Local\\Programs\\DockerDesktop\\resources\\bin'
        DOCKERHUB_USER = 'dhanyasathasivam'
    }

    stages {

        stage('Checkout') {
            steps {
                echo 'Checking out source code...'
                checkout scm
            }
        }

        stage('Check Docker') {
            steps {
                bat '''
                    set PATH=%DOCKER_PATH%;%PATH%
                    docker --version
                    docker ps
                '''
            }
        }

        stage('Build Docker Image') {
            steps {
                script {
                    if (env.BRANCH_NAME == 'dev') {
                        env.IMAGE_NAME = "${DOCKERHUB_USER}/dev"
                    } else if (env.BRANCH_NAME == 'master') {
                        env.IMAGE_NAME = "${DOCKERHUB_USER}/prod"
                    } else {
                        error "Unsupported branch: ${env.BRANCH_NAME}"
                    }
                }

                bat '''
                    set PATH=%DOCKER_PATH%;%PATH%
                    docker build -t %IMAGE_NAME%:%BUILD_NUMBER% .
                    docker tag %IMAGE_NAME%:%BUILD_NUMBER% %IMAGE_NAME%:latest
                '''
            }
        }

        stage('Docker Hub Login') {
            steps {
                withCredentials([
                    usernamePassword(
                        credentialsId: 'dockerhub-credentials',
                        usernameVariable: 'DOCKER_USER',
                        passwordVariable: 'DOCKER_TOKEN'
                    )
                ]) {
                    bat '''
                        set PATH=%DOCKER_PATH%;%PATH%
                        echo %DOCKER_TOKEN% | docker login -u %DOCKER_USER% --password-stdin
                    '''
                }
            }
        }

        stage('Push Docker Image') {
            steps {
                bat '''
                    set PATH=%DOCKER_PATH%;%PATH%
                    docker push %IMAGE_NAME%:%BUILD_NUMBER%
                    docker push %IMAGE_NAME%:latest
                '''
            }
        }

        stage('Cleanup') {
            steps {
                bat '''
                    set PATH=%DOCKER_PATH%;%PATH%
                    docker logout
                    docker image prune -f
                '''
            }
        }
    }

    post {
        success {
            echo "Build successful! Docker image pushed: ${env.IMAGE_NAME}:${env.BUILD_NUMBER}"
        }

        failure {
            echo 'Pipeline failed. Please check the Jenkins console output.'
        }

        always {
            echo 'Pipeline execution completed.'
        }
    }
}
