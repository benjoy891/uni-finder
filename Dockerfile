FROM python:3.11-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1

WORKDIR /app

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY . .

# Collect the admin's CSS and images into /app/staticfiles while building.
# Django refuses to start without a SECRET_KEY, so we give it a throwaway
# one just for this build step. It is NOT used by the live app.
RUN SECRET_KEY=build-only-not-secret python manage.py collectstatic --noinput

EXPOSE 8000

# Start gunicorn instead of runserver.
# ${PORT:-8000} means: use the port the host gives us (Render sets PORT),
# or 8000 if it isn't set (your computer).
# 1 worker + 4 threads keeps memory low, which matters on a free 512 MB plan.
CMD ["sh", "-c", "gunicorn config.wsgi:application --bind 0.0.0.0:${PORT:-8000} --workers 1 --threads 4 --timeout 120"]