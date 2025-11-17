default:
  @just --list --unsorted

flash DEVICE:
  ./garagepi/flash/flash-rpi.sh {{DEVICE}}

encrypt: encrypt-user-data encrypt-env-caddy encrypt-mosquitto-pass encrypt-mosquitto-certs
decrypt: decrypt-user-data decrypt-env-caddy decrypt-mosquitto-pass decrypt-mosquitto-certs

encrypt-user-data:
  sops --encrypt --input-type yaml --output-type yaml --encrypted-comment-regex 'sops-encrypt' garagepi/flash/cloud-init/user-data > garagepi/flash/cloud-init/user-data.enc

decrypt-user-data:
  sops --decrypt --input-type yaml --output-type yaml garagepi/flash/cloud-init/user-data.enc > garagepi/flash/cloud-init/user-data

encrypt-env-caddy:
  sops --encrypt --input-type dotenv --output-type dotenv garagepi/ansible/files/docker/.caddy.env > garagepi/ansible/files/docker/.caddy.env.enc

decrypt-env-caddy:
  sops --decrypt --input-type dotenv --output-type dotenv garagepi/ansible/files/docker/.caddy.env.enc > garagepi/ansible/files/docker/.caddy.env

encrypt-mosquitto-pass:
  sops --encrypt garagepi/ansible/files/docker/configs/mosquitto/passwd > garagepi/ansible/files/docker/configs/mosquitto/passwd.enc

decrypt-mosquitto-pass:
  sops --decrypt garagepi/ansible/files/docker/configs/mosquitto/passwd.enc > garagepi/ansible/files/docker/configs/mosquitto/passwd	

encrypt-mosquitto-certs:
  sops --encrypt garagepi/ansible/files/docker/configs/mosquitto/certs/server.key > garagepi/ansible/files/docker/configs/mosquitto/certs/server.key.enc
  sops --encrypt garagepi/ansible/files/docker/configs/mosquitto/certs/ca.key > garagepi/ansible/files/docker/configs/mosquitto/certs/ca.key.enc

decrypt-mosquitto-certs:
  sops --decrypt garagepi/ansible/files/docker/configs/mosquitto/certs/server.key.enc > garagepi/ansible/files/docker/configs/mosquitto/certs/server.key
  sops --decrypt garagepi/ansible/files/docker/configs/mosquitto/certs/ca.key.enc > garagepi/ansible/files/docker/configs/mosquitto/certs/ca.key

