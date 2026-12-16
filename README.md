# PayNaija Support Desk

PayNaija Support Desk is a three-tier support ticket application built and deployed on Microsoft Azure. It allows users to create, view, update, and delete support tickets.

The project demonstrates how to deploy a containerized application using Terraform, private networking, Azure Application Gateway, PostgreSQL, and GitHub Actions.

**Live application:** https://support.taiwoipadeola.space

## Architecture

![PayNaija Support Desk architecture](docs/diagrams/paynaija-architecture.jpg)

The application uses three separate tiers:

- **Frontend:** React and Vite, built into a static application and served by Nginx in Azure Container Instances.
- **Backend:** Node.js and Express REST API, deployed in a separate Azure Container Instance.
- **Database:** Azure Database for PostgreSQL Flexible Server, accessed privately by the backend.

Azure Application Gateway provides the public entry point and routes requests to the appropriate application tier.

The frontend does not connect directly to PostgreSQL.

For the detailed infrastructure design, see [Architecture Documentation](docs/architecture/architecture.md).

## Technology Stack

| Area                   | Technology                                 |
| ---------------------- | ------------------------------------------ |
| Frontend               | React, Vite, Nginx                         |
| Backend                | Node.js, Express                           |
| Database               | PostgreSQL                                 |
| Containers             | Docker, Azure Container Instances          |
| Container registry     | Azure Container Registry                   |
| Cloud platform         | Microsoft Azure                            |
| Infrastructure as Code | Terraform                                  |
| Networking             | Azure VNet, NSGs, NAT Gateway, Private DNS |
| Public entry point     | Azure Application Gateway Standard v2      |
| TLS                    | Azure Key Vault                            |
| CI/CD                  | GitHub Actions                             |
| Authentication         | GitHub OIDC                                |
| Monitoring             | Azure Monitor, Log Analytics               |
| DNS                    | Namecheap                                  |

## Azure Infrastructure

The application is deployed in the East US Azure region.

The main infrastructure includes:

- Azure Virtual Network with separate subnets for Application Gateway, frontend, backend, and PostgreSQL.
- Azure Container Instances running the frontend and backend.
- Azure Container Registry storing versioned application images.
- Azure Database for PostgreSQL Flexible Server.
- Azure Application Gateway providing HTTPS access and path-based routing.
- Azure Key Vault storing the TLS certificate.
- NAT Gateway providing outbound connectivity for the private container subnets.
- Azure Monitor and Log Analytics for diagnostics and alerting.
- Azure Storage for Terraform remote state.

### Request flow

1. A user visits `https://support.taiwoipadeola.space`.
2. Application Gateway receives the HTTPS request.
3. Requests to `/` are forwarded to the frontend.
4. Requests to `/api/*` are forwarded to the backend.
5. The backend communicates with PostgreSQL through the private network.
6. The response returns through Application Gateway to the user.

The frontend and backend containers do not have public IP addresses.

## Security

Security was considered across the application, network, infrastructure, and deployment pipeline.

- Frontend and backend containers run in private subnets.
- Network Security Groups restrict communication between application tiers.
- PostgreSQL is accessed through private networking.
- The frontend cannot connect directly to the database.
- Application Gateway provides the public HTTPS endpoint.
- TLS certificate material is stored in Azure Key Vault.
- Key Vault uses a default-deny network policy and permits access through the Application Gateway subnet.
- GitHub Actions uses OIDC authentication to access Azure.
- Sensitive deployment values are supplied through GitHub repository secrets and protected Terraform variables.
- Terraform state is stored remotely in Azure Storage with Azure AD authentication.
- Azure role assignments are scoped to the resources required by the deployment workflow.

## CI/CD Pipeline

GitHub Actions automates application builds and infrastructure deployment.

The workflow uses the Git commit SHA as the container image tag so that each deployment can be associated with a specific source revision.

The deployment process follows these steps:

1. A change is pushed to the `main` branch.
2. GitHub Actions checks which application files have changed.
3. Updated frontend and backend images are built and pushed to Azure Container Registry when necessary.
4. Terraform is initialized and validated.
5. The workflow selects the appropriate image tags.
6. Terraform generates a deployment plan.
7. A plan validation step checks for unexpected infrastructure changes.
8. Terraform applies infrastructure changes after plan validation succeeds.
9. Health checks verify the frontend, backend API, and database connection.

For infrastructure-only changes, the workflow reuses the currently deployed image tags instead of rebuilding unchanged application images.

GitHub OIDC is used for Azure authentication, avoiding the need for a long-lived Azure client secret in the repository.

## Monitoring and Logging

Azure Monitor and Log Analytics are used to collect infrastructure diagnostics and monitor the deployment.

Diagnostic settings are configured for the frontend and backend containers, Application Gateway, and PostgreSQL.

Configured alerts include:

- Application Gateway unhealthy backend hosts.
- PostgreSQL CPU utilization.
- PostgreSQL storage utilization.

An Azure Monitor action group sends alert notifications to the configured email address.

The backend health endpoint also checks the database connection:

`GET /api/health`

A successful response confirms that the API can communicate with PostgreSQL.

## Deployment Challenges and Lessons Learned

Building and deploying this project involved solving several infrastructure and operational problems.

### Azure Container Instance private IP changes

Container group replacements caused private IP addresses to change. Application Gateway sometimes retained the previous backend addresses, resulting in unhealthy backend targets.

Terraform was used to reconcile the Application Gateway backend pool with the current container group IP addresses. Backend health checks confirmed that the services had recovered.

### Keeping deployments under Terraform control

An earlier deployment approach restarted containers directly through Azure CLI. This bypassed Terraform and created a difference between the deployed environment and the infrastructure configuration.

The workflow was updated so that Terraform manages container image versions and container group deployments.

### Azure permissions and RBAC

Some Azure CLI role assignment operations returned `MissingSubscription` errors despite an active subscription.

The required role assignments were instead managed through the Terraform bootstrap configuration. This provided a repeatable way to manage deployment permissions.

### Key Vault network restrictions

After Key Vault network access was restricted, requests from the local development machine were denied.

This was expected under the default-deny policy. Access was configured for the Application Gateway subnet, and the GitHub Actions identity was granted the required Key Vault permissions through Terraform.

### Application Gateway health alerts

Application Gateway unhealthy backend alerts occurred during container replacement and backend IP changes.

After Terraform reconciled the backend pool, the health probes returned HTTP 200 and the alert condition resolved.

These issues reinforced the importance of infrastructure state management, least-privilege access, private networking, and health checks during deployment.

## Running Locally

### Requirements

- Docker
- Docker Compose

Clone the repository:

```bash
git clone https://github.com/highpee1991/paynaija-support.git
cd paynaija-support
```

Start the application:

```bash
docker compose up --build
```

Local endpoints:

| Service        | Address                          |
| -------------- | -------------------------------- |
| Frontend       | http://localhost:8080            |
| Backend API    | http://localhost:3000            |
| Backend health | http://localhost:3000/api/health |
| PostgreSQL     | localhost:5432                   |

The backend creates the `tickets` table automatically when it starts.

## Environment Variables

See `.env.example` for the complete list of configuration variables.

| Variable       | Used by  | Purpose                      |
| -------------- | -------- | ---------------------------- |
| `PORT`         | Backend  | API listening port           |
| `DATABASE_URL` | Backend  | PostgreSQL connection string |
| `PGHOST`       | Backend  | Database hostname            |
| `PGPORT`       | Backend  | Database port                |
| `PGUSER`       | Backend  | Database username            |
| `PGPASSWORD`   | Backend  | Database password            |
| `PGDATABASE`   | Backend  | Database name                |
| `PGSSLMODE`    | Backend  | PostgreSQL SSL configuration |
| `API_BASE_URL` | Frontend | Runtime API base URL         |

The frontend uses runtime configuration generated through `/config.js`. This allows the same frontend image to run in different environments without rebuilding it for each API endpoint.

In the Azure deployment, the frontend uses a relative API path so requests pass through Application Gateway.

## API Reference

| Method | Endpoint           | Description                          |
| ------ | ------------------ | ------------------------------------ |
| GET    | `/api/health`      | Checks API and database connectivity |
| GET    | `/api/tickets`     | Lists all tickets                    |
| GET    | `/api/tickets/:id` | Retrieves one ticket                 |
| POST   | `/api/tickets`     | Creates a ticket                     |
| PUT    | `/api/tickets/:id` | Updates a ticket                     |
| DELETE | `/api/tickets/:id` | Deletes a ticket                     |

Valid ticket status values:

- `open`
- `in_progress`
- `closed`

## Repository Structure

```text
paynaija-support-desk/
│
├── .github/
│   └── workflows/
│       ├── deploy.yml
│       ├── terraform-access-test.yml
│       └── terraform-plan.yml
│
├── backend/
│   ├── routes/
│   │   └── tickets.js
│   ├── .dockerignore
│   ├── Dockerfile
│   ├── db.js
│   ├── index.js
│   ├── NOTES.md
│   ├── package.json
│   └── package-lock.json
│
├── docs/
│   ├── architecture/
│   │   └── architecture.md
│   └── diagrams/
│       └── paynaija-architecture.jpg
│
├── frontend/
│   ├── public/
│   │   └── config.js
│   ├── src/
│   │   ├── api.js
│   │   ├── App.jsx
│   │   ├── index.css
│   │   └── main.jsx
│   ├── .dockerignore
│   ├── Dockerfile
│   ├── docker-entrypoint.sh
│   ├── index.html
│   ├── nginx.conf
│   ├── package.json
│   ├── package-lock.json
│   └── vite.config.js
│
├── terraform/
│   ├── bootstrap/
│   │   ├── main.tf
│   │   ├── outputs.tf
│   │   └── variables.tf
│   │
│   ├── modules/
│   │   ├── application-gateway/
│   │   ├── container-instances/
│   │   ├── container-registry/
│   │   ├── database/
│   │   ├── key-vault/
│   │   ├── monitoring/
│   │   └── network/
│   │
│   ├── backend.tf
│   ├── main.tf
│   ├── outputs.tf
│   ├── providers.tf
│   ├── variables.tf
│   └── README.md
│
├── .env.example
├── .gitignore
├── deployment.json
├── docker-compose.yml
└── README.md
```

## Project Status

The application is deployed on Azure and accessible through its custom HTTPS domain.

The infrastructure is managed with Terraform, and GitHub Actions handles application builds and deployment.

Certificate renewal automation is not currently included in the deployment workflow.

## Author

Built as a Cloud and DevOps engineering capstone project.
