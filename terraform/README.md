# Terraform Infrastructure

This directory contains the Terraform configuration used to provision and manage the Azure infrastructure for PayNaija Support Desk.

The infrastructure is managed as code using the AzureRM provider. Terraform provisions the networking, container registry, application containers, PostgreSQL database, Application Gateway, Key Vault and monitoring resources.

## Directory Structure

```text
terraform/
├── bootstrap/
│   ├── main.tf
│   ├── variables.tf
│   └── outputs.tf
├── modules/
│   ├── application-gateway/
│   ├── container-instances/
│   ├── container-registry/
│   ├── database/
│   ├── key-vault/
│   ├── monitoring/
│   └── network/
├── backend.tf
├── main.tf
├── outputs.tf
├── providers.tf
├── variables.tf
└── README.md
```

## Terraform Configurations

There are two separate Terraform configurations.

### 1. Bootstrap

The `bootstrap/` directory provisions the shared resources required by the main Terraform configuration and GitHub Actions.

It creates:

- Azure resource group for Terraform state.
- Azure Storage Account.
- Private Blob Storage container.
- Storage Blob Data Contributor permissions for the Terraform user and GitHub Actions service principal.
- Azure permissions required by GitHub Actions to deploy the application infrastructure.

The bootstrap configuration uses local Terraform state.

### 2. Application Infrastructure

The root Terraform configuration provisions the PayNaija Support Desk environment.

| Module                | Responsibility                                                |
| --------------------- | ------------------------------------------------------------- |
| `network`             | Virtual network, subnets, NSGs, NAT Gateway and private DNS   |
| `container_registry`  | Azure Container Registry, image-pull identity and credentials |
| `database`            | Azure Database for PostgreSQL Flexible Server                 |
| `frontend_aci`        | Frontend Azure Container Instance                             |
| `backend_aci`         | Backend Azure Container Instance                              |
| `application_gateway` | Public application entry point, routing and HTTPS             |
| `key_vault`           | TLS certificate and secret management                         |
| `monitoring`          | Log Analytics, diagnostic settings, alerts and action group   |

The main infrastructure is deployed into the `rg-paynaija-support-dev` resource group in East US.

## Prerequisites

Install and configure:

- Terraform CLI 1.5.0 or later.
- Azure CLI.
- An Azure subscription with the required permissions.
- Git.
- Docker, for building and testing application images.
- Access to the GitHub repository and its configured Actions secrets.

Authenticate with Azure:

```bash
az login
az account set --subscription "<SUBSCRIPTION_ID>"
az account show
```

Use the subscription ID associated with the target Azure environment.

## Terraform State

The application infrastructure uses an Azure Blob Storage backend.

| Setting         | Value                      |
| --------------- | -------------------------- |
| Resource group  | `rg-paynaija-tfstate`      |
| Storage account | `stpaynaijastate`          |
| Container       | `tfstate`                  |
| State key       | `paynaija-support.tfstate` |
| Authentication  | Microsoft Entra ID         |

The backend uses `use_azuread_auth = true`. The authenticated identity therefore requires the appropriate Blob Storage data-plane permissions.

The bootstrap configuration maintains its own local state. Do not delete its state files or the remote state storage resources while the application infrastructure depends on them.

## Initial Bootstrap

Bootstrap is a separate configuration and should only be initialized and applied when setting up or maintaining the shared Terraform state infrastructure and permissions.

From the repository root:

```bash
terraform -chdir=terraform/bootstrap init

terraform -chdir=terraform/bootstrap validate
```

Supply the following variables securely:

- `subscription_id`
- `principal_object_id`
- `github_actions_principal_object_id`

Create a local `terraform.tfvars` file with the required values, or supply the variables through environment variables. Keep this file out of version control.

Review the plan before applying:

```bash
terraform -chdir=terraform/bootstrap plan
```

Apply only after confirming the proposed changes:

```bash
terraform -chdir=terraform/bootstrap apply
```

The bootstrap configuration uses local state. Protect that state file and its backup.

## Main Infrastructure Deployment

From the repository root, provide the required Terraform variables through a secure local variable file or environment variables.

Required variables:

| Variable                  | Description                                |
| ------------------------- | ------------------------------------------ |
| `subscription_id`         | Azure subscription ID                      |
| `postgres_admin_password` | PostgreSQL administrator password          |
| `alert_email`             | Azure Monitor alert notification recipient |

Optional variables include:

| Variable       | Default                 | Description                |
| -------------- | ----------------------- | -------------------------- |
| `location`     | `East US`               | Azure deployment region    |
| `project_name` | `paynaija-support-desk` | Project naming             |
| `environment`  | `dev`                   | Deployment environment     |
| `image_tag`    | `dev`                   | Container image tag        |
| `common_tags`  | Project defaults        | Shared Azure resource tags |

Do not commit variable files containing credentials, passwords or other sensitive values.

Initialize Terraform:

```bash
terraform -chdir=terraform init
```

Format and validate:

```bash
terraform -chdir=terraform fmt -recursive
terraform -chdir=terraform validate
```

Review the proposed infrastructure changes:

```bash
terraform -chdir=terraform plan -out=paynaija.tfplan
```

Inspect the plan before applying:

```bash
terraform -chdir=terraform show paynaija.tfplan
```

Apply the reviewed plan:

```bash
terraform -chdir=terraform apply paynaija.tfplan
```

Remove the local plan file after use:

```bash
rm -f terraform/paynaija.tfplan
```

## Container Image Versioning

The `image_tag` variable controls the frontend and backend container image versions deployed by Terraform.

The default value is `dev`.

The GitHub Actions deployment workflow builds and pushes images to Azure Container Registry using the commit SHA as the image tag when application code changes.

For infrastructure-only changes, the workflow reuses the currently deployed image tags.

This keeps application releases traceable to their source-code commits.

## Terraform Outputs

The root configuration exposes useful deployment information, including:

- Resource group name.
- Virtual network and subnet IDs.
- NAT Gateway public IP.
- Azure Container Registry details.
- Frontend and backend ACI private IP addresses.
- PostgreSQL server FQDN and database name.
- Application Gateway ID and public IP.

View the available outputs:

```bash
terraform -chdir=terraform output
```

Sensitive outputs, including ACR pull credentials, are marked sensitive by Terraform. Do not expose their values in logs, screenshots or public documentation.

## CI/CD Integration

GitHub Actions automates application and infrastructure deployment.

The workflow:

1. Authenticates to Azure using OpenID Connect (OIDC).
2. Detects application or infrastructure changes.
3. Builds and pushes container images when application code changes.
4. Initializes and validates Terraform.
5. Creates and reviews a Terraform plan.
6. Applies approved infrastructure changes.
7. Checks application and API health after deployment.

Azure permissions for the GitHub Actions identity are managed through the bootstrap Terraform configuration.

## Security and Operational Notes

- Never commit `.tfvars`, `.tfstate`, `.tfplan` or credential files.
- Keep the Terraform state Storage Account private.
- Do not expose PostgreSQL administrator credentials or ACR pull tokens.
- The backend container and PostgreSQL database use private networking.
- Application Gateway provides the public application entry point.
- NAT Gateway provides outbound connectivity for the private ACI subnets.
- Review every Terraform plan before applying changes.
- Avoid making infrastructure changes manually in the Azure Portal when those resources are managed by Terraform.
- Do not delete the remote state Storage Account or bootstrap state while the main infrastructure depends on them.

## Related Documentation

- [Project Overview](../README.md)
- [Architecture Documentation](../docs/architecture/architecture.md)
- [Architecture Diagram](../docs/diagrams/paynaija-architecture.jpg)
- [Deployment Workflow](../.github/workflows/deploy.yml)
