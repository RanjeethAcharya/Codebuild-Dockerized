# todometer

A simple, meter-based to-do list built with Electron and React.

![todometer](TodoMeter/assets/screenshot.png)

# Docker Hub Deployment Setup

This project is configured to be built and deployed to **Docker Hub** using AWS CodeBuild. The pipeline is defined in `buildspec-docker.yml`.

## Prerequisites

1.  **Docker Hub Account**: You must have a Docker Hub account.
2.  **Docker Hub Repository**: You should have a public or private repository created on Docker Hub.
3.  **CodeBuild Project**: A CodeBuild project setup to build this source code, pointing to `buildspec-docker.yml`.

## CodeBuild Environment Variables

You need to set the following Environment Variables in your AWS CodeBuild project settings:

| Variable Name | Description | Example |
| :--- | :--- | :--- |
| `DOCKERHUB_USERNAME` | Your Docker Hub Username | `ranjeeth3302` |
| `DOCKERHUB_PASSWORD` | Your Docker Hub Access Token or Password | `dckr_pat_...` |
| `IMAGE_REPO_NAME` | The name of your Docker Hub repository | `todometer` |

## Pipeline Flow (`buildspec-docker.yml`)

1.  **Pre_build**:
    *   Logs in to Docker Hub using the provided credentials.
    *   Sets up the repository URI (`username/repo`).
    *   Sets up the Image Tag using the Git commit hash.
2.  **Build**:
    *   Runs `docker build` using the project `Dockerfile`.
    *   Tags the image with both `latest` and the specific commit hash.
3.  **Post_build**:
    *   Pushes the `latest` image to Docker Hub.
    *   Pushes the specific commit-hash tag to Docker Hub.
    *   Generates `imagedefinitions.json` (if needed for further pipeline stages).
