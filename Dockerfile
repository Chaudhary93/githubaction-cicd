# Stage 1: Build the React application
FROM node:20-alpine AS build
WORKDIR /app
COPY package*.json ./
RUN npm ci
COPY . .
RUN npm run build

# Stage 2: Serve with Nginx
FROM nginx:alpine
# Copy built assets (supports both Create React App 'build' and Vite 'dist')
RUN mkdir -p /app_build
COPY --from=build /app /app_build
RUN if [ -d "/app_build/dist" ]; then cp -r /app_build/dist/* /usr/share/nginx/html/; \
    elif [ -d "/app_build/build" ]; then cp -r /app_build/build/* /usr/share/nginx/html/; fi \
    && rm -rf /app_build

EXPOSE 3000
CMD ["nginx", "-g", "daemon off;"]
