# DevOps Documentation for TodoMeter

This repository contains the source code and configuration for building, containerizing, and deploying the **TodoMeter** application. TodoMeter is a meter-based to-do list application built with React and Electron. For the purpose of this DevOps configuration, it is containerized as a web application served by Nginx/Serve in a Docker container.

## 1. Repository Structure

*   **`TodoMeter/`**: The main application source code.
    *   `Dockerfile`: Multi-stage Dockerfile for building the application and serving it.
    *   `package.json`: Dependencies and scripts for the Node.js application.
    *   `AWS_ECS_SETUP_GUIDE.md`: Detailed guide for setting up AWS ECS resources.
*   **`buildspec.yml`**: AWS CodeBuild configuration for building the Docker image, pushing to **AWS ECR**, and updating an **AWS ECS** service.
*   **`buildspec-docker.yml`**: AWS CodeBuild configuration for building the Docker image and pushing it to **Docker Hub**.
*   **`README.md`**: General project README.

## 2. Prerequisites

To work with this project locally or setting up the pipelines, you need:

*   **Node.js**: v20 or higher.
*   **Docker**: For building and running containers locally.
*   **AWS CLI**: (Optional) For testing AWS credentials and ECR login locally.

## 3. Local Development

### Running the App Locally (Node.js)

1.  Navigate to the application directory:
    ```bash
    cd TodoMeter
    ```
2.  Install dependencies:
    ```bash
    npm install
    ```
3.  Start the development server:
    ```bash
    npm run dev
    ```
    This will start the Vite dev server for local testing.

### Building and Running with Docker

To test the containerized version of the application:

1.  From the root of the repository, build the Docker image:
    ```bash
    docker build -t todometer TodoMeter/
    ```
2.  Run the container:
    ```bash
    docker run -p 8080:80 todometer
    ```
3.  Access the application at `http://localhost:8080`.

## 4. CI/CD Pipelines

This repository supports two primary CI/CD workflows using AWS CodeBuild.

### Pipeline A: Deploy to AWS ECS (`buildspec.yml`)

This pipeline builds the application and deploys it to Amazon Elastic Container Service (ECS).

*   **Build Spec File**: `buildspec.yml`
*   **Steps**:
    1.  Login to Amazon ECR.
    2.  Login to Docker Hub (to pull base images without rate limits).
    3.  Build the Docker image.
    4.  Tag the image with the commit hash and `latest`.
    5.  Push the image to the configured Amazon ECR repository.
    6.  Update the specified AWS ECS Service to force a new deployment.
    7.  Generate `imagedefinitions.json` for potential CodePipeline usage.

*   **Required Environment Variables (CodeBuild)**:
    | Variable Name | Description | Example |
    | :--- | :--- | :--- |
    | `AWS_DEFAULT_REGION` | AWS Region for ECR/ECS | `us-east-1` |
    | `AWS_ACCOUNT_ID` | Your AWS Account ID | `123456789012` |
    | `IMAGE_REPO_NAME` | Name of the ECR Repository | `todometer-repo` |
    | `DOCKERHUB_USERNAME` | Docker Hub Username (for pull) | `user123` |
    | `DOCKERHUB_PASSWORD` | Docker Hub Password/Token | `token...` |
    | `ECS_CLUSTER_NAME` | Name of the ECS Cluster | `todometer-cluster` |
    | `ECS_SERVICE_NAME` | Name of the ECS Service | `todometer-service` |
    | `CONTAINER_NAME` | Container name in Task Def | `todometer-container` |

    > **Note:** See `TodoMeter/AWS_ECS_SETUP_GUIDE.md` for detailed instructions on creating these AWS resources.

### Pipeline B: Push to Docker Hub (`buildspec-docker.yml`)

This pipeline builds the application and pushes it to a public or private Docker Hub repository.

*   **Build Spec File**: `buildspec-docker.yml`
*   **Steps**:
    1.  Login to Docker Hub.
    2.  Build the Docker image.
    3.  Tag the image.
    4.  Push `latest` and commit-hash tags to Docker Hub.

*   **Required Environment Variables (CodeBuild)**:
    | Variable Name | Description | Example |
    | :--- | :--- | :--- |
    | `DOCKERHUB_USERNAME`| Your Docker Hub Username | `ranjeeth3302` |
    | `DOCKERHUB_PASSWORD`| Your Docker Hub Password/Token | `********` |
    | `IMAGE_REPO_NAME` | Docker Hub Repo Name | `todometer` |

## 5. Dockerfile Details

The `TodoMeter/Dockerfile` uses a multi-stage build process to ensure a small final image size:

*   **Stage 1 (`build`)**:
    *   Based on `node:20`.
    *   Installs system dependencies required for Electrons dependencies (even though we are deploying web, the build process might require them for `npm install` to succeed).
    *   Runs `npm install` and `npm run test`.
    *   Builds the React renderer: `npm run build:renderer`.
*   **Stage 2 (Final)**:
    *   Based on `node:20-alpine`.
    *   Installs `serve` (a static file server).
    *   Copies the built assets (`dist/renderer`) from the build stage.
    *   Exposes port 80.
    *   CMD: `serve -s dist/renderer -l 80`.

## 6. Deployment Reference

For setting up the AWS Environment (ECR, ECS, IAM Roles, ALB), please refer to the detailed guide located at:

**`TodoMeter/AWS_ECS_SETUP_GUIDE.md`**
