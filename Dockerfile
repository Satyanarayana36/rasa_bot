FROM rasa/rasa:3.6.20-full

WORKDIR /app

USER root

# Copy project files
COPY . /app

# Disable telemetry prompt / tracking during build & runtime
ENV RASA_TELEMETRY_ENABLED=false

# Train the model at build time so the image is ready to serve immediately
RUN rasa train --fixed-model-name model

# Render injects the port to listen on via the $PORT env var.
# Shell form (not exec/JSON form) is required so $PORT gets expanded.
CMD rasa run --enable-api --cors "*" --host 0.0.0.0 --port $PORT
