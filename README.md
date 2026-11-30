# Yatmo MCP server: neighbourhood data for AI assistants and agents

[![Listed on mcpservers.org](https://mcpservers.org/badge.svg)](https://mcpservers.org/servers/yatmo/yatmo-mcp)
[![Yatmo/yatmo-mcp MCP server](https://glama.ai/mcp/servers/Yatmo/yatmo-mcp/badges/score.svg)](https://glama.ai/mcp/servers/Yatmo/yatmo-mcp)

[Yatmo](https://yatmo.com) exposes its neighbourhood intelligence to AI clients through a remote
[MCP](https://modelcontextprotocol.io) server. Connect Claude, Cursor, VS Code or your own agent, and it can answer
"what is around this property?" with real data: nearest school, nursery, supermarket, public transport, train station,
motorway access, distances with travel times, and a quotable summary paragraph, in 25 countries.

Two ways to use it: the **hosted server** operated by Yatmo at `https://mcp.yatmo.com/mcp/v1` (Streamable HTTP, nothing to
install), or the **local edition** in this repository (`npx -y @yatmo/mcp`, stdio), which exposes the same four tools and
calls the Yatmo API with your key. This repository also holds ready-to-copy client configurations and a quick start. Full documentation:
[documentation.yatmo.com/mcp](https://documentation.yatmo.com/mcp).

## The four tools

| Tool | Returns |
|---|---|
| `yatmo_get_location_summary` | A human-readable neighbourhood paragraph plus the nearest school, nursery, supermarket, transport and the reverse-geocoded place |
| `yatmo_get_nearby_pois` | An ordered list of points of interest around a property, optionally filtered by category, within a radius |
| `yatmo_get_nearest_by_category` | The single nearest place of a category, with distance and travel time |
| `yatmo_get_accessibility_profile` | Public-transport presence, nearest stop, nearest train station, nearest motorway access |

All tools take `latitude`, `longitude`, `country` (BE, FR, UK...) and `language`, and return the same envelope:
`text` (a summary the assistant can quote), `facts` (structured data), `warnings` and `metadata`. Categories use one
vocabulary everywhere: `school`, `nursery`, `supermarket`, `public_transport`, `train_station`, `motorway`.
Details: [tools reference](https://documentation.yatmo.com/mcp/tools).

## Authentication

Every request carries your Yatmo **backend** key in the `LicenceKey` header (`LicenseKey` is accepted too). Keep the
key in the client's secret store, never in a public web page: the key grants access to your Yatmo account. Get a key at
[yatmo.com](https://yatmo.com); [keys explained](https://documentation.yatmo.com/license).

## Connect a client

**Generic remote-MCP configuration** ([configs/mcp.json](configs/mcp.json)), accepted by most clients, sometimes under a
slightly different parent key:

```json
{
  "mcpServers": {
    "yatmo": {
      "url": "https://mcp.yatmo.com/mcp/v1",
      "headers": { "LicenceKey": "YOUR_KEY" }
    }
  }
}
```

**Claude.ai and Claude Desktop**: Settings > Connectors > Add custom connector, URL `https://mcp.yatmo.com/mcp/v1`,
custom header `LicenceKey: YOUR_KEY`. The four tools appear once the connector is enabled.

**Claude Code**:

```bash
claude mcp add --transport http yatmo https://mcp.yatmo.com/mcp/v1 --header "LicenceKey: YOUR_KEY"
```

**Cursor**: copy [configs/cursor/mcp.json](configs/cursor/mcp.json) to `.cursor/mcp.json` in your project (or to
`~/.cursor/mcp.json` for every project).

**VS Code (Copilot agent mode)**: copy [configs/vscode/mcp.json](configs/vscode/mcp.json) to `.vscode/mcp.json`.

**Your own agent** (Anthropic, OpenAI or any LLM SDK): use an MCP client library (TypeScript, Python, .NET, Go) with the
Streamable HTTP transport, add the `LicenceKey` header to the transport, and forward the four tool definitions to the
model. [quickstart.py](quickstart.py) shows the raw protocol without any library.

## Run it locally (stdio)

For clients that prefer a local process, or to inspect the code: `@yatmo/mcp` on npm, Node.js 18 or later, two
dependencies (the official MCP SDK and zod). Same tools, same JSON answers as the hosted server; the key is read from the
`LicenceKey` environment variable and sent to the Yatmo API only.

```json
{
  "mcpServers": {
    "yatmo": {
      "command": "npx",
      "args": ["-y", "@yatmo/mcp"],
      "env": { "LicenceKey": "YOUR_YATMO_KEY" }
    }
  }
}
```

With Docker instead of Node.js: the same server as the image [`yatmohq/mcp`](https://hub.docker.com/r/yatmohq/mcp) on
Docker Hub (linux/amd64 and linux/arm64, built from the [Dockerfile](Dockerfile) of this repository).

```json
{
  "mcpServers": {
    "yatmo": {
      "command": "docker",
      "args": ["run", "-i", "--rm", "-e", "LicenceKey", "yatmohq/mcp"],
      "env": { "LicenceKey": "YOUR_YATMO_KEY" }
    }
  }
}
```

From a clone: `npm install`, then `LicenceKey=YOUR_YATMO_KEY node src/index.js`. Tests: `npm test` (mapping checked on a
real API answer). Listing the tools works without a key; a tool call without one returns a 401 envelope.

## Try it from the command line

```bash
export YATMO_KEY=your_backend_key
python3 quickstart.py          # initialize, list the tools, call yatmo_get_location_summary on a Brussels address
sh quickstart.sh               # the same three calls with curl
```

## Prompts that work well

- "What is the neighbourhood like around 50.8467, 4.3525 in Belgium? Answer in French."
- "Nearest primary school and supermarket to this listing, with travel times on foot."
- "Is this address well served by public transport? Nearest train station and motorway access?"
- "List the points of interest within 800 m of the property, schools and supermarkets only."

The assistant answers from the `text` and `facts` of the tools; distances come with the mode they were measured in.

## More

- [Quick start](https://documentation.yatmo.com/mcp/quick-start), [authentication and error codes](https://documentation.yatmo.com/mcp/auth), [FAQ](https://documentation.yatmo.com/mcp/faq)
- The same data for websites: [plugins](https://documentation.yatmo.com/plugins), [WordPress](https://wordpress.org/plugins/yatmo-map/), [Odoo](https://apps.odoo.com/apps/modules/20.0/yatmo_map), [mobile SDKs](https://github.com/Yatmo), [examples](https://github.com/Yatmo/yatmo-examples)

MIT licence for the files of this repository. Yatmo is a paid service for real estate portals, agency networks and developers.

## Directories

The server is published in the [official MCP registry](https://registry.modelcontextprotocol.io) as `com.yatmo/yatmo` (`server.json` in this repository), on Docker Hub as [`yatmohq/mcp`](https://hub.docker.com/r/yatmohq/mcp), and submitted to the Docker MCP Catalog, Smithery and mcp.so. In clients that read the registry, search for "yatmo" or "real estate".
