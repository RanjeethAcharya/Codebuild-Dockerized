# AWS ECS Deployment Setup Guide for TodoMeter

This guide explains how to set up the Application Load Balancer (ALB), ECS Cluster, ECR Repository, and CodeBuild project to automate the deployment of the TodoMeter application.

## Prerequisites
- An AWS Account
- GitHub/Bitbucket repository connected to AWS CodeBuild (or source uploads)

---

## Step 1: Create an ECR Repository
elastic Container Registry (ECR) will store your Docker images.

1. Go to the **Amazon ECR** console.
2. Click **Create repository**.
3. Name it (e.g., `todometer-repo`).
4. Keep the default settings (Private).
5. Click **Create repository**.
6. **Note the URI** (e.g., `123456789012.dkr.ecr.us-east-1.amazonaws.com/todometer-repo`). You will need this later.

---

## Step 2: Create an ECS Cluster and Task Definition

### 2.1 Create a Task Definition
1. Go to **Amazon ECS** -> **Task definitions**.
2. Click **Create new task definition** (Select **EC2** or **Fargate** depending on your preference. **Fargate** is serverless and easier).
3. **Task Definition Name**: `todometer-task`.
4. **Task Role** & **Task Execution Role**: Select default `ecsTaskExecutionRole`.
5. **Container Definitions**:
   - **Name**: `todometer-container` (Remember this name for CodeBuild).
   - **Image**: Enter your ECR URI from Step 1, appended with `:latest`.
     - Example: `123456789012.dkr.ecr.us-east-1.amazonaws.com/todometer-repo:latest`
   - **Port mappings**: Container Port `80` (TCP).
6. Click **Create**.

### 2.2 Create a Cluster & Service
1. Go to **Clusters** -> **Create Cluster**.
2. Name it `todometer-cluster` -> **Create**.
3. Go into the cluster and click the **Services** tab -> **Create**.
4. **Launch Type**: Fargate (or EC2).
5. **Task Definition**: `todometer-task` (latest revision).
6. **Service Name**: `todometer-service`.
7. **Desired tasks**: 1.
8. **Networking**: Choose your VPC and Subnets. **Enable Public IP** if using Fargate so it can pull images.
9. **Load Balancing** (Optional but recommended): Setup an Application Load Balancer to forward traffic to port 80.
10. Click **Create Service**.

---

## Step 3: Configure AWS CodeBuild
This automates the build and deploy process.

1. Go to **AWS CodeBuild** -> **Create project**.
2. **Project Name**: `todometer-build`.
3. **Source**: Connect to your git repository (GitHub/CodeCommit/etc).
4. **Environment**:
   - **Managed Image**.
   - **Operating System**: Ubuntu.
   - **Runtime**: Standard.
   - **Image**: `aws/codebuild/standard:7.0` (or latest).
   - **Privileged**: **Checked** (Required to build Docker images).
   - **Service Role**: Create a new service role.
5. **Buildspec**:
   - Select **Use a buildspec file**.
   - It will automatically look for `buildspec.yml` in the root.
6. **Environment Variables**: Use the "Additional configuration" dropdown in the Environment section to add these:

| Name | Value | Type |
| :--- | :--- | :--- |
| `AWS_DEFAULT_REGION` | `us-east-1` (or your region) | Plaintext |
| `AWS_ACCOUNT_ID` | `Your-AWS-Account-ID` | Plaintext |
| `IMAGE_REPO_NAME` | `todometer-repo` (from Step 1) | Plaintext |
| `CONTAINER_NAME` | `todometer-container` (from Step 2.1) | Plaintext |
| `ECS_CLUSTER_NAME` | `todometer-cluster` | Plaintext |
| `ECS_SERVICE_NAME` | `todometer-service` | Plaintext |

7. Click **Create build project**.

---

## Step 4: Add Permissions to CodeBuild Role
Your CodeBuild project needs permission to push to ECR and update ECS.

1. Go to **IAM Console** -> **Roles**.
2. Search for the role created by CodeBuild (e.g., `codebuild-todometer-build-service-role`).
3. Click **Add permissions** -> **Attach policies**.
4. Add the following (or create a custom inline policy for better security):
   - `AmazonEC2ContainerRegistryPowerUser` (Allows pushing images).
   - `AmazonECS_FullAccess` (Allows updating the service).
   *Note: For production, scope these down to specific resources.*

---

## Step 5: Run the Build
1. Go back to CodeBuild.
2. Click **Start build**.
3. Watch the logs. It should:
   - Build the Docker image.
   - Push it to ECR.
   - Update the ECS Service to force a new deployment.
