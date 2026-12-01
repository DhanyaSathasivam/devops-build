
pipeline {
    agent any

    options {
        timestamps()
        skipDefaultCheckout(true)
    }

    environment {
        DOCKERHUB_USERNAME = 'dhanyasathasivam'
        DOCKER_CLI = 'C:\\Users\\dhany\\AppData\\Local\\Programs\\DockerDesktop\\resources\\bin\\docker.exe'
    }

    stages {

        stage('Checkout') {
            steps {
                checkout scm
                echo "Building branch: ${env.BRANCH_NAME}"
            }
        }

        stage('Validate Branch') {
            steps {
                script {
                    if (!(env.BRANCH_NAME in ['dev', 'master'])) {
                        error "Unsupported branch: ${env.BRANCH_NAME}"
                    }

                    if (env.BRANCH_NAME == 'dev') {
                        env.DOCKERHUB_REPOSITORY = 'dev'
                    } else {
                        env.DOCKERHUB_REPOSITORY = 'prod'
                    }

                    env.IMAGE_NAME = "${env.DOCKERHUB_USERNAME}/${env.DOCKERHUB_REPOSITORY}"
                    env.IMAGE_TAG = "${env.BUILD_NUMBER}"

                    echo "Docker image: ${env.IMAGE_NAME}:${env.IMAGE_TAG}"
                }
            }
        }

        stage('Check Docker') {
            steps {
                powershell '''
                    & $env:DOCKER_CLI --version

                    if ($LASTEXITCODE -ne 0) {
                        throw "Docker is not available"
                    }

                    & $env:DOCKER_CLI info

                    if ($LASTEXITCODE -ne 0) {
                        throw "Cannot connect to Docker daemon"
                    }
                '''
            }
        }

        stage('Build Docker Image') {
            steps {
                powershell '''
                    & $env:DOCKER_CLI build `
                        -t "$env:IMAGE_NAME`:$env:IMAGE_TAG" `
                        -t "$env:IMAGE_NAME`:latest" .

                    if ($LASTEXITCODE -ne 0) {
                        throw "Docker image build failed"
                    }
                '''
            }
        }

        stage('Docker Hub Login and Push') {
            steps {
                withCredentials([
                    usernamePassword(
                        credentialsId: 'dockerhub-pat-new',
                        usernameVariable: 'DOCKER_USER',
                        passwordVariable: 'DOCKER_TOKEN'
                    )
                ]) {
                    powershell '''
                        $ErrorActionPreference = "Stop"

                        $docker = $env:DOCKER_CLI
                        $file = "$env:TEMP\\docker-pat-$env:BUILD_NUMBER.txt"

                        try {
                            [System.IO.File]::WriteAllText(
                                $file,
                                $env:DOCKER_TOKEN,
                                [System.Text.UTF8Encoding]::new($false)
                            )

                            cmd.exe /c "`"$docker`" login -u $env:DOCKER_USER --password-stdin < `"$file`""

                            if ($LASTEXITCODE -ne 0) {
                                throw "Docker Hub login failed"
                            }

                            Write-Host "Docker Hub login successful"

                            & $docker push "$env:IMAGE_NAME`:$env:IMAGE_TAG"

                            if ($LASTEXITCODE -ne 0) {
                                throw "Failed to push versioned image"
                            }

                            & $docker push "$env:IMAGE_NAME`:latest"

                            if ($LASTEXITCODE -ne 0) {
                                throw "Failed to push latest image"
                            }

                            Write-Host "Docker images pushed successfully"
                        }
                        finally {
                            if (Test-Path $file) {
                                Remove-Item $file -Force
                            }
                        }
                    '''
                }
            }
        }
    }

    post {
        success {
            echo "SUCCESS: ${env:IMAGE_NAME}:${env:IMAGE_TAG} pushed to Docker Hub."
        }

        failure {
            echo "FAILED: Check the Jenkins Console Output for details."
        }

        always {
            echo "Pipeline execution completed."
        }
    }
}
