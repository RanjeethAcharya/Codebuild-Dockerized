# React Landing Page Project

This project contains a React-based landing page Dockerized for deployment.

## Project Structure
- `mylandingpage/`: Contains the React source code.
- `Dockerfile`: Multi-stage Dockerfile to build the React app and serve it with Nginx.

## Usage

### Build the Docker Image
```bash
docker build -t my-landing-page .
```

### Run the Container
```bash
docker run -d -p 8080:80 my-landing-page
```

Access the application at `http://localhost:8080`.
