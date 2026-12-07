FROM python:3.12-slim
WORKDIR /srv
ENV PYTHONDONTWRITEBYTECODE=1 PYTHONUNBUFFERED=1
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY app/ app/
COPY data/ data/
ARG APP_VERSION=dev
ENV APP_VERSION=${APP_VERSION} DB_PATH=/data/day56.db
USER 10001
EXPOSE 8000
CMD ["python", "-m", "app.main"]
