# PayNaija Support Desk Architecture

## Project Purpose

PayNaija Support Desk is a three-tier application
consisting of a frontend, backend API, and database.

The frontend communicates with the backend API.
The backend handles application logic and database
operations. The frontend does not connect directly
to PostgreSQL.

## Cloud Provider and IaC

The project will use Microsoft Azure as its cloud
provider and Terraform to provision and manage the
infrastructure.

Terraform will manage the resource group, networking,
container registry, database, container instances,
Application Gateway, and monitoring resources.

## Application Components

### Frontend

### Backend

### Database

## Container Registry

## Network Architecture

### Virtual Network

### Subnets

### Network Security

### Private DNS

## Public Entry Point

### Application Gateway

### Custom Domain

### HTTPS and TLS

## Monitoring and Logging

## CI/CD

## Security Principles

## Deployment Flow

## Deployment Region

The initial development deployment will use the East US
Azure region (`eastus`).

The region was selected based on my existing Azure
experience and the quota information available for
the subscription.

Before deployment, I will confirm service availability,
resource sizing, and estimated cost in East US.
