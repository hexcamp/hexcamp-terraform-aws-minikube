#! /bin/sh

set -euxo pipefail

MINIKUBE=minikube11

# localnet.farm
HOSTED_ZONE_ID=Z0936625SVJ16SI3AHDI

IP=$1

if [ -z "$IP" ]; then
  echo "No IP available."
  exit 1
fi


# Update
#

export AWS_ACCESS_KEY_ID=$LOCALNET_FARM_DNS_ACCESS_KEY_ID
export AWS_SECRET_ACCESS_KEY=$LOCALNET_FARM_DNS_SECRET_ACCESS_KEY

AWS_IP=$(aws route53 list-resource-record-sets --hosted-zone-id $HOSTED_ZONE_ID | \
        jq -r ".ResourceRecordSets[] | select(.Name == \"$MINIKUBE.localnet.farm.\").ResourceRecords[0].Value")

#if [ "$IP" = "$AWS_IP" ]; then
#  echo No updated needed.
#  exit
#fi

update () {
  NAME="$1"
  JSON="$(cat <<EOF
    {
      "Changes": [
        {
          "Action": "UPSERT",
          "ResourceRecordSet": {
            "Name": "$NAME.localnet.farm",
            "Type": "A",
            "TTL": 300,
            "ResourceRecords": [
              {
                "Value": "$IP"
              }
            ]
          }
        }
      ]
    }
EOF
)"

  echo $JSON

  aws route53 change-resource-record-sets \
    --hosted-zone-id $HOSTED_ZONE_ID \
    --change-batch "$JSON" | cat
}

# Update $MINIKUBE.hex.camp
update $MINIKUBE
update "*.$MINIKUBE"

