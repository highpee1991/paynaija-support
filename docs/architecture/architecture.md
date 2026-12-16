# PayNaija Support Desk Architecture

## Project Purpose

PayNaija Support Desk is a three-tier support ticket application deployed on Microsoft Azure.

It consists of a frontend, a backend API, and a PostgreSQL database. Users access the application through a custom domain over HTTPS.

The frontend communicates with the backend through Azure Application Gateway. The backend handles application logic and database operations. The frontend does not connect directly to PostgreSQL.

## Cloud Provider and Infrastructure as Code

The project uses Microsoft Azure as its cloud provider and Terraform to provision and manage infrastructure.

The deployment region is East US (`eastus`).

Terraform manages the main application infrastructure, including:

- Resource group and virtual network
- Subnets and network security groups
- NAT Gateway and public IP
- Azure Container Registry
- Azure Container Instances
- PostgreSQL Flexible Server and private DNS
- Application Gateway
- Key Vault
- Log Analytics and Azure Monitor resources

A separate Terraform bootstrap configuration manages the resources and permissions required for the Terraform remote state and GitHub Actions deployment.

## Application Components

### Frontend

The frontend is built with React and Vite and served through Nginx in Azure Container Instances.

It runs in a private frontend subnet and is not directly exposed to the internet.

The application uses a runtime configuration file at `/config.js` to obtain its API configuration. In the Azure deployment, API requests use the relative `/api` path so that they pass through the same Application Gateway endpoint as the frontend.

### Backend

The backend is built with Node.js and Express and runs in a separate Azure Container Instance.

It handles ticket operations and communicates with PostgreSQL over the private network.

The backend is not assigned a public IP address or public FQDN.

Its health endpoint is `/api/health`. The endpoint checks the database connection as well as the API service.

### Database

The application uses Azure Database for PostgreSQL Flexible Server.

The database is deployed in a delegated subnet and accessed through private networking and a private DNS zone.

Only the backend is permitted to connect to the database. The frontend has no direct database access.

## Container Registry

Azure Container Registry stores the frontend and backend container images.

The GitHub Actions workflow builds the images and pushes them to the registry using the current commit SHA as the image tag.

The Azure Container Instances use the tagged images during deployment.

Repository-scoped registry credentials are used for container image pulls. The registry also has a user-assigned managed identity and an ACR pull role assignment configured as part of the infrastructure.

- Frontend and backend each have separate repository-scoped, pull-only ACR tokens.
- A user-assigned managed identity with the AcrPull role is also provisioned.

## Network Architecture

### Virtual Network

The application infrastructure uses an Azure virtual network with the address space `10.0.0.0/16`.

The network separates the Application Gateway, frontend, backend, and database into dedicated subnets.

### Subnets

| Subnet              | Address range | Purpose                    |
| ------------------- | ------------- | -------------------------- |
| `snet-app-gateway`  | `10.0.1.0/24` | Application Gateway        |
| `snet-frontend-aci` | `10.0.2.0/24` | Frontend container         |
| `snet-backend-aci`  | `10.0.3.0/24` | Backend container          |
| `snet-postgresql`   | `10.0.4.0/28` | PostgreSQL Flexible Server |

The frontend and backend run in separate private subnets. PostgreSQL uses its own delegated subnet.

### Network Security

Network security groups control traffic between the application tiers.

The intended traffic flow is:

1. Internet users connect to the public Application Gateway.
2. Application Gateway forwards frontend traffic to the frontend container.
3. Application Gateway forwards `/api/*` requests to the backend container.
4. The backend connects to PostgreSQL over the private network.

The backend and database are not exposed directly to internet users.

### NAT Gateway

A NAT Gateway is attached to the frontend and backend subnets to provide controlled outbound internet connectivity.

It handles outbound traffic from those subnets. It does not provide inbound access to the application.

The Application Gateway public IP handles inbound user traffic.

### Private DNS

A private DNS zone supports name resolution for the PostgreSQL Flexible Server over the virtual network.

This allows the backend to connect to the database using its hostname without exposing the database through a public endpoint.

## Public Entry Point

### Application Gateway

Azure Application Gateway Standard v2 provides the public entry point for the application.

It uses path-based routing:

- `/` routes to the frontend container on port 80.
- `/api/*` routes to the backend container on port 3000.

Backend health probes check the frontend and backend services.

Application Gateway uses the private IP addresses of the container groups as backend targets. Terraform manages these backend pool addresses using the container group outputs.

### Custom Domain

The application is available at:

`https://support.taiwoipadeola.space`

DNS is managed through Namecheap and points the custom domain to the Application Gateway public IP.

### HTTPS and TLS

HTTPS is configured on Application Gateway using a TLS certificate stored in Azure Key Vault.

Application Gateway uses a managed identity to access the certificate.

HTTP traffic is redirected to HTTPS.

Key Vault network access uses a default-deny configuration. The Application Gateway subnet is allowed through the configured virtual network rule and Key Vault service endpoint.

Certificate renewal automation is not currently documented as deployed functionality.

## Monitoring and Logging

Azure Monitor and Log Analytics provide monitoring and diagnostic logging.

Diagnostic settings send logs from the frontend container, backend container, Application Gateway, and PostgreSQL resources to the Log Analytics workspace.

Configured metric alerts include:

- Application Gateway unhealthy backend hosts
- PostgreSQL CPU utilization
- PostgreSQL storage utilization

An Azure Monitor action group sends alert notifications to the configured email address.

## CI/CD

GitHub Actions manages the application build and infrastructure deployment workflow.

The workflow uses GitHub OIDC to authenticate to Azure without storing a long-lived Azure client secret in the repository.

The deployment process is:

1. Check out the repository.
2. Detect whether frontend or backend application files changed.
3. Build and push updated container images when application code changes.
4. Initialize and validate Terraform.
5. Select the image tag for the deployment.
6. Generate and inspect a Terraform plan.
7. Applies infrastructure changes after Terraform plan validation succeeds.
8. Run application health checks.

Container images are tagged with the Git commit SHA. Terraform uses that tag when managing the Azure Container Instances.

Infrastructure-only changes reuse the currently deployed image tags rather than rebuilding application images unnecessarily.

The workflow also checks planned Terraform changes against an allowlist to prevent unexpected infrastructure changes from being applied automatically.

## Security Principles

The deployment follows these security practices:

- Frontend and backend containers run in private subnets.
- The backend is not directly exposed to the internet.
- PostgreSQL is accessed through private networking.
- Network security groups restrict traffic between tiers.
- Application Gateway provides the public HTTPS entry point.
- TLS certificate material is stored in Azure Key Vault.
- Key Vault network access follows a default-deny policy.
- GitHub Actions authenticates to Azure through OIDC.
- Azure role assignments are scoped to the resources required by the deployment workflow.
- PostgreSQL credentials and other sensitive values are supplied through protected configuration and GitHub secrets.
- Terraform state is stored remotely in Azure Storage and accessed using Azure AD authentication.

## Deployment Flow

A developer pushes a change to the main branch.

GitHub Actions builds and pushes updated container images when application files have changed. It then runs Terraform to reconcile the Azure infrastructure with the repository configuration.

Terraform manages the container image versions, container groups, and Application Gateway backend targets.

After deployment, the workflow checks application health. The backend health check also verifies database connectivity.

Users access the application through the custom domain and Application Gateway. Application Gateway routes requests to the appropriate private application tier.

## Deployment Region

The application infrastructure is deployed in the East US Azure region (`eastus`).
