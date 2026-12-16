# prinde-server

Încearcă automat, la fiecare 10 minute, non-stop (se repornește singur la ~5 ore), să creeze serverul ARM gratuit din Oracle Cloud (4 → 2 → 1 OCPU).
Când reușește, deschide un Issue (primești email) și se oprește singur.

Secrete necesare (Settings → Secrets and variables → Actions):
`OCI_USER`, `OCI_TENANCY`, `OCI_FINGERPRINT`, `OCI_REGION`, `OCI_KEY` (cheia privată .pem), `SSH_PUB` (conținutul lui `~/.ssh/numarare.pub` din Cloud Shell).

Fără date personale în repo: toate identificatorii stau în Secrets.
