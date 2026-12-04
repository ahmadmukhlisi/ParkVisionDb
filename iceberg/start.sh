WAIT_SCRIPT="./wait-for-it.sh"
HOST="172.26.8.6"
PORT="8333"
TIMEOUT=30

echo "Waiting for s3 to be ready..."
$WAIT_SCRIPT $HOST:$PORT --timeout=$TIMEOUT --strict
echo "s3 is ready!"

echo "Running app.py...."
python app.py
echo "app.py is up and running!"