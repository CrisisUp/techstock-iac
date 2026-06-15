# Projeto de Entrega: Integração Multi-Cloud Azure + AWS via VPN Site-to-Site

## 📌 Visão Geral

Este projeto tem como objetivo estabelecer uma arquitetura de nuvem híbrida (Multi-Cloud) interconectando a **Amazon Web Services (AWS)** e a **Microsoft Azure**. A solução foca na segurança e privacidade, utilizando um túnel **VPN Site-to-Site** para permitir que recursos em ambas as nuvens se comuniquem exclusivamente através de endereços IP privados.

O projeto faz parte de uma entrega técnica que simula um cenário real de infraestrutura corporativa, garantindo alta disponibilidade, isolamento de rede e conectividade segura.

---

## 🏗️ Arquitetura do Sistema

A arquitetura é composta por duas VPCs/VNets distintas conectadas via IPSec VPN.

### Componentes AWS (Região: us-east-1)

* **VPC:** `vpc-techstock-cristiano` (10.0.0.0/16)
* **Sub-rede Pública:** `subnet-pub-cristiano` (10.0.0.0/24) - Hospeda o NAT Gateway.
* **Sub-rede Privada (Backend):** `subnet-priv-backend-cristiano` (10.0.1.0/24) - Hospeda a instância EC2.
* **Sub-rede Privada (DB):** `subnet-priv-db-cristiano` (10.0.2.0/24) - Hospeda o RDS PostgreSQL.
* **Frontend:** Bucket S3 `techstock-frontend-cristiano` configurado para Static Website Hosting.
* **Conectividade:** Internet Gateway para saída e NAT Gateway para tráfego privado.

### Componentes Azure (A implementar)

* **VNet:** (Planejado: 192.168.0.0/16)
* **Subnet Privada:** Para Máquina Virtual Azure.
* **Gateway Subnet:** Para o Virtual Network Gateway (VPN).

---

## 🛠️ Tecnologias Utilizadas

* **Terraform:** Infraestrutura como Código (IaC).
* **AWS:** Provedor Cloud 1.
* **Azure:** Provedor Cloud 2 (Planejado).
* **VPN Site-to-Site:** Protocolo IPSec.
* **PostgreSQL (RDS):** Banco de Dados.
* **S3:** Hospedagem de site estático.

---

## 📋 Tabela de Endereçamento (AWS)

| Recurso | Nome | CIDR / IP Privado |
| :--- | :--- | :--- |
| VPC | vpc-techstock-cristiano | 10.0.0.0/16 |
| Subnet Pública | subnet-pub-cristiano | 10.0.0.0/24 |
| Subnet Privada (App) | subnet-priv-backend-cristiano | 10.0.1.0/24 |
| Subnet Privada (Data) | subnet-priv-db-cristiano | 10.0.2.0/24 |
| EC2 Backend | ec2-backend-techstock-cristiano | Dinâmico (Subnet Privada) |
| RDS Endpoint | rds-postgres-techstock-cristiano | Endpoint DNS Interno |

---

## 🚀 Como Executar

1. Clone este repositório.
2. Certifique-se de ter as credenciais AWS configuradas.
3. Inicialize o Terraform:

   ```bash
   terraform init
   ```

4. Verifique o plano:

   ```bash
   terraform plan
   ```

5. Aplique as mudanças:

   ```bash
   terraform apply
   ```

---

## 📊 Checklist de Requisitos

### 1. Provisionamento de Máquinas Virtuais

* [x] Criar instância EC2 na AWS (`ec2-backend-techstock-cristiano`).
* [x] Configurar EC2 em sub-rede privada.
* [ ] Criar VM na Azure.
* [ ] Configurar VM Azure em sub-rede privada.

### 2. Estabelecimento da VPN Site-to-Site

* [ ] Configurar Customer Gateway (AWS).
* [ ] Configurar Virtual Private Gateway (AWS).
* [ ] Configurar Virtual Network Gateway (Azure).
* [ ] Estabelecer Túnel IPSec (Status: Ativo e Estável).

### 3. Configuração de Rede

* [x] Criar Tabelas de Rotas na AWS (Pública e Privada).
* [x] Criar Grupos de Segurança na AWS.
* [ ] Configurar Tabelas de Rotas na Azure.
* [ ] Configurar Network Security Groups (NSG) na Azure.
* [ ] Garantir comunicação via IP Privado entre Clouds.

### 4. Testes e Validação

* [ ] Teste de `ping` via IP privado (AWS <-> Azure).
* [ ] Teste de conexão `ssh` via IP privado.
* [ ] Captura de evidências (prints).

### 5. Documentação e Apresentação

* [x] README detalhado e profissional.
* [ ] Diagrama de Arquitetura (Incial + Final).
* [ ] Análise de Custos (Inicial vs Final).
* [ ] Apresentação em Slides/Vídeo.

---

## 👨‍💻 Autor

**Cristiano**
*Engenheiro de Infraestrutura / Cloud Specialist*
