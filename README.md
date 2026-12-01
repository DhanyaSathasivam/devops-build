\# DevOps Capstone Project – React Application Deployment



\## 1. Project Overview



This project demonstrates an end-to-end DevOps implementation for deploying a React application using Docker, Jenkins, AWS EC2, and open-source monitoring tools.



The project implements automated CI/CD pipelines, containerization, cloud deployment, website availability monitoring, and email notifications.



\## 2. Technologies Used



\- \*\*Application:\*\* React

\- \*\*Version Control:\*\* Git and GitHub

\- \*\*Containerization:\*\* Docker and Docker Compose

\- \*\*CI/CD:\*\* Jenkins

\- \*\*Container Registry:\*\* Docker Hub

\- \*\*Cloud Platform:\*\* AWS EC2

\- \*\*Monitoring:\*\* Prometheus and Grafana

\- \*\*Availability Monitoring:\*\* Blackbox Exporter

\- \*\*Alert Management:\*\* Alertmanager

\- \*\*Notifications:\*\* Gmail SMTP

\- \*\*Operating System:\*\* Ubuntu Linux



\## 3. Project Structure



```text

devops-build/

│

├── build/

├── scripts/

│   ├── build.sh

│   └── deploy.sh

│

├── .dockerignore

├── .gitignore

├── Dockerfile

├── docker-compose.yml

├── Jenkinsfile

└── README.md

```



\## 4. Docker Implementation



The application is containerized using Docker with Nginx as the web server.



Build Docker image:



```bash

docker build -t devops-react-app:v1 .

```



Run the application:



```bash

docker run -d -p 80:80 --name devops-app devops-react-app:v1

```



Alternatively, use Docker Compose:



```bash

docker compose up -d --build

```



Access the application:



```text

http://localhost

```



\## 5. Jenkins CI/CD Pipeline



A Jenkins Multibranch Pipeline is configured with GitHub integration.



\### Development branch – dev



\- Detects changes pushed to the dev branch.

\- Builds the Docker image.

\- Pushes the image to the public Docker Hub repository.



Docker Hub image:



```text

dhanyasathasivam/dev:latest

```



\### Production branch – master



\- Triggered by merging dev into master.

\- Builds the production Docker image.

\- Pushes the image to the private Docker Hub repository.



Docker Hub image:



```text

dhanyasathasivam/prod:latest

```



\## 6. AWS EC2 Deployment



The React application is deployed on an AWS EC2 Ubuntu instance.



Application URL:



http://13.232.62.225



The application runs inside a Docker container and is accessible through HTTP port 80.



\## 7. Monitoring and Alerting



A separate AWS EC2 instance is configured for monitoring.



\### Prometheus



\- Collects application availability metrics.

\- Evaluates alert rules every 15 seconds.

\- Detects website downtime.



\### Blackbox Exporter



\- Performs HTTP availability checks.

\- Monitors the application endpoint.

\- Exposes the `probe\_success` metric.



\### Grafana



A monitoring dashboard displays:



\- Website availability.

\- HTTP response time.

\- Website uptime status.



\### Alertmanager



Alertmanager receives alerts from Prometheus and sends email notifications through Gmail SMTP.



Configured alert:



```text

Alert Name: WebsiteDown

Severity: critical

Condition: probe\_success == 0

Duration: 1 minute

```



\### Email Notifications



The monitoring system sends:



\- Firing notification when the website becomes unavailable.

\- Resolved notification when the website recovers.



Both downtime and recovery notifications were successfully tested.



\## 8. Project Outcome



The project demonstrates an end-to-end DevOps workflow:



1\. Source code management using GitHub.

2\. Docker-based application containerization.

3\. Automated CI/CD using Jenkins.

4\. Docker image publishing to Docker Hub.

5\. Application deployment on AWS EC2.

6\. Monitoring using Prometheus and Grafana.

7\. Website availability checks using Blackbox Exporter.

8\. Automated email alerts using Alertmanager and Gmail.



