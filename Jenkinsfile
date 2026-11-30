
pipeline {
    agent any

    options {
        skipDefaultCheckout(true)
    }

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
                    set "PATH=%DOCKER_PATH%;%PATH%"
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
                    set "PATH=%DOCKER_PATH%;%PATH%"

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
            powershell '''
                Write-Host "Docker Hub username: $env:DOCKER_USER"
                Write-Host "Docker Hub token length: $($env:DOCKER_TOKEN.Length)"

                if ([string]::IsNullOrWhiteSpace($env:DOCKER_USER)) {
                    throw "Docker Hub username is empty"
                }

                if ([string]::IsNullOrWhiteSpace($env:DOCKER_TOKEN)) {
                    throw "Docker Hub token is empty"
                }

                $env:DOCKER_TOKEN | & "$env:DOCKER_PATH\\docker.exe" login -u $env:DOCKER_USER --password-stdin

                if ($LASTEXITCODE -ne 0) {
                    throw "Docker Hub authentication failed"
                }
            '''
        }
    }
}

        stage('Push Docker Image') {
            steps {
                bat '''
                    set "PATH=%DOCKER_PATH%;%PATH%"

                    docker push %IMAGE_NAME%:%BUILD_NUMBER%
                    docker push %IMAGE_NAME%:latest
                '''
            }
        }

        stage('Docker Logout') {
            steps {
                bat '''
                    set "PATH=%DOCKER_PATH%;%PATH%"
                    docker logout
                '''
            }
        }
    }

    post {
        success {
            echo "SUCCESS: ${env.IMAGE_NAME}:${env.BUILD_NUMBER} pushed to Docker Hub."
        }

        failure {
            echo 'BUILD FAILED: Check the Console Output for details.'
        }

        always {
            echo 'Jenkins pipeline execution completed.'
        }
    }
}
