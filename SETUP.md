# Setup

After this repo is pushed, go to **Settings → Secrets and variables → Actions** in this repo.

## Repository secrets (sensitive — tab "Secrets")
Add these by clicking "New repository secret":

| Name | Value |
|---|---|
| `OCI_USER_OCID` | `ocid1.user.oc1..aaaaaaaaunjbeuj5wdbyc4zh2xdfckret2a7dnkk534nrmlstjubc7cmgpna` |
| `OCI_FINGERPRINT` | `bf:3e:17:6a:4b:e6:f9:c2:6f:ff:1b:9c:ec:03:fb:b2` |
| `OCI_TENANCY_OCID` | `ocid1.tenancy.oc1..aaaaaaaavkqu2robkzzgaec2atdky475hdydegdjmevrwdtykefwqjm23riq` |
| `OCI_REGION` | `ap-mumbai-1` |
| `OCI_PRIVATE_KEY` | Open `C:\Users\Dell\.oci\oci_api_key.pem` in Notepad, copy the **entire contents** (including the `-----BEGIN PRIVATE KEY-----` / `-----END PRIVATE KEY-----` lines), paste as the secret value |
| `SSH_PUBLIC_KEY` | Open `<scratchpad>\oci-setup\qa-node-key.pub` in Notepad, copy the entire line, paste as the secret value |

## Repository variables (non-sensitive — tab "Variables")
Add these by clicking "New repository variable":

| Name | Value |
|---|---|
| `OCI_AD` | `NuXH:AP-MUMBAI-1-AD-1` |
| `OCI_IMAGE_ID` | `ocid1.image.oc1.ap-mumbai-1.aaaaaaaa4sogqgbnshyvaejsymmzrq424rjlxzp2rdmmi3dftvd4tiqvoifq` |
| `OCI_SUBNET_ID` | `ocid1.subnet.oc1.ap-mumbai-1.aaaaaaaau7qwpckxu6wcedzpwxrf7imntlkcitkmuy4hm3r4vvj4zoyykoaq` |

## Enable and test
1. Go to the **Actions** tab → enable workflows if prompted.
2. Click into "OCI capacity sniper" → **Run workflow** (workflow_dispatch) to test it manually once.
3. Check the run logs, and check `STATUS.md` in the repo root after it finishes — it's updated and committed by the workflow itself.
4. If it looks right, leave it — it runs automatically every 15 minutes via cron until both nodes are live, then it reports done in `STATUS.md` (disable the workflow manually at that point, it does not self-disable).
