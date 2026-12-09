# Setup

After this repo is pushed, go to **Settings → Secrets and variables → Actions** in this repo.

## Repository secrets (sensitive — tab "Secrets")
Add these by clicking "New repository secret". Get each value from your local
`~/.oci/config` file and `~/.oci/oci_api_key.pem` — do not write the actual
values into this file or any other committed file:

| Name | Where to get the value |
|---|---|
| `OCI_USER_OCID` | The `user=` line in `~/.oci/config` |
| `OCI_FINGERPRINT` | The `fingerprint=` line in `~/.oci/config` |
| `OCI_TENANCY_OCID` | The `tenancy=` line in `~/.oci/config` |
| `OCI_REGION` | The `region=` line in `~/.oci/config` |
| `OCI_PRIVATE_KEY` | Open `~/.oci/oci_api_key.pem` in Notepad, copy the **entire contents** (including the `-----BEGIN PRIVATE KEY-----` / `-----END PRIVATE KEY-----` lines), paste as the secret value |
| `SSH_PUBLIC_KEY` | Open your `qa-node-key.pub` file in Notepad, copy the entire line, paste as the secret value |

## Repository variables (non-sensitive — tab "Variables")
These are just resource identifiers (not credentials), safe to store as plain
variables. Add by clicking "New repository variable":

| Name | Value |
|---|---|
| `OCI_AD` | Your availability domain, e.g. `xxxx:AP-MUMBAI-1-AD-1` |
| `OCI_IMAGE_ID` | The OCID of the image you're launching from |
| `OCI_SUBNET_ID` | The OCID of the subnet to attach the instance to |

## Enable and test
1. Go to the **Actions** tab → enable workflows if prompted.
2. Click into "OCI capacity sniper" → **Run workflow** (workflow_dispatch) to test it manually once.
3. Check the run logs, and check `STATUS.md` in the repo root after it finishes — it's updated and committed by the workflow itself.
4. If it looks right, leave it — it runs automatically every 15 minutes via cron until both nodes are live, then it self-disables and reports done in `STATUS.md`.
