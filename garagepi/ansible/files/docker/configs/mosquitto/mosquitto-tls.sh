#!/bin/bash

# Set your hostname or IP address
HOSTNAME="${1:-localhost}"

if [ "$#" -lt 1 ]
then
  echo "No arguments supplied"
  exit 1
fi

echo "Generating certificates for: $HOSTNAME"

# Create certs directory if it doesn't exist
mkdir -p certs
cd certs

# Generate CA key and certificate
echo "Generating CA certificate..."
openssl genrsa -out ca.key 2048
openssl req -x509 -new -nodes \
  -key ca.key -subj "/CN=Mosquitto CA" \
  -days 1825 -out ca.crt

# Generate server key
echo "Generating server certificate..."
openssl genrsa -out server.key 2048

cat > csr.conf <<EOF
[ req ]
default_bits = 2048
prompt = no
default_md = sha256
req_extensions = req_ext
distinguished_name = dn

[ dn ]
CN = ${HOSTNAME}

[ req_ext ]
subjectAltName = @alt_names

[ alt_names ]
IP.1 = ${HOSTNAME}
EOF

# Generate a certificate request
openssl req -new -key server.key -out server.csr -config csr.conf

# Sign the requested cert
openssl x509 -req -in server.csr -CA ca.crt -CAkey ca.key \
  -CAcreateserial -out server.crt -days 10000 \
  -extensions req_ext -extfile csr.conf

# Clean up CSR if it exists
if [ -f server.csr ]; then
    rm server.csr
fi

echo ""
echo "Certificates generated successfully!"
echo "Files created:"
ls -lh

cd ../..