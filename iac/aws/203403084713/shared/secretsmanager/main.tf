resource "random_id" "github_lfs_api_key" {
  for_each    = toset(var.GITHUB_LFS_CURATORS)
  byte_length = 32
}

resource "aws_secretsmanager_secret" "user-github-lfs-api-keys" {
  name        = "user-github-lfs-api-keys"
  description = "Curator API keys for GitHub LFS Lambda upload authentication"
}

resource "aws_secretsmanager_secret_version" "github-lfs-api-keys" {
  secret_id = aws_secretsmanager_secret.user-github-lfs-api-keys.id
  secret_string = jsonencode({
    for curator in var.GITHUB_LFS_CURATORS :
    curator => random_id.github_lfs_api_key[curator].hex
  })
}

ephemeral "random_password" "keycloak_db_pw" {
  length           = 16
  override_special = "!#$%^&*()-_=+[]{}<>:?"
}

resource "aws_secretsmanager_secret" "keycloak_db_pw" {
  name        = "user-keycloak-db-blue-pw"
  description = "RDS master password for keycloak-db-blue"
}

resource "aws_secretsmanager_secret_version" "keycloak_db_pw" {
  secret_id                = aws_secretsmanager_secret.keycloak_db_pw.id
  secret_string_wo         = ephemeral.random_password.keycloak_db_pw.result
  secret_string_wo_version = var.KEYCLOAK_DB_PASSWORD_VERSION
}

# user-k8s-aws-creds-manager was retired on 2026-12-22 (security incident) and
# scheduled for deletion outside Terraform (30-day recovery window, until
# 2027-01-21). These blocks drop it from state without Terraform touching the
# secret, so the pending deletion (and any IR restore) is left alone.
# Safe to delete these removed blocks once an apply has run.
removed {
  from = aws_secretsmanager_secret_version.k8s_aws_creds_manager

  lifecycle {
    destroy = false
  }
}

removed {
  from = aws_secretsmanager_secret.k8s_aws_creds_manager

  lifecycle {
    destroy = false
  }
}