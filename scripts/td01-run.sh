#!/bin/bash

docker run -d \
  --name td01-web \
  --restart=no \
  --label course.lab=TD01 \
  --label course.environment=course-lab \
  -p 127.0.0.1:8080:8080 \
  "$NGINX_IMAGE"
