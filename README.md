# NovaPay · Como adotei o Terraform sem recriar o servidor

O primeiro `terraform plan` propôs criar três recursos. **Os três já existiam.** Interrompi a execução, importei a infraestrutura e só então corrigi duas exposições de segurança na AWS.

**3 recursos importados** · **0 recriações** · **2 portas fechadas para a internet** · **HTTP 403 no teste anônimo**

[Arquitetura](architecture.png) · [Planos e resultados](#planos-e-resultados) · [Código](#código) · [Evidências](#evidências)

[![Arquitetura do laboratório NovaPay. O Terraform administra o legado e o bloqueio de acesso público do S3. O CloudFormation mantém a aplicação e o bucket.](architecture.png)](architecture.png)

## O desafio

A NovaPay é uma fintech fictícia que usei como laboratório na minha conta AWS. No cenário, um servidor EC2 processa repasses noturnos a lojistas. A instância, o grupo de segurança e um volume EBS de 30 GB tinham sido criados pelo console. Eu precisava passar a gerenciá-los por código e manter a mesma instância em execução.

Na [auditoria anterior](https://github.com/Clauberthoz/novapay-cloud-devops-portfolio), encontrei quatro recursos fora do CloudFormation. O disco de inicialização de 8 GB aparece dentro da configuração da EC2. Por isso, foram necessários **três blocos de importação** para o legado. O disco de 30 GB permaneceu no ambiente.

## Planos e resultados

| Etapa | O que o plano mostrou | Minha decisão |
| --- | --- | --- |
| [Primeira tentativa](01-plan-3-to-add.png) | `3 to add, 0 to change, 0 to destroy` | Descartei o plano. Uma falha na criação do grupo de segurança ainda poderia deixar um segundo disco de 30 GB gerando cobrança. |
| [Adoção do legado](02-imports.png) | Três importações. O plano seguinte retornou [`No changes`](03-no-changes.png). | Confirmei que a configuração correspondia ao ambiente antes de alterar as regras de segurança. |
| [Correção de segurança](04-fix-plan.png) | `1 to import, 0 to add, 2 to change, 0 to destroy` | Revisei o bloqueio de acesso público do S3 e as regras de entrada do grupo de segurança. A instância ficou fora da mudança. |
| [Identificação dos recursos](06b-pr.png) | `0 to add, 3 to change, 0 to destroy` | Atualizei a tag `managed-by` para `terraform` nos três recursos importados. O plano final voltou a indicar `No changes`. |

### O que mudou na AWS

- **Rede.** No grupo de segurança, usei `ingress = []` para remover explicitamente as regras que expunham as portas 22 e 8081 à internet. Mantive a saída como estava.
- **Recibos.** O bucket continuou sob gestão do CloudFormation. Importei apenas o `aws_s3_bucket_public_access_block` e habilitei suas quatro opções. O teste de leitura anônima passou a retornar **HTTP 403** com [`AccessDenied`](05a-access-denied.png).
- **Aplicação.** A verificação registrou a mesma instância, sem reinicialização. As rotas `/pay` e `/status` continuaram respondendo, e o painel mostrou [Security OK](05b-security.png).

## Como conduzi os agentes

Defini em `CLAUDE.md` os limites da mudança e a exigência de aprovação humana. No Claude Code, o agente `terraform-engineer` preparou o código e os planos. O `cloud-engineer` conferiu o resultado com consultas de leitura. Mantive o estado do Terraform em um bucket S3 separado, versionado e criptografado.

Transformei a revisão em um procedimento reutilizável, [`/tf-change`](.claude/skills/tf-change/SKILL.md). Para cada mudança, o agente salva o plano, explica os efeitos e aguarda minha aprovação. Só então aplica o mesmo arquivo, verifica a AWS e a aplicação e registra a alteração no Git.

Usei o procedimento novamente na mudança de tags. Os planos foram aplicados após aprovação, antes do merge. O [pull request](06b-pr.png) reuniu três commits com a correção, o procedimento e as tags.

## Código

| Arquivo | O que observar |
| --- | --- |
| [`infra/legacy.tf`](infra/legacy.tf) | Os três blocos `import`, o disco de inicialização dentro da EC2 e a lista vazia de regras de entrada. |
| [`infra/receipts.tf`](infra/receipts.tf) | O bloqueio de acesso público do S3, sem assumir a gestão do bucket. |
| [`infra/versions.tf`](infra/versions.tf) | As versões do Terraform e do provider AWS, o backend S3 e as tags padrão. |
| [`.claude/skills/tf-change/SKILL.md`](.claude/skills/tf-change/SKILL.md) | A sequência de revisão, aprovação e verificação adotada no laboratório. |

> [!NOTE]
> Esta é uma cópia para estudo da configuração final. Substituí identificadores, nomes físicos e zona por exemplos e adaptei os comentários e o procedimento para publicação. Não execute esta cópia. O estado, os planos salvos e as credenciais ficaram fora do repositório.

## Evidências

As capturas foram recortadas e receberam tarjas para preservar dados da conta. Os detalhes da mudança de tags e das verificações após a aplicação vêm do registro do pull request do laboratório.

<details>
<summary><strong>01 · Por que interrompi o primeiro plano</strong></summary>

[![Plano com três criações e explicação do risco de duplicar o disco de 30 GB.](01-plan-3-to-add.png)](01-plan-3-to-add.png)

</details>

<details>
<summary><strong>02 e 03 · Importação dos recursos e plano sem diferenças</strong></summary>

[![Blocos de importação do grupo de segurança, da instância EC2 e do volume EBS.](02-imports.png)](02-imports.png)

[![O novo plano mostra No changes antes da correção de segurança.](03-no-changes.png)](03-no-changes.png)

</details>

<details>
<summary><strong>04 e 05 · Plano de segurança e testes após a aplicação</strong></summary>

[![Plano com uma importação, duas alterações e nenhuma criação ou destruição.](04-fix-plan.png)](04-fix-plan.png)

[![Resposta AccessDenied no acesso anônimo a um recibo no S3.](05a-access-denied.png)](05a-access-denied.png)

[![O painel da aplicação registra Security OK.](05b-security.png)](05b-security.png)

</details>

<details>
<summary><strong>06 · Procedimento de aprovação e pull request concluído</strong></summary>

[![Etapas da rotina tf-change exibidas no Claude Code.](06a-skill.png)](06a-skill.png)

[![Pull request encerrado com três commits incorporados à main.](06b-pr.png)](06b-pr.png)

</details>

## O que aprendi

`No changes` confirmou que o código correspondia à infraestrutura importada. As portas ainda estavam abertas nesse momento. Separar a importação da correção me permitiu revisar cada diferença do plano seguinte e testar o resultado pelo mesmo caminho que antes expunha um recibo.

**Tecnologias** · Terraform · AWS EC2, EBS e S3 · CloudFormation · Claude Code · Git e GitHub

[Clauberth Oliveira Zimmermann](https://www.linkedin.com/in/clauberthoz/) · [GitHub](https://github.com/Clauberthoz)

Construído na prática durante o AI Agents Bootcamp (The Cloud Bootcamp).
