# Trabalho individual de GCES 2024-2 - Documentação

Para a realização do trabalho individual, a seguir encontra-se os passos e implementações que foram realizadas em cada etapa do trabalho.

## 1. Containerização da Aplicação (Em ambiente de Desenvolvimento - DEV)

A aplicação foi containerizada para ambiente de desenvolvimento, isso foi feito com a implementação de dois dockerfiles, um voltado para o backend, denominado dockerfile.api. E outro voltado para o frontend da aplicação, denominado dockerfile.web. 

Ambos dockerfiles foram armazenados numa pasta denominada .devcontainer na raiz do projeto, com o intuito de organizar o processo.

### 1.1 dockerfile.api

Para a containerização do backend, foi utilizada uma imagem base para o python, com a versão 3.10 e o Slim. Após isso, para a criação do container, utilizou-se de uma configuração de ambiente, instalação de dependências do sistema operacional que roda no container e criação e definição do diretório de trabalho onde será armazenado o backend, que ficou denominado como **app**.

Após isso, foi definido os comandos para instalar as dependências para o Django, framework utilizado no backend, junto com o código da aplicação em si. Por fim, foi feita a configuração de hot reload com o Django, solicitada pelo exercício desta etapa, a partir do comando:

```CMD ["python", "manage.py", "runserver", "0.0.0.0:8000"]```

O intuito da implementação de `hot reload` é para que as alterações no código fonte da aplicação possam ser replicadas imediatamente no ambiente de execução.

### 1.2 dockerfile.web

A estrutura da containerização do frontend segue de forma similar a do backend, onde há o uso de uma imagem base para o Node.js, com o uso da distribuição alpine do linux. Com isso, foram copiados os arquivos de dependências, para instalação das mesmas, e também copiado o restante do código da aplicação para ser executada no container.

Por fim, foi configurado o hot reload com o comando do Next.js: 

```CMD ["npm", "run", "dev"]```

### 1.3 Rodando os dockerfiles

Para rodar cada dockerfile, pode-se usar os comandos a seguir:

* Subir builds/construir imagem

```
sudo docker build -f .devcontainer/dockerfile.api
```

```
sudo docker build -f .devcontainer/dockerfile.web
```

* Constrói uma imagem para o container 
```
sudo docker build -f .devcontainer/dockerfile.api
```

```
sudo docker build -f .devcontainer/dockerfile.web
```

* Executa o container a partir da imagem, com nome backend-container e frontend-container
```
sudo docker run --rm -p 8000:8000 --name backend-container backend-image
```
```
sudo docker run --rm -it -p 3000:3000 --name frontend-container frontend-image
```


## 2. Docker Compose (Em ambiente de Desenvolvimento - DEV)

Na 2° etapa foi criado o arquivo `docker-compose.yml`, que combina os dois container da aplicação que foram criados na Etapa 1, além de incluir o serviço do banco de dados `Postgres`.

Com isso, o arquivo foi dividido em 3 serviços, backend, frontend e db. No fim do arquivo foi incluído as configurações para a rede de comunicação entre os container e dos volumes persistentes.


### 2.1 Backend

No serviço de backend, foi incluso a build com o contexto e dockerfile do dockerfile.api, com uma imagem denominada backend-ci, que roda com a porta 8000 e num ambiente que acesso o framework Django.

Além disso, foi incluso um volume que armazena e vincula a pasta do código ao container para hot reload (em desenvolvimento). Por fim, esse serviço só vai ser executado após o serviço do banco de dados ter sido finalizado.

### 2.2 Frontend

O serviço de frontend segue a mesma estrutura do de backend, mudando apenas os arquivos e portas para sua configuração. Com isso, foi definido a porta 3000 para o acesso ao frontend da aplicação, seguindo a URL `http://backend:8000` para vincular com a API (backend) do projeto. Por último, foi definido que esse serviço será executado após o backend.

### 2.3 DB - Banco de Dados (PostgreSQL)

Para a definição do serviço de db, foi preciso utilizar uma imagem oficial do PostgreSQL, e com a definição do usuário e senha do banco de dados, junto com o nome do mesmo, na configuração de ambiente. Além de ter sido incluído a criação de um volume para armazenamento dos dados persistentes que será compartilhado com o backend e frontend.

### 2.4 Rodando o docker-compose

Para rodar a implementação com o arquivo .yml específico do trabalho, pode-se utilizar o seguinte comando na raiz do projeto:

```
sudo docker-compose -f docker-compose.yml up
```

## 3. Integração Contínua (CI)

Para executar esta etapa, foi criado o arquivo .gitlab-ci.yml, que vai executar cada etapa da integração contínua, com as seguintes fases em ordem:

3.1 Build  
3.2 Teste - unitários  
3.3 Lint   

A partir disso, foi definida a imagem Docker usada para rodar os jobs. Neste caso, está utilizando a última versão oficial do Docker.

Na etapa de serviços, foi adicionado serviços auxiliares que o pipeline precisará. Aqui, o `docker:dind` (Docker-in-Docker) permite que o Docker seja executado dentro de um contêiner no pipeline, necessário para criar imagens e containers.

`DOCKER_DRIVER: overlay2`: Define o driver de armazenamento usado pelo Docker. O overlay2 é um driver eficiente e recomendado para maior desempenho ao lidar com imagens.

### 3.1 Estágios
Nesta parte do arquivo, foi definido cada etapa de execução do pipeline.

* **stages**: Lista as etapas (ou fases) do pipeline. Cada job será atribuído a um estágio:

    * **build**: Construção das imagens e inicialização dos containers.
    * **test**: Execução dos testes.
    * **lint**: Verificação de estilo e padrões de código.

Vejamos agora cada job individualmente.

### 3.2 Build

Este job executa os seguintes scripts na branch main do projeto:

* `docker-compose -f docker-compose.yml build`: Constrói as imagens dos serviços especificados no docker-compose.yml.

* `docker-compose -f docker-compose.yml up -d`: Inicializa os serviços em modo detached.

### 3.3 Test

Este job executa os seguintes scripts na branch main do projeto:

* `docker-compose -f docker-compose.yml build`: Constrói as imagens dos serviços especificados no docker-compose.yml.

* `docker-compose -f docker-compose.yml up -d`: Inicia os containers.

* `docker run --rm backend-ci pytest`: Roda os testes do backend usando o framework **pytest**.

* `docker run --rm frontend-ci npm test`: Executa os testes unitários do frontend com o comando **npm test**.

### 3.4 Lint

Este job executa os seguintes scripts na branch main do projeto:

* `docker-compose -f docker-compose.yml build`: Constrói as imagens dos serviços especificados no docker-compose.yml.

* `docker-compose -f docker-compose.yml up -d`: Inicia os serviços.

* `docker run --rm frontend-ci npm run lint`: Executa o linter do frontend para verificar o estilo de código.

### 3.5 Execução

Para testar cada etapa do CI localmente, pode-se utilizar os comandos:

* **build**
```
sudo docker-compose -f docker-compose.yml build
```
* **rodar containers**
```
sudo docker-compose -f docker-compose.yml up -d 
```
* **rodar estágio de teste do ci, para o frontend**:
```
sudo docker run --rm frontend-ci npm test
```
* **rodar estágio de teste do ci, para o backend**:
```
sudo docker run --rm backend-ci flake8 .
```
* **rodar lint no frontend**:
```
sudo docker run --rm frontend-ci npm run lint
```

## 4. Containerização da Aplicação (Em ambiente de Produção - PROD)

Para o ambiente de produção, foi criado um conjunto de arquivos na pasta **.prodcontainer** com o objetivo de gerenciar a containerização e configuração dos serviços necessários. A containerização para produção possui configurações mais otimizadas e seguras, diferentes do ambiente de desenvolvimento.

### 4.1 Estrutura da pasta .prodcontainer

A pasta **.prodcontainer** contém os seguintes arquivos e diretórios:

* **dockerfile.api**: Configuração do container para o backend (Django).

* **dockerfile.web**: Configuração do container para o frontend (Next.js).

* **dockerfile.nginx**: Configuração do container do servidor web Nginx.

* **nginx.conf**: Arquivo de configuração para o servidor Nginx.
nginx/: Diretório contendo:

    * ssl/: Certificados SSL utilizados pelo Nginx.
    * static/: Arquivos estáticos do frontend e backend.

### 4.2 dockerfile.api

Este Dockerfile configura o container do backend para produção. Ele utiliza uma imagem otimizada e inclui apenas as dependências essenciais.

Principais etapas:

1. **Imagem base**: Utiliza python:3.10-slim para criar um container leve.

2. **Dependências**: Instala pacotes essenciais do sistema e bibliotecas Python.

3. **Configuração**: Define as variáveis de ambiente, como DEBUG=False.

4. **Arquivos estáticos**: Coleta os arquivos estáticos do Django.

5. **Entrada do container**: Configura o servidor WSGI para rodar o backend no ambiente de produção.


### 4.3 dockerfile.web

O Dockerfile para o frontend é semelhante ao de desenvolvimento, mas com otimizações específicas para produção:

1. **Imagem base**: Utiliza `node:18-alpine` para criar um ambiente leve e seguro.

2. **Build**: Instala as dependências e gera a build de produção do Next.js.

3. **Exportação de artefatos**: Define as variáveis de ambiente, como DEBUG=False.

### 4.4 dockerfile.nginx

Este arquivo é usado para criar a imagem do Nginx, configurada para:

- Servir os arquivos estáticos do frontend e backend.
- Redirecionar todo o tráfego HTTP (porta 80) para HTTPS (porta 443).
- Utilizar certificados SSL armazenados na pasta `.prodcontainer/nginx/ssl`.

### 4.5 nginx.conf

O arquivo de configuração do Nginx (`nginx.conf`) contém:

- Bloco para redirecionamento de HTTP para HTTPS.
- Configuração de proxies para as APIs do backend e os arquivos estáticos do frontend.

### 4.6 Rodando os dockerfiles

Para construir e executar os serviços individualmente:

**Frontend (Produção):**

```
sudo docker build -f .prodcontainer/dockerfile.web -t frontend-prod .
```

```
sudo docker run --rm -p 3000:3000 --name frontend-prod frontend-prod
```

**Nginx:**

```
sudo docker build -f .prodcontainer/dockerfile.nginx -t nginx-prod .
```

```
sudo docker run --rm -p 80:80 -p 443:443 --name nginx-prod nginx-prod
```

## 5. Docker Compose (Em ambiente de Produção - PROD)

Nesta etapa, foi criado o arquivo `docker-compose-prod.yml` para orquestrar os serviços necessários em produção. Ele segue a mesma estrutura do `docker-compose.yml` do ambiente de desenvolvimento. Porém, apresenta algumas configurações a mais para ser executado em produção, que envolve o uso de um servidor Nginx.

O arquivo define os seguintes serviços:

1. **Nginx**: 
    -  Servidor web que gerencia o tráfego e serve os arquivos estáticos.
    - Serve o frontend e redireciona as solicitações de API para o backend.
    - Configurado com SSL para segurança.
    - Expõe apenas as portas 80 e 443.

2. **Backend**: 
    - Serviço do Django configurado para ambiente de produção.
    - Configurado para se conectar ao banco de dados PostgreSQL.

3. **Frontend**: 
    - Constrói os arquivos do Next.js e os disponibiliza para o Nginx.

4. **Banco de Dados**: 
    - Serviço PostgreSQL com credenciais exclusivas de produção.

5. **Volumes**:
    - postgres_data: Persistência dos dados do banco.
    - frontend_build: Compartilhamento dos arquivos de build do frontend.
    - Diretórios específicos para SSL e arquivos estáticos.
    - Rede:
        - Todos os serviços estão na mesma rede app-network, permitindo comunicação interna segura.

Todos os serviços estão na mesma rede app-network, permitindo comunicação interna segura.

### 5.1 Rodando o Docker Compose (Produção)

Para iniciar todos os serviços de produção:

```
sudo docker-compose -f docker-compose-prod.yml up -d
```

## 6. Deploy Contínuo (CD)

A etapa final envolve a publicação automática das imagens dos containers no registro de contêineres do GitLab e o deploy contínuo após passar pelo pipeline de CI.

### 6.1 Configuração do GitLab CI/CD

Para essa configuração, foi utilizado o mesmo arquivo `.gitlab-ci.yml` da Integração Contínua (CI). Nele foram adicionados as etapas para:

1. Fazer a build das imagens de produção.
2. Fazer login no registro de contêineres do GitLab.
3. Publicar as imagens de frontend-prod e backend-prod.

Essa implementação foi feita na adição do serviço da etapa de deploy. Ou seja, Ao final do pipeline de CI, as imagens de produção do frontend e backend são enviadas para o GitLab Container Registry:

```
docker login -u "$CI_REGISTRY_USER" -p "$CI_REGISTRY_PASSWORD" $CI_REGISTRY
docker tag backend-prod $CI_REGISTRY_IMAGE/backend:$CI_COMMIT_REF_NAME
docker push $CI_REGISTRY_IMAGE/backend:$CI_COMMIT_REF_NAME
docker tag frontend-prod $CI_REGISTRY_IMAGE/frontend:$CI_COMMIT_REF_NAME
docker push $CI_REGISTRY_IMAGE/frontend:$CI_COMMIT_REF_NAME
```


