# Build Stage
FROM node:16-alpine as build
WORKDIR /app
COPY mylandingpage/package*.json ./
RUN npm install
COPY mylandingpage/ ./
RUN npm run build

# Serve Stage
FROM nginx:alpine
COPY --from=build /app/docs /usr/share/nginx/html
EXPOSE 80
CMD ["nginx", "-g", "daemon off;"]
