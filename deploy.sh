#!/usr/bin/env bash

COMMIT="$(git log -1 --format=%H)"
pushd .
TEMP_DIR=$(mktemp -d)
echo "COMMIT=${COMMIT}"
echo "VERSION=$(git describe --tags --abbrev=0)"
cd "$TEMP_DIR"
echo "Creating plugin in directory: ${TEMP_DIR}"
cp -rf /app/* "${TEMP_DIR}"

cp shopify.app.toml.example shopify.app.toml

replace() {
    local content
    content="$(<"$1")"
    content=${content//"$2"/"$3"}
    printf '%s\n' "$content" > "$1"
}
replace shopify.app.toml APP_NAME "$APP_NAME"
replace shopify.app.toml CLIENT_ID "$CLIENT_ID"
replace shopify.app.toml PLUGIN_URL "$PLUGIN_URL"
replace extensions/btcpaycheckout/src/Checkout.jsx PLUGIN_URL "$PLUGIN_URL"
echo "Settings saved"

if shopify app deploy --allow-updates --no-color; then
echo "SUCCESS=true"
else
echo "SUCCESS=false"
fi

popd

rm -rf "$TEMP_DIR"