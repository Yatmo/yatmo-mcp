# Yatmo MCP server, local stdio edition (same code as the npm package @yatmo/mcp).
# docker run -i --rm -e LicenceKey=YOUR_YATMO_KEY yatmohq/mcp

# Dependencies are pure JavaScript: installed once on the build machine, copied into every target architecture.
FROM --platform=$BUILDPLATFORM node:22-alpine AS deps
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci --omit=dev --ignore-scripts

FROM node:22-alpine
ENV NODE_ENV=production
WORKDIR /app
COPY --from=deps /app/node_modules ./node_modules
COPY package.json ./
COPY src ./src
COPY LICENSE README.md ./
LABEL org.opencontainers.image.title="Yatmo MCP server" \
      org.opencontainers.image.description="Neighbourhood data for AI assistants: nearest school, nursery, supermarket, public transport, train station and motorway with travel times around any property." \
      org.opencontainers.image.url="https://yatmo.com/real-estate-mcp" \
      org.opencontainers.image.documentation="https://documentation.yatmo.com/mcp" \
      org.opencontainers.image.source="https://github.com/Yatmo/yatmo-mcp" \
      org.opencontainers.image.vendor="Yatmo" \
      org.opencontainers.image.licenses="MIT" \
      org.opencontainers.image.version="1.0.0" \
      io.modelcontextprotocol.server.name="com.yatmo/yatmo"
USER node
ENTRYPOINT ["node", "src/index.js"]
