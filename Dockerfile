# syntax=docker/dockerfile:1.7

# Frozen by the semester version manifest. Students may override this build
# argument only with another instructor-approved digest.
ARG PYTHON_IMAGE=python:3.12-slim@sha256:44ff437bba879d4941b710a369a8f19266aea34b29002807f0c487fabc9eec9b

FROM ${PYTHON_IMAGE} AS builder
ENV PIP_DISABLE_PIP_VERSION_CHECK=1 \
    PIP_NO_CACHE_DIR=1 \
    PYTHONDONTWRITEBYTECODE=1
WORKDIR /build
COPY requirements.txt ./

# STUDENT-TASK(TD02): install the hash-locked dependencies into an artifact
# that can be copied into a minimal runtime stage. Do not copy application
# source before this dependency step.

#Création de l'environnement virtuel.
RUN python -m venv /opt/venv

#On active cet environnement virtuel. 
ENV PATH="/opt/venv/bin:$PATH"

#Installation des dépendances listées dans le fichier.
RUN pip install -r requirements.txt

# STUDENT-TASK(TD02): add a separate runtime stage that:
# - consumes the same locked PYTHON_IMAGE argument;
# - accepts APP_VERSION, GIT_SHA and SOURCE_URL build arguments;
# - records OCI version, source and full Git revision labels;
# - copies only the dependency artifact and required application files;
# - creates and selects UID/GID 10001;
# - exposes port 8000 and documents SIGTERM behavior;
# - starts Gunicorn as the exec-form PID 1 command;
# - implements a bounded liveness health check.

# - consumes the same locked PYTHON_IMAGE argument;
FROM ${PYTHON_IMAGE}

# - accepts APP_VERSION, GIT_SHA and SOURCE_URL build arguments;
ARG APP_VERSION
ARG GIT_SHA
ARG SOURCE_URL

# - records OCI version, source and full Git revision labels;
LABEL org.opencontainers.image.version="${APP_VERSION}" \
      org.opencontainers.image.revision="${GIT_SHA}" \
      org.opencontainers.image.source="${SOURCE_URL}"

# Configuration du dossier de travail (nécessaire pour la suite)
WORKDIR /app
ENV PATH="/opt/venv/bin:$PATH" \
    PYTHONDONTWRITEBYTECODE=1

# - copies only the dependency artifact and required application files;
COPY --from=builder /opt/venv /opt/venv
COPY wsgi.py gunicorn.conf.py ./
COPY app ./app

ARG APP_VERSION
ENV APP_VERSION=${APP_VERSION}

ARG GIT_SHA
ENV GIT_SHA=${GIT_SHA}

# - creates and selects UID/GID 10001;
RUN groupadd -g 10001 api_group && \
    useradd -u 10001 -g api_group -s /bin/false api_user
USER 10001:10001

# - exposes port 8000 and documents SIGTERM behavior;
EXPOSE 8000
STOPSIGNAL SIGTERM

# - implements a bounded liveness health check.
HEALTHCHECK --interval=30s --timeout=3s --retries=3 \
  CMD python -c "import urllib.request; urllib.request.urlopen('http://127.0.0.1:8000/healthz')" || exit 1

# - starts Gunicorn as the exec-form PID 1 command;
CMD ["gunicorn", "--bind", "0.0.0.0:8000", "wsgi:application"]

