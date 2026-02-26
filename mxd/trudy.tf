#
#  Copyright (c) 2023 Contributors to the Eclipse Foundation
#
#  See the NOTICE file(s) distributed with this work for additional
#  information regarding copyright ownership.
#
#  This program and the accompanying materials are made available under the
#  terms of the Apache License, Version 2.0 which is available at
#  https://www.apache.org/licenses/LICENSE-2.0
#
#  Unless required by applicable law or agreed to in writing, software
#  distributed under the License is distributed on an "AS IS" BASIS, WITHOUT
#  WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied. See the
#  License for the specific language governing permissions and limitations
#  under the License.
#
#  SPDX-License-Identifier: Apache-2.0
#

# Third connector - Trudy
module "trudy-connector" {
  depends_on        = [module.azurite]
  source            = "./modules/connector"
  humanReadableName = "trudy"
  namespace         = kubernetes_namespace.mxd-ns.metadata.0.name
  participantId     = var.trudy-bpn
  database-host     = local.trudy-postgres.database-host
  database-name     = local.databases.trudy.database-name
  database-credentials = {
    user     = local.databases.trudy.database-username
    password = local.databases.trudy.database-password
  }
  dcp-config = {
    id                     = var.trudy-did
    sts_token_url          = "http://trudy-ih:7084/api/sts/token"
    sts_client_id          = var.trudy-did
    sts_clientsecret_alias = "${var.trudy-did}-sts-client-secret"
  }
  dataplane = {
    privatekey-alias = "${var.trudy-did}#signing-key-1"
    publickey-alias  = "${var.trudy-did}#signing-key-1"
  }

  azure-account-name    = var.trudy-azure-account-name
  azure-account-key     = local.trudy-azure-key-base64
  azure-account-key-sas = var.trudy-azure-key-sas
  azure-url             = module.azurite.azurite-url
  ingress-host          = var.trudy-ingress-host

  minio-config = {
    username = module.trudy-minio.minio-username
    password = module.trudy-minio.minio-password
    url      = module.trudy-minio.minio-url
  }
  useSVE = var.useSVE
}

module "trudy-identityhub" {
  depends_on = [module.trudy-connector] // depends because of the vault
  source     = "./modules/identity-hub"
  database = {
    user     = local.databases.trudy.database-username
    password = local.databases.trudy.database-password
    url      = "jdbc:postgresql://${local.trudy-postgres.database-host}/${local.databases.trudy.database-name}"
  }
  humanReadableName = "trudy-ih"
  namespace         = kubernetes_namespace.mxd-ns.metadata.0.name
  participantId     = var.trudy-did
  vault-url         = "http://trudy-vault:8200"
  url-path          = "trudy-ih"
  useSVE            = var.useSVE
}

module "trudy-minio" {
  source            = "./modules/minio"
  humanReadableName = "trudy"
  minio-username    = "trudyawsclient"
  minio-password    = "trudyawssecret"
}
