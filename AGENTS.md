# Agent Instructions

This repository is public by design. Anyone can read every file, commit message and pull request in it.

Never commit a secret: a password, token, API key, private key or anything else that grants access the public must not have. Terraform state and `*.tfvars` files hold such values, so they stay out of Git: state lives in the remote backend, and `.gitignore` excludes both.
