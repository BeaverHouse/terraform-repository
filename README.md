<p align="center">
  <a href="https://github.com/BeaverHouse/terraform-repository">
    <img src="logo.png" alt="Logo" width="100" height="100"> 
    <!-- Logo from -->
  </a>

  <p align="center">
    Personal Terraform resources and operational notes.
  </p>

  <p align="center">
    <a href="https://www.terraform.io/">
      <img src="https://img.shields.io/badge/Terraform-A067DA.svg?style=flat&logo=terraform&logoColor=white" alt="Terraform">
    </a>
    <a href="./LICENSE">
      <img src="https://img.shields.io/github/license/BeaverHouse/terraform-repository" alt="License">
    </a>
  </p>
</p>

<!-- Content -->

<br>

## Description

Personal [Terraform](https://www.terraform.io/) resources and operational notes.

The repository contains reusable notes and personal infrastructure resources.

## Public by Design

This repository is public on purpose. It is the real Terraform code of the infrastructure I run, published to show my infrastructure work as it is. Nothing in it is a secret, and [AGENTS.md](./AGENTS.md) holds the rule that keeps it so.

<br>

## Documentation

- [Terraform Notes](./docs/terraform-notes.md) — conventions, common pitfalls,
  tooling, and state recovery.
- [Recommended AKS Terraform Modules](./docs/aks-terraform-modules.md) — current
  Azure Verified Module choices for AKS-related infrastructure.
- [AKS Operational Notes](./docs/aks-operational-notes.md) — node pools,
  autoscaling, networking, upgrades, traffic management, and storage.
- [Route 53 DNS Management](./aws-domain/README.md) — personal Route 53 and IAM
  resources used by ExternalDNS and cert-manager.

## Contributing

See the [CONTRIBUTING.md](./CONTRIBUTING.md).

## Attribution

Logo icon is downloaded from [Icons-For-Free.com](https://icons-for-free.com/Terraform-1329545833434920628/).
