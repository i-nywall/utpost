

set -euo pipefail

: "${REPO:?Sätt REPO=<ägare>/<repo>}"
: "${SHA:?Sätt SHA=<hela git-sha:n på main>}"

if [[ "${REPO}" != */* ]]; then
  echo "REPO måste ha formatet ägare/repo"
  exit 1
fi

RG="${RG:-utpost-adrian-wawrzynowicz-rg}"
LOC="${LOC:-swedencentral}"
ENV_NAME="${ENV_NAME:-utpost-env}"
APP="${APP:-utpost-staging}"

OWNER_LC="$(echo "${REPO%%/*}" | tr '[:upper:]' '[:lower:]')"
REPO_NAME="$(echo "${REPO##*/}" | tr '[:upper:]' '[:lower:]')"

IMAGE_API="ghcr.io/${OWNER_LC}/${REPO_NAME}-api:sha-${SHA:0:7}"
IMAGE_CLIENT="ghcr.io/${OWNER_LC}/${REPO_NAME}-client:sha-${SHA:0:7}"

echo "→ Images:"
echo "  API:    ${IMAGE_API}"
echo "  Client: ${IMAGE_CLIENT}"

echo "→ Container Apps extension"
az extension add --name containerapp --upgrade --only-show-errors
az provider register --namespace Microsoft.App --wait

echo "→ Resource group ${RG}"
az group create \
  --name "${RG}" \
  --location "${LOC}" \
  --output none

if az containerapp env show \
  --name "${ENV_NAME}" \
  --resource-group "${RG}" \
  --output none 2>/dev/null; then
  echo "→ Environment ${ENV_NAME} finns redan"
else
  echo "→ Skapar environment ${ENV_NAME}"
  az containerapp env create \
    --name "${ENV_NAME}" \
    --resource-group "${RG}" \
    --location "${LOC}" \
    --logs-destination none \
    --output none
fi

ENV_ID="$(az containerapp env show \
  --name "${ENV_NAME}" \
  --resource-group "${RG}" \
  --query id \
  --output tsv)"

if az containerapp show \
  --name "${APP}" \
  --resource-group "${RG}" \
  --output none 2>/dev/null; then

  echo "→ Appen finns redan – uppdaterar images"

  az containerapp update \
    --name "${APP}" \
    --resource-group "${RG}" \
    --container-name api \
    --image "${IMAGE_API}" \
    --set-env-vars POSTGRES_URL=secretref:database-url SEED_ON_START=1 \
    --output none

  az containerapp update \
    --name "${APP}" \
    --resource-group "${RG}" \
    --container-name client \
    --image "${IMAGE_CLIENT}" \
    --output none

else
  echo "→ Skapar ny staging-app"

  JWT_SECRET="$(openssl rand -hex 32)"
  DB_PASSWORD="$(openssl rand -hex 16)"

  TMP="$(mktemp)"
  trap 'rm -f "${TMP}"; unset JWT_SECRET DB_PASSWORD' EXIT

  sed \
    -e "s|__LOCATION__|${LOC}|g" \
    -e "s|__APP__|${APP}|g" \
    -e "s|__RG__|${RG}|g" \
    -e "s|__ENV_ID__|${ENV_ID}|g" \
    -e "s|__IMAGE_API__|${IMAGE_API}|g" \
    -e "s|__IMAGE_CLIENT__|${IMAGE_CLIENT}|g" \
    -e "s|__JWT_SECRET__|${JWT_SECRET}|g" \
    -e "s|__DB_PASSWORD__|${DB_PASSWORD}|g" \
    "$(dirname "$0")/staging.yaml" > "${TMP}"

  az containerapp create \
    --resource-group "${RG}" \
    --name "${APP}" \
    --yaml "${TMP}" \
    --output none

  rm -f "${TMP}"
  unset JWT_SECRET DB_PASSWORD
  trap - EXIT
fi

FQDN="$(az containerapp show \
  --name "${APP}" \
  --resource-group "${RG}" \
  --query properties.configuration.ingress.fqdn \
  --output tsv)"

echo
echo "Klart. Appen: https://${FQDN}"
echo "SHA: ${SHA}"
echo "Kontroll: curl -s https://${FQDN}/api/health"
