
set -euo pipefail

REPO="${REPO:-i-nywall/utpost}"
RG="${RG:-utpost-adrian-wawrzynowicz-rg}"
APP="${APP:-utpost-staging}"
GH_ENV="${GH_ENV:-azure-staging}"
NAME="${NAME:-utpost-github-oidc}"

SUB="$(az account show --query id -o tsv)"
TENANT="$(az account show --query tenantId -o tsv)"

if [[ -z "$SUB" || -z "$TENANT" ]]; then
  echo "ERROR: Azure subscription or tenant not found."
  exit 1
fi

echo "→ App registration: ${NAME}"

APPID="$(az ad app list --display-name "$NAME" --query '[0].appId' -o tsv)"

if [[ -z "$APPID" ]]; then
  APPID="$(az ad app create --display-name "$NAME" --query appId -o tsv)"
  echo "   Created app registration: ${APPID}"
else
  echo "   Existing app registration: ${APPID}"
fi

SPID="$(az ad sp list --filter "appId eq '${APPID}'" --query '[0].id' -o tsv)"

if [[ -z "$SPID" ]]; then
  SPID="$(az ad sp create --id "$APPID" --query id -o tsv)"
  echo "   Created service principal: ${SPID}"
else
  echo "   Existing service principal: ${SPID}"
fi

echo "→ Contributor role on resource group: ${RG}"
echo "   Already verified in Azure PowerShell; no new assignment needed."

echo "→ GitHub repository identity"

REPO_ID="$(gh api "repos/${REPO}" --jq .id)"
OWNER_ID="$(gh api "repos/${REPO}" --jq .owner.id)"

SUBJECT="repo:${REPO%%/*}@${OWNER_ID}/${REPO##*/}@${REPO_ID}:environment:${GH_ENV}"
FC_NAME="github-${GH_ENV}"

FC="{\"name\":\"${FC_NAME}\",\"issuer\":\"https://token.actions.githubusercontent.com\",\"subject\":\"${SUBJECT}\",\"description\":\"GitHub Actions OIDC for ${REPO} ${GH_ENV}\",\"audiences\":[\"api://AzureADTokenExchange\"]}"

echo "→ GitHub OIDC federated credential"

EXISTING="$(az ad app federated-credential list --id "$APPID" --query "[?name=='${FC_NAME}'].name | [0]" -o tsv)"

if [[ -n "$EXISTING" ]]; then
  az ad app federated-credential update \
    --id "$APPID" \
    --federated-credential-id "$FC_NAME" \
    --parameters "$FC" \
    --output none
  echo "   Existing credential updated."
else
  az ad app federated-credential create \
    --id "$APPID" \
    --parameters "$FC" \
    --output none
  echo "   Credential created."
fi

URL="$(az containerapp show \
  --name "$APP" \
  --resource-group "$RG" \
  --query properties.configuration.ingress.fqdn \
  -o tsv)"

if [[ -z "$URL" ]]; then
  echo "ERROR: Could not read Container App URL."
  exit 1
fi

URL="https://${URL}/"

echo
echo "Klart. Lägg in på GitHub-miljön ${GH_ENV} (variables, inte secrets):"
echo
echo "  gh api -X PUT repos/${REPO}/environments/${GH_ENV} > /dev/null"
echo "  gh variable set AZURE_CLIENT_ID       --env ${GH_ENV} --repo ${REPO} --body ${APPID}"
echo "  gh variable set AZURE_TENANT_ID       --env ${GH_ENV} --repo ${REPO} --body ${TENANT}"
echo "  gh variable set AZURE_SUBSCRIPTION_ID --env ${GH_ENV} --repo ${REPO} --body ${SUB}"
echo "  gh variable set AZURE_RG              --env ${GH_ENV} --repo ${REPO} --body ${RG}"
echo "  gh variable set AZURE_APP             --env ${GH_ENV} --repo ${REPO} --body ${APP}"
echo "  gh variable set AZURE_URL             --env ${GH_ENV} --repo ${REPO} --body '${URL}'"
echo
echo "OIDC subject:"
echo "${SUBJECT}"
echo
echo "Done."
