# MediaSense 🚀

O **MediaSense** é uma plataforma inteligente para upload, transcrição e análise automática de arquivos de áudio e vídeo. O sistema utiliza processamento assíncrono para transcrever arquivos de mídia e extrair *insights* acionáveis (resumos, sentimento geral e tópicos relevantes) através de modelos de Inteligência Artificial via **Groq Cloud API**.

---

## 🛠️ Tecnologias Utilizadas

| Camada | Tecnologia | Descrição |
| :--- | :--- | :--- |
| **Frontend** | **Next.js 14+** | Interface moderna com suporte a Server/Client Components e Tailwind CSS. |
| **Backend** | **FastAPI** | API REST rápida e assíncrona em Python. |
| **Task Queue** | **Celery & Redis** | Processamento assíncrono de mídia em segundo plano e Pub/Sub para SSE. |
| **Banco de Dados** | **PostgreSQL** | Armazenamento de dados relacionais e histórico de processamento. |
| **Migrações** | **Alembic** | Controle de versão e migrações da estrutura do banco de dados. |
| **Storage** | **MinIO** | Object Storage compatível com S3 para armazenamento dos arquivos de mídia. |
| **IA / LLM** | **Groq Cloud API** | Análise de texto, sentimento e tópicos utilizando `openai/gpt-oss-120b`. |
| **Transcrição** | **Whisper** | Conversão de áudio/vídeo em texto. |

---

## ⚡ Principais Funcionalidades

- **Upload Interativo:** Suporte a arquivos de áudio e vídeo (`MP3`, `WAV`, `MP4`, etc.) de até 500MB com zona interativa de *Drag & Drop*.
- **Transcrição de Mídia:** Conversão automática de áudio em texto formatado.
- **Extração de Insights via IA:**
  - **Resumo executivo:** Síntese curta do conteúdo falado.
  - **Análise de Sentimento:** Classificação estrita (*Positivo*, *Neutro* ou *Negativo*).
  - **Tópicos Relevantes:** Mapeamento dinâmico de palavras-chave e temas abordados.
- **Notificações em Tempo Real:** Acompanhamento do progresso do processamento no frontend via **SSE (Server-Sent Events)** alimentado por Redis.

---

## 🏗️ Arquitetura e Fluxo do Sistema

1. **Upload:** O usuário envia a mídia pela interface Next.js.
2. **Armazenamento:** O FastAPI recebe o arquivo e o salva no bucket do **MinIO**.
3. **Fila de Tarefas:** Um *Job* é registrado no **PostgreSQL** e enviado para a fila do **Celery** via **Redis**.
4. **Transcrição e IA:** O worker do Celery processa a transcrição com Whisper e envia o texto para a **Groq Cloud API** para extrair os *insights*.
5. **Notificação SSE:** Conforme o progresso é atualizado (0% a 100%), o Redis dispara eventos para o frontend via streaming.

---

## 📂 Estrutura das Variáveis de Ambiente (`.env`)

Crie um arquivo `.env` na raiz do diretório `backend`:

```env
# Configurações do Banco de Dados
DATABASE_URL=postgresql://postgres:postgres@localhost:5432/mediasense

# Redis & Celery
REDIS_URL=redis://localhost:6379/0

# MinIO Storage
MINIO_ENDPOINT=localhost:9000
MINIO_ACCESS_KEY=minioadmin
MINIO_SECRET_KEY=minioadmin
MINIO_BUCKET_NAME=media-files

# Integração Groq Cloud AI
GROQ_API_KEY=gsk_sua_chave_groq_aqui
```

---

## 🎬 Demonstração

![MediaSense Demo](<img width="1280" height="663" alt="chrome-capture-2026-11-28" src="https://github.com/user-attachments/assets/cd5c0003-78db-4006-bc46-f8bdc121eb60" />)

## 🧪 Como Executar e Testar o Aplicativo

### 1. Pré-requisitos

Antes de iniciar o projeto, certifique-se de ter instalado:

- Python 3.11+
- Node.js e npm
- Docker Desktop
- Git

### 2. Iniciar os serviços com Docker

Na raiz do projeto, execute:

```powershell
# Construir e iniciar os containers
docker compose up -d --build

# Verificar os containers em execução
docker compose ps

# Visualizar os logs
docker compose logs -f
```

Caso o Docker Compose esteja configurado apenas para os serviços de infraestrutura, inicie PostgreSQL, Redis e MinIO utilizando os nomes definidos no arquivo `docker-compose.yml`.

### 3. Configurar e iniciar o Backend

Abra um novo terminal PowerShell:

```powershell
# Acessar o backend
cd backend

# Criar ambiente virtual
python -m venv venv

# Ativar ambiente virtual
.\venv\Scripts\Activate.ps1

# Instalar dependências
pip install -r requirements.txt

# Executar migrações do banco de dados
alembic upgrade head

# Iniciar a API FastAPI
uvicorn app.main:app --reload
```

> **Observação:** O comando `uvicorn app.main:app` pressupõe que o arquivo principal esteja em `backend/app/main.py`. Caso esteja em outro caminho, ajuste o comando.

### 4. Iniciar o Worker do Celery

Abra outro terminal PowerShell:

```powershell
# Acessar o backend
cd backend

# Ativar ambiente virtual
.\venv\Scripts\Activate.ps1

# Iniciar o worker
celery -A app.celery_app worker --loglevel=info --pool=solo
```

> Ajuste `app.celery_app` conforme o módulo em que a instância do Celery foi definida no projeto.

### 5. Iniciar o Frontend

Abra outro terminal PowerShell:

```powershell
# Acessar o frontend
cd frontend

# Instalar dependências
npm install

# Iniciar servidor de desenvolvimento
npm run dev
```

Acesse a aplicação pelo navegador:

```text
http://localhost:3000
```

### 6. Testar o Backend

Com o FastAPI em execução, acesse a documentação interativa:

```text
http://localhost:8000/docs
```

Também é possível testar a disponibilidade da API pelo terminal:

```powershell
Invoke-WebRequest http://localhost:8000/docs
```

### 7. Verificar os serviços

Utilize os seguintes endereços para verificar os serviços:

| Serviço | Endereço |
| :--- | :--- |
| Frontend | http://localhost:3000 |
| FastAPI | http://localhost:8000 |
| Swagger UI | http://localhost:8000/docs |
| MinIO Console | http://localhost:9001 |

Credenciais padrão do MinIO:

```text
Usuário: minioadmin
Senha: minioadmin
```

### 8. Testar o fluxo completo

Com todos os serviços ativos:

1. Acesse o frontend em `http://localhost:3000`.
2. Faça o upload de um arquivo de áudio ou vídeo.
3. Verifique se o arquivo foi armazenado no MinIO.
4. Confira se um novo Job foi registrado no PostgreSQL.
5. Acompanhe os logs do Worker Celery durante o processamento.
6. Verifique se a transcrição foi gerada.
7. Confira se a Groq API retornou o resumo, o sentimento e os tópicos relevantes.
8. Observe se o progresso do processamento é atualizado em tempo real no frontend.

### 9. Comandos úteis para manutenção

```powershell
# Verificar containers ativos
docker compose ps

# Acompanhar logs de todos os serviços
docker compose logs -f

# Acompanhar logs de um serviço específico
docker compose logs -f backend

# Reiniciar os containers
docker compose restart

# Parar os serviços
docker compose down

# Parar e remover também os volumes (APAGA DADOS PERSISTIDOS)
docker compose down -v
```

### 10. Executar testes automatizados

Caso o projeto possua testes configurados com Pytest:

```powershell
# Acessar backend
cd backend

# Instalar Pytest
pip install pytest

# Executar todos os testes
pytest

# Executar com detalhes
pytest -v

# Executar testes específicos
pytest tests/
```

Para verificar o frontend, caso existam scripts de teste configurados no `package.json`:

```powershell
cd frontend

# Executar verificação de código
npm run lint

# Executar build de produção
npm run build
```

---

**Importante:** Os caminhos dos módulos do FastAPI e Celery, os nomes dos serviços Docker e os scripts de teste devem corresponder à estrutura real do repositório. Os comandos acima utilizam uma organização convencional de projetos Next.js + FastAPI.
