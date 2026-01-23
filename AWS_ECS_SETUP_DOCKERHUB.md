# AWS ECS Deployment Guide (Docker Hub Edition)

This guide explains how to deploy the TodoMeter application using **Docker Hub** as the image registry instead of AWS ECR.

## Prerequisites
- AWS Account
- Docker Hub Account (Username: `ranjeeth3302`)
- GitHub/Bitbucket repository connected to AWS CodeBuild

---

## Step 1: Prepare Docker Hub
1. Work is already done here! You are using the repository: `ranjeeth3302/todometer`.
2. Ensure this repository exists in your Docker Hub account. If not, create it as a **Public** or **Private** repository.

---

## Step 2: Configure AWS CodeBuild
We will configure CodeBuild to use the new `buildspec-docker.yml` file.

1. Go to **AWS CodeBuild** -> **Create project** (or edit existing).
2. **Project Name**: `todometer-dockerhub-build`.
3. **Source**: Connect your Git repository.
4. **Environment**:
   - **Managed Image**.
   - **OS**: Ubuntu.
   - **Runtime**: Standard.
   - **Image**: `aws/codebuild/standard:7.0`.
   - **Privileged**: **Checked** (Make sure this is checked!).
   - **Service Role**: Select your service role.
5. **Buildspec**:
   - Select **Use a buildspec file**.
   - **Buildspec name**: `buildspec-docker.yml` (Important: don't leave this blank!).
6. **Environment Variables**:
   Add the following variables in the "Additional configuration" section:

| Name | Value | Type |
| :--- | :--- | :--- |
| `DOCKERHUB_PASSWORD` | *(Your Docker Hub Password/Token)* | ParameterStore / SecretsManager (Recommended) or Plaintext |
| `DOCKERHUB_USERNAME` | `ranjeeth3302` | Plaintext |
| `IMAGE_REPO_NAME` | `todometer` | Plaintext |
| `AWS_DEFAULT_REGION` | `us-east-1` (or your region) | Plaintext |
| `CONTAINER_NAME` | `todometer-container` | Plaintext |

*Note: For `DOCKERHUB_PASSWORD`, it is highly recommended to use AWS Systems Manager Parameter Store or Secrets Manager to store the value securely and reference it here.*

---

## Step 3: Create ECS Task Definition
This tells ECS how to run your container.

1. Go to **Amazon ECS** -> **Task definitions**.
2. **Create new task definition** (Select **Fargate** for easiest setup).
3. **Name**: `todometer-dockerhub-task`.
4. **Task Role**: Default (`ecsTaskExecutionRole`).
5. **Container Definitions**:
   - **Name**: `todometer-container` (Must match the `CONTAINER_NAME` env var in CodeBuild).
   - **Image**: `ranjeeth3302/todometer:latest` (This points directly to Docker Hub).
   - **Port mappings**: 80 (TCP).
6. **Resources**: Assign 0.5 vCPU and 1 GB Memory (or as needed).
7. Click **Create**.

---

## Step 4: Create ECS Cluster & Service
1. Go to **Clusters** -> **Create Cluster**.
2. Name: `todometer-cluster`.
3. Inside the cluster, go to **Services** -> **Create**.
4. **Launch Type**: Fargate.
5. **Task Definition**: `todometer-dockerhub-task`.
6. **Service Name**: `todometer-service`.
7. **Desired tasks**: 1.
8. **Networking**: Select your VPC and Subnets. **Enable Public IP** (Required for Fargate to pull images from Docker Hub).
9. **Load Balancer** (Optional): Configure an ALB if you want a stable URL.

---

## Step 5: Execute the Build
1. Go to your **CodeBuild** project.
2. Click **Start build**.
3. Once the build succeeds:
   - It will log in to Docker Hub.
   - Build the image.
   - Push to `ranjeeth3302/todometer:latest`.
4. **Update ECS**:
   - Since the `buildspec-docker.yml` does *not* currently have the deploy commands enabled (or they might be missing specific ECS update logical for this flow), you simply need to restart your ECS task to pull the new image:
   - Go to ECS -> Cluster -> Service -> **Update Service**.
   - Check **Force new deployment**.
   - Click **Update**.

*Optional*: To automate the deployment in CodeBuild, ensure you add `ECS_CLUSTER_NAME` and `ECS_SERVICE_NAME` to your environment variables, and the buildspec `post_build` phase will handle it.
