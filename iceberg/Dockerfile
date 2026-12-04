# Use official Python base image
FROM python:3.11-slim

# Prevent Python from buffering stdout/stderr
# (important so logs appear immediately)
ENV PYTHONUNBUFFERED=1

RUN apt-get -y update && apt-get -y install curl
# create a temporary location for iceberg
RUN mkdir /tmp/warehouse
# download one month of data of the Taxi dataset
RUN curl https://d37ci6vzurychx.cloudfront.net/trip-data/yellow_tripdata_2023-01.parquet -o /tmp/yellow_tripdata_2023-01.parquet
# Set working directory
WORKDIR /app

# Copy requirements first (better Docker cache usage)
COPY requirements.txt .

# Install dependencies
RUN pip install --no-cache-dir -r requirements.txt

# Copy application code
COPY . .

RUN chmod +x wait-for-it.sh
RUN chmod +x start.sh

CMD "./start.sh"