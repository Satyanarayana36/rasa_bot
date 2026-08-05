FROM rasa/rasa:3.6.20-full

WORKDIR /app

COPY . /app

USER root

RUN pip install -r requirements.txt

RUN mkdir -p /app/models && chown -R 1001:1001 /app/models

USER 1001

RUN rasa train

EXPOSE 5005

CMD ["run", "--enable-api", "--cors", "*", "--port", "5005"]
