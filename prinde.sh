#!/bin/bash
# O singura trecere: incearca sa creeze serverul ARM gratuit (4 -> 2 -> 1 OCPU).
# Ruleaza in GitHub Actions. Iesire: 0 = nimic de facut / fara loc, 10 = PRINS, 1 = eroare.
NUME="numarare"
C="$OCI_TENANCY"

for ST in RUNNING PROVISIONING STARTING STOPPED; do
  EX=$(oci compute instance list -c "$C" --display-name "$NUME" --lifecycle-state $ST --query 'data[0].id' --raw-output 2>/dev/null)
  if [[ "$EX" == ocid1.instance* ]]; then echo "Serverul exista deja ($ST)."; echo "EXISTA=1" >> "$GITHUB_ENV"; exit 0; fi
done

AD=$(oci iam availability-domain list -c "$C" --query 'data[0].name' --raw-output)
IMG=$(oci compute image list -c "$C" --operating-system "Canonical Ubuntu" --operating-system-version "22.04" \
      --shape "VM.Standard.A1.Flex" --sort-by TIMECREATED --sort-order DESC --query 'data[0].id' --raw-output)
SUB=$(oci network subnet list -c "$C" --display-name "subnet-$NUME" --query 'data[0].id' --raw-output 2>/dev/null)
[[ "$IMG" == ocid1.image* ]] || { echo "EROARE: imaginea Ubuntu ARM nu a fost gasita"; exit 1; }
[[ "$SUB" == ocid1.subnet* ]] || { echo "EROARE: reteaua subnet-$NUME lipseste (ruleaza o data prinde_server.sh in Cloud Shell)"; exit 1; }
printf "%s\n" "$SSH_PUB" | tr -d "\r" | grep -m1 "^ssh-" > /tmp/k.pub || { echo "EROARE: SSH_PUB nu incepe cu ssh-rsa"; exit 1; }

for CFG in "4 24" "2 12" "1 6"; do
  set -- $CFG
  OUT=$(oci compute instance launch -c "$C" --availability-domain "$AD" \
        --shape "VM.Standard.A1.Flex" --shape-config "{\"ocpus\":$1,\"memoryInGBs\":$2}" \
        --image-id "$IMG" --subnet-id "$SUB" --assign-public-ip true \
        --display-name "$NUME" --boot-volume-size-in-gbs 100 \
        --ssh-authorized-keys-file /tmp/k.pub --query 'data.id' --raw-output 2>&1)
  if [[ "$OUT" == ocid1.instance* ]]; then
    oci compute instance get --instance-id "$OUT" --wait-for-state RUNNING --max-wait-seconds 600 >/dev/null
    IP=$(oci compute instance list-vnics --instance-id "$OUT" --query 'data[0]."public-ip"' --raw-output)
    echo "PRINS: $1 OCPU / $2 GB, IP $IP"
    { echo "PRINS=1"; echo "CFG=$1 OCPU / $2 GB"; echo "IP=$IP"; } >> "$GITHUB_ENV"
    exit 0
  fi
  if echo "$OUT" | grep -qiE "capacity"; then echo "$1 OCPU: fara loc"
  elif echo "$OUT" | grep -qiE "TooManyRequests|429"; then echo "$1 OCPU: prea multe cereri"; sleep 30
  elif echo "$OUT" | grep -qiE "LimitExceeded"; then echo "EROARE: limita contului depasita"; echo "$OUT"; exit 1
  else echo "EROARE neasteptata:"; echo "$OUT"; exit 1
  fi
done
echo "Fara loc acum. Reincerc la urmatoarea rulare."
