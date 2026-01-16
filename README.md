# todometer

A simple, meter-based to-do list built with Electron and React.

![todometer](TodoMeter/assets/screenshot.png)

# AWS CodeBuild & ECS Deployment Setup

This project is configured to be built and deployed using AWS CodeBuild and Amazon ECS. The pipeline is defined in `buildspec.yml`.

## Prerequisites

1.  **Amazon ECR Repository**: You must have an Elastic Container Registry (ECR) repository created to store your Docker images.
2.  **Amazon ECS Service**: You should have an ECS Cluster and Service running.
3.  **CodeBuild Project**: A CodeBuild project setup to build this source code.

## CodeBuild Environment Variables

You need to set the following Environment Variables in your AWS CodeBuild project settings:

| Variable Name | Description | Example |
| :--- | :--- | :--- |
| `AWS_ACCOUNT_ID` | Your 12-digit AWS Account ID | `123456789012` |
| `IMAGE_REPO_NAME` | The name of your ECR repository | `my-app-repo` |
| `CONTAINER_NAME` | The container name defined in your ECS Task Definition | `my-app-container` |

## Pipeline Flow

1.  **Pre_build**:
    *   Logs in to Amazon ECR.
    *   Sets up repository URI and Image Tag (using Git commit hash).
2.  **Build**:
    *   Runs `docker build`.
    *   **Note**: The included `Dockerfile` runs unit tests (`npm run test`) during the build stage. If tests fail, the build will fail, preventing deployment.
3.  **Post_build**:
    *   Pushes the `latest` and commit-hashed images to ECR.
    *   Generates `imagedefinitions.json`.

## ECS Deployment

The `buildspec.yml` produces an artifact named `imagedefinitions.json`.
*   In **AWS CodePipeline**, add a "Deploy" stage using **Amazon ECS**.
*   Select "Amazon ECS" as the deploy provider.
*   Input the file `imagedefinitions.json` as the input artifact for the deploy stage.
