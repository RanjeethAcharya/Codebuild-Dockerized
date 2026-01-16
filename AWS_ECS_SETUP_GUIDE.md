# AWS ECS Service Creation & Deployment Guide

This guide details the step-by-step process to set up the AWS infrastructure required to deploy the **Todometer** application using Amazon ECS (Elastic Container Service) and AWS CodePipeline.

## Prerequisites

*   An AWS Account.
*   AWS CLI installed and configured (optional, but helpful).
*   Source code hosted on a version control system supported by CodePipeline (e.g., GitHub, AWS CodeCommit, Bitbucket).

---

## Step 1: Create an ECR Repository

This repository will store your Docker images.

1.  Go to the **Amazon Elastic Container Registry (ECR)** console.
2.  Click **Create repository**.
3.  **Visibility settings**: Private.
4.  **Repository name**: Enter a name (e.g., `todometer-repo`).
5.  Keep other settings as default and click **Create repository**.
6.  **Note**: Copy the `URI` of the repository (e.g., `123456789012.dkr.ecr.us-east-1.amazonaws.com/todometer-repo`). You will need this later.

---

## Step 2: Create an ECS Cluster

The cluster is the logical grouping of tasks or services.

1.  Go to the **Amazon ECS** console.
2.  Click **Clusters** -> **Create cluster**.
3.  **Cluster name**: Enter a name (e.g., `todometer-cluster`).
4.  **Infrastructure**: Select **AWS Fargate (serverless)**.
5.  Click **Create**.

---

## Step 3: Create a Task Definition

The task definition describes how the container should run (CPU, Memory, Image, Ports).

1.  Go to **Task definitions** -> **Create new task definition**.
2.  **Task definition family**: Enter a name (e.g., `todometer-task`).
3.  **Launch type**: Select **AWS Fargate**.
4.  **OS Architecture**: Linux / X86_64.
5.  **Task size**:
    *   **CPU**: `.5 vCPU`
    *   **Memory**: `1 GB`
6.  **Container - 1**:
    *   **Name**: Enter a container name (e.g., `todometer-container`). **Important**: Remember this name; it matches the `CONTAINER_NAME` variable in CodeBuild.
    *   **Image URI**: For the initial setup, you can use the ECR URI you created in Step 1. *Note: If the repo is empty, the first task start will fail, but that's okay. The pipeline will fix it. Alternatively, use a placeholder like `nginx:alpine` to get the service running first.*
    *   **Container port**: `80`.
    *   **Protocol**: `TCP`.
7.  Click **Create**.

---

## Step 4: Create the ECS Service

The service ensures your desired number of tasks are running and (optionally) attaches a Load Balancer.

> **Crucial for Pipeline**: You **must** create a Service for AWS CodePipeline to work. The pipeline deploys by acting as a "rolling update" to an existing service. It cannot deploy to a standalone task.

1.  Go to your Cluster (`todometer-cluster`).
2.  Under the **Services** tab, click **Create**.
3.  **Compute configuration**: Launch type -> Fargate.
4.  **Deployment configuration**: Service.
5.  **Family**: Select the task definition created in Step 3 (`todometer-task`).
6.  **Service name**: Enter a name (e.g., `todometer-service`).
7.  **Desired tasks**: `1`.
8.  **Networking**:
    *   **VPC**: Select your default VPC.
    *   **Subnets**: Select at least two subnets.
    *   **Security group**: Create a new security group or select an existing one. **Ensure that Inbound Rule allows separate Custom TCP Port 80 from "Anywhere" (0.0.0.0/0)** so you can access the app.
    *   **Public IP**: Turned **ON**.
9.  **Load Balancing** (Optional but recommended):
    *   If you want a stable URL, setup an Application Load Balancer.
10. Click **Create**.

---

## Step 5: Configure Build and Pipeline

Now, automate the deployment.

### 5a. Create CodeBuild Project

1.  Go to **AWS CodeBuild** -> **Create project**.
2.  **Project name**: `todometer-build`.
3.  **Source**: Choose your source provider (e.g., GitHub) and connect repository.
4.  **Environment**:
    *   **Managed image**.
    *   **OS**: Ubuntu.
    *   **Runtime**: Standard.
    *   **Image**: `aws/codebuild/standard:7.0` (or latest).
    *   **Privileged**: **Checked** (Enable this flag to build Docker images).
5.  **Buildspec**: Use a buildspec file.
6.  **Environment Variables** (Add these):
    *   `AWS_ACCOUNT_ID`: Your AWS Account ID.
    *   `IMAGE_REPO_NAME`: `todometer-repo` (from Step 1).
    *   `CONTAINER_NAME`: `todometer-container` (from Step 3).
7.  **Service Role**: Ensure the role created has permissions to push to ECR. You may need to attach `AmazonEC2ContainerRegistryPowerUser` policy to the CodeBuild service role in IAM.
8.  Click **Create build project**.

### 5b. Create CodePipeline

1.  Go to **AWS CodePipeline** -> **Create pipeline**.
2.  **Pipeline name**: `todometer-pipeline`.
3.  **Source Stage**: Select your source (GitHub/CodeCommit).
4.  **Build Stage**: Select **AWS CodeBuild** and choose the project created in Step 5a (`todometer-build`).
5.  **Deploy Stage**:
    *   **Deploy provider**: **Amazon ECS**.
    *   **Cluster name**: `todometer-cluster`.
    *   **Service name**: `todometer-service`.
    *   **Image definitions file**: `imagedefinitions.json`.
6.  Click **Create pipeline**.

## Summary

Once the pipeline runs:
1.  CodeBuild will build the Docker image from the `TodoMeter` folder.
2.  It will push the image to ECR.
3.  It will generate `imagedefinitions.json` pointing to the new image.
4.  CodePipeline will trigger ECS to update the Service with the new image.
