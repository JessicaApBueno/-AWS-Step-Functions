# 🚀 AWS Step Functions: Deploy de Site Estático no S3

Este projeto demonstra um fluxo de trabalho (workflow) simples na AWS Step Functions para automatizar a criação e configuração de um bucket do Amazon S3 como um Site Estático pronto para uso.

# 🎯 Visão Geral do Workflow
O fluxo de trabalho é uma Máquina de Estados Padrão que orquestra três chamadas diretas à API do Amazon S3, garantindo que o bucket seja criado e configurado corretamente para hospedar conteúdo público.
![stepfunction](https://github.com/user-attachments/assets/b34ec360-bd93-4274-967a-b953e4e23862)

Estrutura da Máquina de Estados (Workflow)
```
| Etapa | Tipo de Serviço | Ação da API do S3 | Descrição |

| **CriarBucketS3**           | AWS SDK | `s3:createBucket`     | Cria um novo bucket S3 com o nome especificado.                                                                    |
| **ConfigurarSiteEstatico**  | AWS SDK | `s3:putBucketWebsite` | Habilita a funcionalidade de Hospedagem de Site Estático, definindo o `index.html` como documento de índice.       |
| **ConfigurarAcessoPublico** | AWS SDK | `s3:putBucketPolicy`  | Aplica uma política de bucket que permite acesso de leitura pública (`s3:GetObject`) a todos os objetos do bucket. |
```

# ⚙️ Pré-requisitos
Para que este workflow seja executado com sucesso, você precisará:

✔️ Conta AWS com credenciais configuradas.

✔️ IAM Role para Step Functions com permissões de acesso total ao S3 (como AmazonS3FullAccess ou permissões restritas a s3:CreateBucket, s3:PutBucketWebsite, e s3:PutBucketPolicy).

✔️ Desativar o Bloqueio de Acesso Público: No console do Amazon S3, as configurações de "Bloqueio de Acesso Público para buckets" devem ser revisadas e desativadas no nível da conta ou para o novo bucket, permitindo que a política de bucket pública seja aplicada.

# 🛠️ Implementação
1. Código ASL (Amazon States Language)
O código abaixo define o fluxo de trabalho. Lembre-se de substituir todas as ocorrências de NOME-UNICO-DO-SEU-BUCKET pelo nome de bucket que você deseja criar (nomes de bucket são globais e únicos na AWS).

```JSON

{
  "Comment": "Workflow para criar e configurar um site estático no S3.",
  "StartAt": "CriarBucketS3",
  "States": {
    "CriarBucketS3": {
      "Type": "Task",
      "Resource": "arn:aws:states:::aws-sdk:s3:createBucket",
      "Parameters": {
        "Bucket": "NOME-UNICO-DO-SEU-BUCKET",
        "CreateBucketConfiguration": {
          "LocationConstraint": "us-east-1"
        }
      },
      "Next": "ConfigurarSiteEstatico"
    },
    "ConfigurarSiteEstatico": {
      "Type": "Task",
      "Resource": "arn:aws:states:::aws-sdk:s3:putBucketWebsite",
      "Parameters": {
        "Bucket": "NOME-UNICO-DO-SEU-BUCKET",
        "WebsiteConfiguration": {
          "IndexDocument": {
            "Suffix": "index.html"
          }
        }
      },
      "Next": "ConfigurarAcessoPublico"
    },
    "ConfigurarAcessoPublico": {
      "Type": "Task",
      "Resource": "arn:aws:states:::aws-sdk:s3:putBucketPolicy",
      "Parameters": {
        "Bucket": "NOME-UNICO-DO-SEU-BUCKET",
        "Policy": "{\"Version\":\"2012-10-17\",\"Statement\":[{\"Sid\":\"PublicReadGetObject\",\"Effect\":\"Allow\",\"Principal\":\"*\",\"Action\":[\"s3:GetObject\"],\"Resource\":[\"arn:aws:s3:::NOME-UNICO-DO-SEU-BUCKET/*\"]}]}"
      },
      "End": true
    }
  }
}
```
2. Passos para Implantação no Console AWS
   
➡️Acesse o console AWS Step Functions.

➡️Clique em Criar máquina de estado e selecione Projetar seu fluxo de trabalho visualmente (ou vá diretamente para a aba Código).

➡️Cole o código ASL acima (após substituir o nome do bucket).

➡️Configure as permissões: Selecione a IAM Role criada nos pré-requisitos.

➡️Clique em Criar máquina de estado.

# ▶️ Como Utilizar
Após a criação da Máquina de Estados:


➡️ Clique em Iniciar execução.


➡️ O Input (Entrada) padrão pode ser deixado vazio.


➡️ Clique em Iniciar execução para rodar o workflow.


➡️ Verifique o status da execução. Se for Succeeded (Bem-sucedida), o bucket foi criado e configurado.



# ⚙️ Passos Pós-Execução

Acesse o console do Amazon S3.

Localize o bucket recém-criado.

➡️Faça o upload dos arquivos do seu site estático (ex: index.html, style.css).

➡️Em Propriedades do bucket, role até a seção de Hospedagem de site estático e copie o Endpoint do site.

➡️Cole o Endpoint no seu navegador para ver o site online!

# 🗑️ Limpeza (Cleanup)
✔️Para evitar cobranças, lembre-se de:

✔️Excluir todos os objetos do bucket S3.

✔️Excluir o bucket S3 criado.

✔️Excluir a Máquina de Estados no Step Functions.

✔️(Opcional) Excluir a IAM Role criada para o Step Functions.
