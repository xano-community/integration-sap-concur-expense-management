# SAP Concur Integration for Xano

Bring SAP Concur expense data into your Xano backend: list and fetch expense reports, pull report line entries, and look up users via the Concur Expense v3.0 API.

## Functions

| Function | Description |
| --- | --- |
| `concur_list_reports` | List expense reports with optional filters. |
| `concur_get_report` | Fetch a single expense report by ID. |
| `concur_list_report_entries` | List expense line entries, optionally per report. |
| `concur_list_users` | List Concur users with optional email filter. |
| `concur_get_user` | Fetch a single Concur user by ID. |

## Install

### Option A — Ask Claude Code

With the [Xano MCP](https://github.com/xano-labs/mcp-server) enabled in Claude Code, paste this into Claude:

> Install the integration at https://github.com/xano-community/integration-sap-concur-expense-management into my Xano workspace.

Claude will clone the repo and push the functions to your workspace.

### Option B — Use the Xano CLI

1. Install and authenticate the [Xano CLI](https://docs.xano.com/cli):
   ```sh
   npm install -g @xano/cli
   xano auth
   ```

2. Clone and push this integration:
   ```sh
   git clone https://github.com/xano-community/integration-sap-concur-expense-management.git
   cd integration-sap-concur-expense-management
   xano workspace:push . -w <your-workspace-id>
   ```

   Replace `<your-workspace-id>` with the ID from `xano workspace:list`.

## Configure Credentials

1. Register an application in the SAP Concur Developer Center to get OAuth2 credentials. 2. Complete the OAuth2 flow to obtain an access token; the token response includes a geolocation host. 3. In your Xano workspace settings, add CONCUR_BASE_URL (the geolocation host, e.g. https://us.api.concursolutions.com, or https://www.concursolutions.com) and CONCUR_ACCESS_TOKEN. Refresh the token as needed.

Environment variables used by this integration:

- `CONCUR_ACCESS_TOKEN`
- `CONCUR_BASE_URL`

See `.env.example` for a template.

## Usage

Call any function from another function, task, or API endpoint using `function.run`:

```xs
function.run "concur_list_reports" {
  input = {
    // See function signature for required parameters
  }
} as $result
```

## Function Reference

### `concur_list_reports`

Returns expense reports with name, total, currency, owner, and approval status. Supports filtering by user and approval status code, plus a result limit.

### `concur_get_report`

Retrieves one expense report by its ID, returning the full report header including total, currency, owner, and approval status.

### `concur_list_report_entries`

Returns expense entries (line items) with type, amount, currency, date, and vendor. Optionally scope to a single report ID.

### `concur_list_users`

Returns users with login, email, name, and active status. Supports filtering by primary email and a result limit.

### `concur_get_user`

Retrieves one user by ID, returning login, email, name, and active status.

## License

MIT — see [LICENSE](./LICENSE).
