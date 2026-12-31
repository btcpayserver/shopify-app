FROM node:22-alpine

# Install xdg-utils (BTCPay Server mod)
RUN apk add --no-cache bash xdg-utils git
# Install Shopify CLI globally (BTCPay Server mod)
RUN npm install -g @shopify/cli@5.2.10

RUN git config --system --add safe.directory /app
RUN su node -c "shopify config autoupgrade off"

EXPOSE 3000

WORKDIR /app

ENV NODE_ENV=production

COPY package.json package-lock.json* ./

RUN npm install && npm ci --omit=dev && npm cache clean --force

COPY . .
RUN npm install && npm cache clean --force
USER node
ENTRYPOINT ["/app/docker-entrypoint.sh"]
