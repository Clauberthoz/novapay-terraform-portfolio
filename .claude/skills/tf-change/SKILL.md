---
name: tf-change
description: Revisar e aplicar mudanças da infraestrutura da NovaPay pelo Terraform com aprovação humana.
---

# tf-change

Versão pública do procedimento usado no laboratório. Os arquivos deste portfólio contêm identificadores de exemplo. Não execute o fluxo nesta cópia.

## Procedimento no ambiente de trabalho

1. **Delimitar a mudança.** Altere somente o código necessário em `infra/`. Confira o escopo do Terraform e o do CloudFormation. Preserve a instância existente. Para remover todas as regras de entrada gerenciadas diretamente no grupo deste projeto, declare `ingress = []`.
2. **Salvar o plano.** Em ambiente autorizado, use `terraform plan -input=false -out=<nome>.tfplan`. Trate o plano e a saída completa como sensíveis. Faça a revisão em ambiente privado e mantenha segredos fora de logs, do chat e do Git.
3. **Explicar o efeito.** Apresente o resumo do Terraform e detalhe cada importação, criação, alteração, substituição ou destruição. Avise se houver divergência de escopo. Interrompa a adoção se o plano criar, substituir, alterar ou destruir recursos existentes.
4. **Aguardar aprovação humana direta.** Identifique qual plano está em revisão. Se houver recusa, dúvida ou alteração posterior, pare. Um novo plano exige nova revisão e aprovação.
5. **Aplicar o mesmo arquivo.** Com a aprovação registrada, use `terraform apply -input=false <nome>.tfplan` no ambiente autorizado. Proteja a saída e descarte o plano com segurança depois do uso.
6. **Verificar.** Confira os recursos na AWS em modo de leitura. Compare o resultado com a mudança aprovada e procure `No changes` em um novo plano. Verifique `/pay` e `/status`. Para a correção dos recibos, confira também a resposta ao acesso anônimo.
7. **Registrar.** Inclua no commit da branch de trabalho apenas os arquivos revisados. Deixe estados, planos, credenciais e a pasta `.terraform/` fora do Git. Documente a aprovação e as evidências no registro privado de revisão.

## Relatório

Registre em cinco linhas a mudança, o resumo do plano, quem aprovou, o que foi aplicado e o que foi conferido. Se uma etapa não ocorreu, indique o motivo.
